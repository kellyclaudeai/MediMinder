import Foundation
import RevenueCat
import SwiftUI

@MainActor
class SubscriptionManager: ObservableObject {
    @Published var hasPremium: Bool = false
    @Published var offerings: Offerings?
    @Published var isLoading: Bool = false
    
    static let premiumEntitlementID = "premium"
    
    func checkSubscriptionStatus() {
        Task {
            do {
                let customerInfo = try await Purchases.shared.customerInfo()
                hasPremium = customerInfo.entitlements[Self.premiumEntitlementID]?.isActive == true
            } catch {
                print("Error checking subscription status: \(error)")
            }
        }
    }
    
    func loadOfferings() async {
        isLoading = true
        do {
            offerings = try await Purchases.shared.offerings()
        } catch {
            print("Error loading offerings: \(error)")
        }
        isLoading = false
    }
    
    func purchase(package: Package) async throws {
        isLoading = true
        defer { isLoading = false }
        
        let result = try await Purchases.shared.purchase(package: package)
        hasPremium = result.customerInfo.entitlements[Self.premiumEntitlementID]?.isActive == true
    }
    
    func restorePurchases() async throws {
        isLoading = true
        defer { isLoading = false }
        
        let customerInfo = try await Purchases.shared.restorePurchases()
        hasPremium = customerInfo.entitlements[Self.premiumEntitlementID]?.isActive == true
    }
}
