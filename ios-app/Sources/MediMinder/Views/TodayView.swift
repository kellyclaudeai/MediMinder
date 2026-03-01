import SwiftUI

struct TodayView: View {
    @ObservedObject var viewModel: MedicationListViewModel
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @State private var showPaywall = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 8) {
                        Text(Date().formatted(date: .complete, time: .omitted))
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            Image(systemName: "flame.fill")
                                .foregroundColor(.orange)
                            Text("\(viewModel.adherenceStreak) day streak")
                                .font(.title2)
                                .bold()
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(hex: "#F8F9FA"))
                    .cornerRadius(12)
                    
                    // Medication cards
                    if viewModel.todayLogs.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "pills.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.gray)
                            Text("No medications scheduled")
                                .font(.headline)
                            Text("Tap the + tab to add your first medication")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(40)
                    } else {
                        ForEach(viewModel.todayLogs) { log in
                            MedicationCard(log: log, viewModel: viewModel)
                        }
                    }
                    
                    // Premium CTA for free users
                    if !subscriptionManager.hasPremium && viewModel.medications.count >= 3 {
                        Button {
                            showPaywall = true
                        } label: {
                            VStack(spacing: 8) {
                                HStack {
                                    Image(systemName: "crown.fill")
                                        .foregroundColor(.yellow)
                                    Text("Unlock Premium Features")
                                        .font(.headline)
                                }
                                Text("Unlimited medications, family sharing, and more")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(LinearGradient(colors: [Color(hex: "#4A90E2"), Color(hex: "#50C878")],
                                                      startPoint: .leading,
                                                      endPoint: .trailing))
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Today")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }
}

struct MedicationCard: View {
    let log: MedicationLog
    @ObservedObject var viewModel: MedicationListViewModel
    
    var body: some View {
        HStack(spacing: 16) {
            // Time
            VStack(alignment: .leading) {
                Text(log.scheduledTime.formatted(date: .omitted, time: .shortened))
                    .font(.title3)
                    .bold()
                Text(log.medicationName)
                    .font(.headline)
            }
            
            Spacer()
            
            // Status indicator
            Image(systemName: log.status.icon)
                .font(.system(size: 30))
                .foregroundColor(Color(hex: log.status.color))
            
            // Action button
            if log.status == .pending {
                Button {
                    withAnimation {
                        viewModel.markAsTaken(log)
                    }
                } label: {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 44))
                        .foregroundColor(Color(hex: "#50C878"))
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
        .contextMenu {
            if log.status == .pending {
                Button {
                    viewModel.markAsSkipped(log)
                } label: {
                    Label("Skip", systemImage: "minus.circle")
                }
            }
        }
    }
}
