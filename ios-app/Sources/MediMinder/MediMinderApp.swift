import SwiftUI
import RevenueCat

@main
struct MediMinderApp: App {
    @StateObject private var subscriptionManager = SubscriptionManager()
    
    init() {
        // Configure RevenueCat
        Purchases.configure(withAPIKey: "YOUR_REVENUECAT_API_KEY")
        Purchases.logLevel = .debug
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(subscriptionManager)
                .onAppear {
                    subscriptionManager.checkSubscriptionStatus()
                    NotificationManager.shared.requestAuthorization()
                }
        }
    }
}
