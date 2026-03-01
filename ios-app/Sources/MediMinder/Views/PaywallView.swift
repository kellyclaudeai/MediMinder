import SwiftUI
import RevenueCat

struct PaywallView: View {
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @Environment(\.dismiss) var dismiss
    @State private var selectedPackage: Package?
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 12) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.yellow)
                        
                        Text("Unlock Full MediMinder")
                            .font(.title)
                            .bold()
                        
                        Text("Never miss a dose with premium features")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                    
                    // Features
                    VStack(alignment: .leading, spacing: 16) {
                        FeatureRow(icon: "infinity", title: "Unlimited Medications", description: "Track as many medications as you need")
                        FeatureRow(icon: "arrow.clockwise", title: "Refill Reminders", description: "Never run out of your medications")
                        FeatureRow(icon: "person.2.fill", title: "Family Sharing", description: "Manage medications for loved ones")
                        FeatureRow(icon: "chart.line.uptrend.xyaxis", title: "Advanced Reports", description: "90-day adherence trends and insights")
                        FeatureRow(icon: "doc.fill", title: "Export to PDF", description: "Share reports with your doctor")
                        FeatureRow(icon: "camera.fill", title: "Photo Upload", description: "Visual pill identification")
                    }
                    .padding()
                    .background(Color(hex: "#F8F9FA"))
                    .cornerRadius(12)
                    
                    // Pricing
                    if let offerings = subscriptionManager.offerings,
                       let offering = offerings.current {
                        VStack(spacing: 12) {
                            if let monthly = offering.monthly {
                                PricingButton(package: monthly,
                                            isSelected: selectedPackage?.identifier == monthly.identifier,
                                            badge: nil) {
                                    selectedPackage = monthly
                                }
                            }
                            
                            if let annual = offering.annual {
                                PricingButton(package: annual,
                                            isSelected: selectedPackage?.identifier == annual.identifier,
                                            badge: "SAVE 40%") {
                                    selectedPackage = annual
                                }
                            }
                        }
                    }
                    
                    // CTA
                    Button {
                        guard let package = selectedPackage else { return }
                        Task {
                            try? await subscriptionManager.purchase(package: package)
                            dismiss()
                        }
                    } label: {
                        Text(subscriptionManager.isLoading ? "Processing..." : "Start 7-Day Free Trial")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(hex: "#4A90E2"))
                            .cornerRadius(12)
                    }
                    .disabled(selectedPackage == nil || subscriptionManager.isLoading)
                    
                    // Fine print
                    Text("Cancel anytime. Subscription auto-renews unless cancelled.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    Button("Restore Purchases") {
                        Task {
                            try? await subscriptionManager.restorePurchases()
                            dismiss()
                        }
                    }
                    .font(.caption)
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .task {
                await subscriptionManager.loadOfferings()
                // Auto-select annual by default
                if let offerings = subscriptionManager.offerings,
                   let annual = offerings.current?.annual {
                    selectedPackage = annual
                }
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(Color(hex: "#4A90E2"))
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct PricingButton: View {
    let package: Package
    let isSelected: Bool
    let badge: String?
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(package.storeProduct.localizedTitle)
                        .font(.headline)
                    Text(package.storeProduct.localizedDescription)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if let badge = badge {
                    Text(badge)
                        .font(.caption)
                        .bold()
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.orange)
                        .cornerRadius(4)
                }
                
                Text(package.storeProduct.localizedPriceString)
                    .font(.title3)
                    .bold()
            }
            .padding()
            .background(isSelected ? Color(hex: "#4A90E2").opacity(0.1) : Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color(hex: "#4A90E2") : Color.gray.opacity(0.3), lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
    }
}
