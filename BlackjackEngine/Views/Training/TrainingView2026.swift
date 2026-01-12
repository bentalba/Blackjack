//
//  TrainingView2026.swift
//  BlackjackEngine
//
//  The "Neural Dojo" - High intensity training module.
//

import SwiftUI

struct TrainingView2026: View {
    @StateObject private var viewModel = TrainingViewModel() 
    @State private var pulse = false
    
    var body: some View {
        ZStack {
            // Dojo Background
            DojoGrid()
            
            VStack {
                // Header
                HStack {
                    VStack(alignment: .leading) {
                        Text("NEURAL DOJO")
                            .font(.headline)
                            .fontWeight(.black)
                            .tracking(2)
                            .foregroundColor(Theme2026.Colors.toxicGreen)
                        
                        Text("ACTIVE SESSION: \(viewModel.sessionStats.totalHands) HANDS")
                            .font(.caption2)
                            .fontDesign(.monospaced)
                            .foregroundColor(Theme2026.Colors.textTertiary)
                    }
                    Spacer()
                    
                    // Accuracy Ring
                    ZStack {
                        Circle()
                            .stroke(Theme2026.Colors.surface, lineWidth: 4)
                        Circle()
                            .trim(from: 0, to: CGFloat(viewModel.sessionStats.accuracy))
                            .stroke(Theme2026.Colors.toxicGreen, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                        
                        Text("\(Int(viewModel.sessionStats.accuracy * 100))%")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    .frame(width: 40, height: 40)
                }
                .padding()
                .background(.ultraThinMaterial)
                
                Spacer()
                
                // Active Drill Area
                if let drill = viewModel.currentDrill {
                    VStack(spacing: 40) {
                        // Dealer
                        VStack(spacing: 8) {
                            Text("TARGET")
                                .font(.caption2)
                                .tracking(4)
                                .foregroundColor(.gray)
                            SpatialCard(rank: drill.dealerUpcard.rank, isDealer: true)
                        }
                        
                        // Player
                        VStack(spacing: 8) {
                            HStack(spacing: -20) {
                                ForEach(Array(drill.hand.cards.enumerated()), id: \.offset) { i, card in
                                    SpatialCard(rank: card.rank)
                                        .rotationEffect(.degrees(Double(i * 10 - 5)))
                                        .offset(y: Double(i * 5))
                                }
                            }
                            Text("YOUR HAND (\(drill.hand.total.hard))")
                                .font(.caption2)
                                .tracking(4)
                                .foregroundColor(.gray)
                                .padding(.top, 20)
                        }
                    }
                    .transition(.scale.combined(with: .opacity))
                    .id(drill.id) // Force animation on change
                }
                
                Spacer()
                
                // Feedback Overlay
                if let result = viewModel.lastResult {
                    Text(result.isCorrect ? "SYNAPSE CONNECTED" : "SIGNAL REJECTED")
                        .font(.title3)
                        .fontWeight(.bold)
                        .tracking(2)
                        .foregroundColor(result.isCorrect ? Theme2026.Colors.toxicGreen : Theme2026.Colors.plasmaPink)
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(8)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                withAnimation { viewModel.generateNextDrill() }
                            }
                        }
                }
                
                // Action Grid
                if viewModel.lastResult == nil {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        DojoButton(title: "HIT", color: Theme2026.Colors.toxicGreen) { handle(.hit) }
                        DojoButton(title: "STAND", color: Theme2026.Colors.cyberBlue) { handle(.stand) }
                        DojoButton(title: "DOUBLE", color: Theme2026.Colors.warningOrange) { handle(.double) }
                        DojoButton(title: "SPLIT", color: Theme2026.Colors.electricPurple) { handle(.split) }
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 120) // Dock space
                } else {
                    Spacer().frame(height: 200) // Spacer while waiting
                }
            }
        }
    }
    
    private func handle(_ action: Action) {
        viewModel.submitAnswer(action)
    }
}

// MARK: - Components

struct DojoGrid: View {
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Theme2026.Colors.background.ignoresSafeArea()
                
                // Hexagonal pattern (simplified as circles for Swift efficiency)
                ForEach(0..<20) { i in
                    Circle()
                        .stroke(Theme2026.Colors.toxicGreen.opacity(0.05), lineWidth: 1)
                        .frame(width: CGFloat(i * 50))
                        .overlay(
                            Circle()
                                .trim(from: 0, to: 0.1)
                                .stroke(Theme2026.Colors.toxicGreen.opacity(0.1), lineWidth: 3)
                                .rotationEffect(.degrees(Double(i * 20)))
                        )
                }
                .position(x: geo.size.width/2, y: geo.size.height/2)
            }
        }
    }
}

struct DojoButton: View {
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .fontWeight(.bold)
                .tracking(2)
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(color.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(color, lineWidth: 1)
                )
                .foregroundColor(color)
        }
    }
}

#Preview {
    TrainingView2026()
}
