import SwiftUI

struct AddMedicationView: View {
    @ObservedObject var viewModel: MedicationListViewModel
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @Environment(\.dismiss) var dismiss
    
    @State private var name = ""
    @State private var dosage = ""
    @State private var frequency: MedicationFrequency = .daily
    @State private var selectedTime = Date()
    @State private var selectedTimes: [Date] = [Date()]
    @State private var color = "#4A90E2"
    @State private var showPaywall = false
    
    let colors = ["#4A90E2", "#E74C3C", "#50C878", "#FF9F43", "#9B59B6", "#1ABC9C"]
    
    var canAddMedication: Bool {
        if !subscriptionManager.hasPremium && viewModel.medications.count >= 3 {
            return false
        }
        return !name.isEmpty && !dosage.isEmpty
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Medication Details") {
                    TextField("Medication Name", text: $name)
                    TextField("Dosage (e.g., 10mg)", text: $dosage)
                }
                
                Section("Schedule") {
                    Picker("Frequency", selection: $frequency) {
                        ForEach(MedicationFrequency.allCases, id: \.self) { freq in
                            Text(freq.displayName).tag(freq)
                        }
                    }
                    
                    switch frequency {
                    case .daily:
                        DatePicker("Time", selection: $selectedTime, displayedComponents: .hourAndMinute)
                    case .twiceDaily:
                        DatePicker("Morning", selection: $selectedTimes[0], displayedComponents: .hourAndMinute)
                        DatePicker("Evening", selection: selectedTimes.count > 1 ? $selectedTimes[1] : .constant(Date()), displayedComponents: .hourAndMinute)
                    case .custom:
                        ForEach(selectedTimes.indices, id: \.self) { index in
                            DatePicker("Time \(index + 1)", selection: $selectedTimes[index], displayedComponents: .hourAndMinute)
                        }
                        Button("Add Time") {
                            selectedTimes.append(Date())
                        }
                    }
                }
                
                Section("Pill Color") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 12) {
                        ForEach(colors, id: \.self) { hexColor in
                            Circle()
                                .fill(Color(hex: hexColor))
                                .frame(width: 40, height: 40)
                                .overlay(
                                    Circle()
                                        .stroke(Color.primary, lineWidth: color == hexColor ? 3 : 0)
                                )
                                .onTapGesture {
                                    color = hexColor
                                }
                        }
                    }
                }
                
                Section {
                    Button {
                        if canAddMedication {
                            addMedication()
                        } else if viewModel.medications.count >= 3 {
                            showPaywall = true
                        }
                    } label: {
                        Text("Save Medication")
                            .frame(maxWidth: .infinity)
                            .bold()
                    }
                    .disabled(!canAddMedication && subscriptionManager.hasPremium)
                }
            }
            .navigationTitle("Add Medication")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .onAppear {
                if frequency == .twiceDaily && selectedTimes.count < 2 {
                    selectedTimes.append(Calendar.current.date(byAdding: .hour, value: 12, to: selectedTimes[0]) ?? Date())
                }
            }
        }
    }
    
    private func addMedication() {
        let calendar = Calendar.current
        var times: [DateComponents] = []
        
        switch frequency {
        case .daily:
            times = [calendar.dateComponents([.hour, .minute], from: selectedTime)]
        case .twiceDaily:
            times = selectedTimes.map { calendar.dateComponents([.hour, .minute], from: $0) }
        case .custom:
            times = selectedTimes.map { calendar.dateComponents([.hour, .minute], from: $0) }
        }
        
        let medication = Medication(
            name: name,
            dosage: dosage,
            frequency: frequency,
            times: times,
            color: color
        )
        
        viewModel.addMedication(medication)
        
        // Reset form
        name = ""
        dosage = ""
        selectedTime = Date()
        selectedTimes = [Date()]
    }
}
