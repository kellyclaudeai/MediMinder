import Foundation
import SwiftUI

@MainActor
class MedicationListViewModel: ObservableObject {
    @Published var medications: [Medication] = []
    @Published var todayLogs: [MedicationLog] = []
    @Published var adherenceStreak: Int = 0
    
    private let storageKey = "medications"
    private let logsKey = "medicationLogs"
    
    init() {
        loadMedications()
        loadLogs()
        generateTodaySchedule()
        calculateStreak()
    }
    
    func addMedication(_ medication: Medication) {
        medications.append(medication)
        saveMedications()
        NotificationManager.shared.scheduleReminders(for: medication)
        generateTodaySchedule()
    }
    
    func updateMedication(_ medication: Medication) {
        if let index = medications.firstIndex(where: { $0.id == medication.id }) {
            medications[index] = medication
            saveMedications()
            NotificationManager.shared.cancelReminders(for: medication.id)
            NotificationManager.shared.scheduleReminders(for: medication)
            generateTodaySchedule()
        }
    }
    
    func deleteMedication(_ medication: Medication) {
        medications.removeAll { $0.id == medication.id }
        todayLogs.removeAll { $0.medicationId == medication.id }
        saveMedications()
        saveLogs()
        NotificationManager.shared.cancelReminders(for: medication.id)
    }
    
    func markAsTaken(_ log: MedicationLog) {
        if let index = todayLogs.firstIndex(where: { $0.id == log.id }) {
            todayLogs[index].status = .taken
            todayLogs[index].actualTime = Date()
            saveLogs()
            calculateStreak()
        }
    }
    
    func markAsSkipped(_ log: MedicationLog) {
        if let index = todayLogs.firstIndex(where: { $0.id == log.id }) {
            todayLogs[index].status = .skipped
            todayLogs[index].actualTime = Date()
            saveLogs()
            calculateStreak()
        }
    }
    
    private func generateTodaySchedule() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // Remove old today logs that are no longer relevant
        todayLogs.removeAll { log in
            !calendar.isDate(log.scheduledTime, inSameDayAs: today)
        }
        
        for medication in medications {
            for timeComponent in medication.times {
                if let scheduledTime = calendar.date(bySettingHour: timeComponent.hour ?? 0,
                                                     minute: timeComponent.minute ?? 0,
                                                     second: 0,
                                                     of: today) {
                    // Check if log already exists
                    let logExists = todayLogs.contains { log in
                        log.medicationId == medication.id &&
                        calendar.isDate(log.scheduledTime, equalTo: scheduledTime, toGranularity: .minute)
                    }
                    
                    if !logExists {
                        let log = MedicationLog(
                            medicationId: medication.id,
                            medicationName: medication.name,
                            scheduledTime: scheduledTime,
                            status: .pending
                        )
                        todayLogs.append(log)
                    }
                }
            }
        }
        
        todayLogs.sort { $0.scheduledTime < $1.scheduledTime }
        saveLogs()
        updateMissedMedications()
    }
    
    private func updateMissedMedications() {
        let now = Date()
        for index in todayLogs.indices {
            if todayLogs[index].status == .pending && todayLogs[index].scheduledTime < now {
                todayLogs[index].status = .missed
            }
        }
        saveLogs()
    }
    
    private func calculateStreak() {
        let calendar = Calendar.current
        var streak = 0
        var currentDate = calendar.startOfDay(for: Date())
        
        while true {
            let dayLogs = todayLogs.filter { log in
                calendar.isDate(log.scheduledTime, inSameDayAs: currentDate)
            }
            
            if dayLogs.isEmpty {
                break
            }
            
            let allTaken = dayLogs.allSatisfy { $0.status == .taken }
            if allTaken && !dayLogs.isEmpty {
                streak += 1
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
            } else {
                break
            }
        }
        
        adherenceStreak = streak
    }
    
    // MARK: - Persistence
    
    private func saveMedications() {
        if let encoded = try? JSONEncoder().encode(medications) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
    
    private func loadMedications() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([Medication].self, from: data) {
            medications = decoded
        }
    }
    
    private func saveLogs() {
        if let encoded = try? JSONEncoder().encode(todayLogs) {
            UserDefaults.standard.set(encoded, forKey: logsKey)
        }
    }
    
    private func loadLogs() {
        if let data = UserDefaults.standard.data(forKey: logsKey),
           let decoded = try? JSONDecoder().decode([MedicationLog].self, from: data) {
            todayLogs = decoded
        }
    }
    
    func getAdherenceRate(days: Int = 7) -> Double {
        let calendar = Calendar.current
        let startDate = calendar.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        
        let relevantLogs = todayLogs.filter { $0.scheduledTime >= startDate }
        guard !relevantLogs.isEmpty else { return 0.0 }
        
        let takenCount = relevantLogs.filter { $0.status == .taken }.count
        return Double(takenCount) / Double(relevantLogs.count)
    }
}
