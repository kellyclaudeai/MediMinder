import Foundation

struct Medication: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var name: String
    var dosage: String
    var frequency: MedicationFrequency
    var times: [DateComponents] // Hour and minute for reminders
    var color: String // Pill color hex
    var photoURL: URL?
    var refillQuantity: Int?
    var refillReminderDays: Int?
    var createdAt: Date = Date()
    
    var nextScheduledTime: Date? {
        let calendar = Calendar.current
        let now = Date()
        
        for timeComponent in times {
            if var scheduledDate = calendar.date(from: timeComponent) {
                // If time is in the past today, schedule for tomorrow
                if scheduledDate < now {
                    scheduledDate = calendar.date(byAdding: .day, value: 1, to: scheduledDate) ?? scheduledDate
                }
                return scheduledDate
            }
        }
        return nil
    }
}

enum MedicationFrequency: Codable, Hashable, CaseIterable {
    case daily
    case twiceDaily
    case custom
    
    var displayName: String {
        switch self {
        case .daily: return "Once Daily"
        case .twiceDaily: return "Twice Daily"
        case .custom: return "Custom Schedule"
        }
    }
}

struct MedicationLog: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var medicationId: UUID
    var medicationName: String
    var scheduledTime: Date
    var actualTime: Date?
    var status: LogStatus
    
    var isOnTime: Bool {
        guard let actual = actualTime else { return false }
        let difference = actual.timeIntervalSince(scheduledTime)
        return abs(difference) <= 1800 // Within 30 minutes
    }
}

enum LogStatus: String, Codable, Hashable {
    case pending
    case taken
    case skipped
    case missed
    
    var color: String {
        switch self {
        case .pending: return "#FF9F43"
        case .taken: return "#50C878"
        case .skipped: return "#95A5A6"
        case .missed: return "#E74C3C"
        }
    }
    
    var icon: String {
        switch self {
        case .pending: return "clock.fill"
        case .taken: return "checkmark.circle.fill"
        case .skipped: return "minus.circle.fill"
        case .missed: return "xmark.circle.fill"
        }
    }
}
