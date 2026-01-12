//
//  HolographicTable.swift
//  BlackjackEngine
//
//  The "Tactical Table" replacement for DecisionView.
//  Features:
//  - 3D card layout
//  - Holographic decision projection
//  - Gesture-based input
//

import SwiftUI

struct HolographicTable: View {
    @EnvironmentObject var countTracker: CountTracker // Assuming logic still holds
    // We reuse the existing StrategyEngine logic but wrap it in a new UI
    @StateObject private var viewModel = DecisionViewModel(countTracker: CountTracker())
    private let haptics = HapticsManager.shared
    
    init() {
        // View init
    }
    
    var body: some View {
        ZStack {
            // Main Interface
            VStack(spacing: 0) {
                // Top: Dealer Area & HUD
                DealerHUD(viewModel: viewModel)
                    .padding(.top, 60)
                
                Spacer()
                
                // Center: Decision Projection
                if let decision = viewModel.currentDecision {
                    HolographicDecisionProjection(decision: decision)
                        .transition(.scale.combined(with: .opacity).animation(.spring(response: 0.4, dampingFraction: 0.6)))
                        .id(decision.action) // Force fresh anim
                } else {
                    Text("AWAITING HAND DATA")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(Theme2026.Colors.textTertiary)
                        .tracking(4)
                }
                
                Spacer()
                
                // Bottom: Player Area & Controls
                PlayerControls(viewModel: viewModel)
                    .padding(.bottom, 100) // Space for FloatingDock
            }
            .padding()
        }
        .navigationBarHidden(true)
        .onAppear {
            // Hack to ensure VM uses the environment tracker if we could easily injecting it
            // For now, relies on user inputting cards manually which populates the VM state
        }
    }
}

// MARK: - Subviews

struct DealerHUD: View {
    @ObservedObject var viewModel: DecisionViewModel
    private let haptics = HapticsManager.shared
    
    var body: some View {
        VStack(spacing: 20) {
            // Count Ticker
            HStack {
                DataStreamText(text: "RC: +\(viewModel.playerHand?.total.hard ?? 0)", color: Theme2026.Colors.warningOrange) // Placeholder data mapping
                Spacer()
                DataStreamText(text: "SYS.READY", color: Theme2026.Colors.cyberBlue)
            }
            
            // Dealer Card Slot
            VStack(spacing: 12) {
                Text("TARGET SIG")
                    .font(.caption2)
                    .tracking(2)
                    .foregroundColor(Theme2026.Colors.textTertiary)
                
                ZStack {
                    // Empty Slot
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(style: StrokeStyle(lineWidth: 1, dash: [5]))
                        .foregroundColor(Theme2026.Colors.textTertiary)
                        .frame(width: 70, height: 100)
                    
                    if let dealer = viewModel.dealerUpcard {
                        SpatialCard(rank: dealer.rank, isDealer: true)
                            .onTapGesture {
                                withAnimation { viewModel.dealerUpcard = nil }
                            }
                    } else {
                        Image(systemName: "plus")
                            .foregroundColor(Theme2026.Colors.textTertiary)
                    }
                }
                
                // Quick Picker for Dealer
                if viewModel.dealerUpcard == nil {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(CardRank.allCases, id: \.self) { rank in
                                Button {
                                    withAnimation(.spring) {
                                        viewModel.setDealerCard(rank)
                                        haptics.playCardLand()
                                    }
                                } label: {
                                    Text(rank.displayName)
                                        .font(.caption)
                                        .frame(width: 32, height: 50)
                                        .background(Theme2026.Colors.surface)
                                        .cornerRadius(4)
                                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Theme2026.Colors.textTertiary, lineWidth: 0.5))
                                }
                            }
                        }
                    }
                    .frame(height: 50)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.black.opacity(0.2))
                .glass()
        )
    }
}

struct PlayerControls: View {
    @ObservedObject var viewModel: DecisionViewModel
    private let haptics = HapticsManager.shared
    
    var body: some View {
        VStack(spacing: 24) {
            // Hand Display
            HStack(spacing: -30) { // Overlap effect
                if viewModel.playerCards.isEmpty {
                    Text("NO SIGNAL")
                    .font(.caption)
                    .foregroundColor(Theme2026.Colors.textTertiary)
                    .frame(height: 100)
                } else {
                    ForEach(Array(viewModel.playerCards.enumerated()), id: \.element.id) { index, card in
                        SpatialCard(rank: card.rank)
                            .rotationEffect(.degrees(Double(index * 5 - 10)))
                            .offset(y: Double(index * 2))
                            .zIndex(Double(index))
                            .onTapGesture {
                                withAnimation {
                                    viewModel.removePlayerCard(card)
                                    haptics.playClick()
                                }
                            }
                    }
                }
            }
            .frame(height: 120)
            
            // Input Grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                ForEach(CardRank.allCases, id: \.self) { rank in
                    Button {
                        withAnimation(.spring) {
                            viewModel.addPlayerCard(rank)
                            haptics.playCardLand()
                        }
                    } label: {
                        Text(rank.displayName)
                            .font(.system(size: 16, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                            .background(Theme2026.Colors.surface)
                            .cornerRadius(8)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme2026.Colors.cyberBlue.opacity(0.3), lineWidth: 1))
                            .foregroundColor(Theme2026.Colors.textSecondary)
                    }
                }
            }
            
            // Clear Button
            Button {
                withAnimation { viewModel.clearAll() }
            } label: {
                Text("RESET SIGNAL")
                    .font(.caption)
                    .tracking(2)
                    .foregroundColor(Theme2026.Colors.plasmaPink)
            }
            .opacity(viewModel.playerCards.isEmpty ? 0 : 1)
        }
    }
}

struct HolographicDecisionProjection: View {
    let decision: Decision
    
    var body: some View {
        ZStack {
            // Glowing Halo
            Circle()
                .fill(decisionColor)
                .frame(width: 200, height: 200)
                .blur(radius: 60)
                .opacity(0.2)
            
            // Concentric Rings
            ForEach(0..<3) { i in
                Circle()
                    .stroke(decisionColor.opacity(0.3), lineWidth: 1)
                    .frame(width: 140 + CGFloat(i * 30), height: 140 + CGFloat(i * 30))
                    .rotationEffect(.degrees(Double(i) * 45))
                    .opacity(0.5)
            }
            
            // Core Text
            VStack(spacing: 8) {
                Text(decision.action.displayName.uppercased())
                    .font(.system(size: 42, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: decisionColor, radius: 10)
                
                Text(decision.rationale.description.uppercased())
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(1)
                    .foregroundColor(decisionColor.opacity(0.9))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(decisionColor.opacity(0.2))
                    .cornerRadius(4)
            }
        }
    }
    
    var decisionColor: Color {
        switch decision.action {
        case .stand: return Theme2026.Colors.cyberBlue
        case .hit: return Theme2026.Colors.toxicGreen
        case .double: return Theme2026.Colors.warningOrange
        case .split: return Theme2026.Colors.electricPurple
        case .surrender: return Theme2026.Colors.plasmaPink
        }
    }
}

// Helper for card rank iteration
// CardRank is already CaseIterable in Models/Card.swift

#Preview {
    ZStack {
        BackgroundMesh()
        HolographicTable()
    }
    .preferredColorScheme(.dark)
}
