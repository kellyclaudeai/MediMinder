import SwiftUI

struct HistoryView: View {
    @ObservedObject var viewModel: MedicationListViewModel
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @State private var showPaywall = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Adherence stats
                    VStack(spacing: 12) {
                        Text("7-Day Adherence")
                            .font(.headline)
                        
                        let rate = viewModel.getAdherenceRate(days: 7)
                        ZStack {
                            Circle()
                                .stroke(Color.gray.opacity(0.2), lineWidth: 12)
                            Circle()
                                .trim(from: 0, to: rate)
                                .stroke(Color(hex: "#50C878"), style: StrokeStyle(lineWidth: 12, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                            VStack {
                                Text("\(Int(rate * 100))%")
                                    .font(.system(size: 36, weight: .bold))
                                Text("taken on time")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .frame(width: 150, height: 150)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(hex: "#F8F9FA"))
                    .cornerRadius(12)
                    
                    // Recent logs
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Recent Activity")
                                .font(.headline)
                            Spacer()
                            if !subscriptionManager.hasPremium {
                                Button {
                                    showPaywall = true
                                } label: {
                                    Label("Export PDF", systemImage: "lock.fill")
                                        .font(.caption)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color(hex: "#4A90E2"))
                                        .cornerRadius(8)
                                }
                            }
                        }
                        
                        ForEach(viewModel.todayLogs.sorted(by: { $0.scheduledTime > $1.scheduledTime }).prefix(20)) { log in
                            HistoryRow(log: log)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("History")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }
}

struct HistoryRow: View {
    let log: MedicationLog
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(log.medicationName)
                    .font(.headline)
                Text(log.scheduledTime.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Image(systemName: log.status.icon)
                    .foregroundColor(Color(hex: log.status.color))
                Text(log.status.rawValue.capitalized)
                    .font(.caption)
                    .foregroundColor(Color(hex: log.status.color))
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(8)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}
