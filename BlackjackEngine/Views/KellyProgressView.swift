//
//  KellyProgressView.swift
//  BlackjackEngine
//
//  Visualizes progression through the 100 Centurion Levels.
//

import SwiftUI

struct KellyProgressView: View {
    @ObservedObject var kellyEngine: KellyCenturionEngine
    
    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 8) {
                Text("CENTURION LEVEL")
                    .font(.caption)
                    .fontWeight(.bold)
                    .tracking(2)
                    .foregroundColor(.secondary)
                
                Text("\(kellyEngine.state.currentLevel)")
                    .font(.system(size: 72, weight: .heavy, design: .rounded))
                    .foregroundColor(.blue)
                    .shadow(color: .blue.opacity(0.3), radius: 10, y: 5)
                
                Text("OF 100")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 20)
            
            Divider()
            
            // Progress to Next Level
            VStack(spacing: 8) {
                HStack {
                    Text("Progress to Level \(kellyEngine.state.currentLevel + 1)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Spacer()
                    Text("\(NSDecimalNumber(decimal: progress * 100).intValue)%")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
                
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.gray.opacity(0.2))
                        
                        Capsule()
                            .fill(LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing))
                            .frame(width: geo.size.width * CGFloat(truncating: progress as NSNumber))
                    }
                }
                .frame(height: 12)
            }
            .padding(.horizontal)
            
            // Bankroll Stats
            HStack(spacing: 20) {
                StatBox(
                    title: "Current",
                    value: kellyEngine.state.currentBankroll.formatted(.currency(code: "USD")),
                    icon: "dollarsign.circle.fill",
                    color: .primary
                )
                
                StatBox(
                    title: "Level Start",
                    value: kellyEngine.state.startingBankrollForLevel.formatted(.currency(code: "USD")),
                    icon: "flag.fill",
                    color: .secondary
                )
            }
            .padding(.horizontal)
            
            // Recent History
            VStack(alignment: .leading, spacing: 12) {
                Text("Recent Activity")
                    .font(.headline)
                    .padding(.horizontal)
                
                if kellyEngine.state.levelHistory.isEmpty {
                    Text("No level changes yet. Keep playing!")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)
                } else {
                    List {
                        ForEach(kellyEngine.state.levelHistory) { transition in
                            HStack {
                                Image(systemName: transition.reason == .growthTargetAchieved ? "arrow.up.circle.fill" : "arrow.down.circle.fill")
                                    .foregroundColor(transition.reason == .growthTargetAchieved ? .green : .red)
                                
                                VStack(alignment: .leading) {
                                    Text(transition.reason == .growthTargetAchieved ? "Promoted" : "regressed")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    Text("L\(transition.fromLevel) → L\(transition.toLevel)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                Text(transition.timestamp.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            
            Spacer()
        }
        .background(Color(.systemBackground))
    }
    
    private var progress: Decimal {
        kellyEngine.state.progressToNext(targetMultiplier: 1.25) // 25% growth target example
    }
}

struct StatBox: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: icon)
                    .font(.caption)
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .foregroundColor(.secondary)
            
            Text(value)
                .font(.headline)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

#Preview {
    KellyProgressView(kellyEngine: KellyCenturionEngine())
}
