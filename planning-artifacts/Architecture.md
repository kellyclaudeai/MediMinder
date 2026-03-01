# Technical Architecture: MediMinder

## Tech Stack
- **Language**: Swift 6.0
- **UI Framework**: SwiftUI
- **Minimum iOS**: 17.0
- **Subscription**: RevenueCat SDK
- **Payments**: StoreKit 2
- **Storage**: Core Data (local)
- **Notifications**: UserNotifications framework

## App Architecture: MVVM

### Models
```swift
struct Medication: Codable, Identifiable {
    var id: UUID
    var name: String
    var dosage: String
    var frequency: MedicationFrequency
    var times: [Date] // Daily reminder times
    var color: String // Pill color
    var isPremium: Bool // Requires premium for photo, etc.
    var photoURL: URL?
}

struct MedicationLog: Codable, Identifiable {
    var id: UUID
    var medicationId: UUID
    var scheduledTime: Date
    var actualTime: Date?
    var status: LogStatus // taken, skipped, missed
}

enum MedicationFrequency {
    case daily
    case twiceDaily
    case custom([Date])
}

enum LogStatus {
    case pending
    case taken
    case skipped
    case missed
}
```

### ViewModels
- `MedicationListViewModel`: Manages today's medication schedule
- `AddMedicationViewModel`: Form state and validation
- `HistoryViewModel`: Adherence data and reports
- `SubscriptionViewModel`: RevenueCat integration

### Views
- `ContentView`: Tab navigation
- `TodayView`: Home screen with medication cards
- `AddMedicationView`: Form for adding/editing medications
- `MedicationDetailView`: Single medication details
- `HistoryView`: Calendar and list views
- `SettingsView`: User preferences
- `PaywallView`: Subscription offering

## Data Layer

### Core Data Stack
- Entity: MedicationEntity (local storage)
- Entity: MedicationLogEntity (logs)
- Managed by `PersistenceController`

### Notification Manager
```swift
class NotificationManager {
    func scheduleReminder(for medication: Medication)
    func cancelReminder(for medicationId: UUID)
    func handleUserResponse(actionId: String, medicationId: UUID)
}
```

## RevenueCat Integration

### Setup
1. Configure RevenueCat project in dashboard
2. Create entitlement: "premium"
3. Products: 
   - `mediminder_monthly_699`
   - `mediminder_yearly_4999`

### Implementation
```swift
class SubscriptionManager: ObservableObject {
    @Published var hasPremium: Bool = false
    
    func checkSubscriptionStatus()
    func purchaseMonthly()
    func purchaseYearly()
    func restorePurchases()
}
```

## File Structure
```
MediMinder/
├── App/
│   ├── MediMinderApp.swift
│   └── ContentView.swift
├── Models/
│   ├── Medication.swift
│   └── MedicationLog.swift
├── ViewModels/
│   ├── MedicationListViewModel.swift
│   ├── AddMedicationViewModel.swift
│   └── SubscriptionViewModel.swift
├── Views/
│   ├── TodayView.swift
│   ├── AddMedicationView.swift
│   ├── MedicationDetailView.swift
│   ├── HistoryView.swift
│   ├── SettingsView.swift
│   └── PaywallView.swift
├── Services/
│   ├── NotificationManager.swift
│   ├── PersistenceController.swift
│   └── SubscriptionManager.swift
└── Resources/
    └── Assets.xcassets
```

## Key Dependencies
- RevenueCat: `~> 5.0`
- SwiftUI: Native
- Core Data: Native
