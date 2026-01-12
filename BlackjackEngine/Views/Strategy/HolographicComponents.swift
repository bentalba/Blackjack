//
//  HolographicComponents.swift
//  BlackjackEngine
//
//  3D/Spatial components for the Tactical Table.
//

import SwiftUI

// MARK: - 3D Card

struct SpatialCard: View {
    let rank: CardRank
    var isDealer: Bool = false
    var isFaceDown: Bool = false
    
    // 3D Motion State
    @State private var pitch: Double = 0
    @State private var yaw: Double = 0
    
    var body: some View {
        ZStack {
            // Card Base
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    isFaceDown ?
                    Theme2026.Colors.surface :
                    Color.white
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            isFaceDown ?
                            Theme2026.Colors.cyberBlue.opacity(0.5) :
                            Color.white,
                            lineWidth: 1
                        )
                )
            
            if !isFaceDown {
                VStack(spacing: 0) {
                    Text(rank.displayName)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(rankSuitColor)
                    
                    if isDealer {
                        Text("DEALER")
                            .font(.system(size: 8, weight: .black))
                            .foregroundColor(.gray)
                            .padding(.top, 4)
                    }
                }
            } else {
                // Cyber pattern back
                Image(systemName: "cpu")
                    .font(.system(size: 32))
                    .foregroundColor(Theme2026.Colors.cyberBlue.opacity(0.3))
            }
        }
        .frame(width: 70, height: 100)
        // 3D Transform
        .rotation3DEffect(
            .degrees(pitch),
            axis: (x: 1, y: 0, z: 0)
        )
        .rotation3DEffect(
            .degrees(yaw),
            axis: (x: 0, y: 1, z: 0)
        )
        .shadow(
            color: isFaceDown ? Theme2026.Colors.cyberBlue.opacity(0.3) : .black.opacity(0.2),
            radius: 10, x: 0, y: 10
        )
        // Simple "hover" animation simulating breathing/floating
        .onAppear {
            withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                // erratic micro-float
                pitch = Double.random(in: -5...5)
                yaw = Double.random(in: -5...5)
            }
        }
    }
    
    var rankSuitColor: Color {
        // Aesthetic choice: simplify suits to just black/red for now
        // or could use theme colors
        return .black
    }
}

// MARK: - Holographic Beam

struct HolographicBeam: View {
    let color: Color
    @State private var phase: CGFloat = 0
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Core beam
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [
                                color.opacity(0),
                                color.opacity(0.4),
                                color.opacity(0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 2)
                    .position(x: geo.size.width / 2, y: geo.size.height / 2)
                
                // Scanning line
                Rectangle()
                    .fill(color)
                    .frame(height: 2)
                    .shadow(color: color, radius: 5)
                    .offset(y: phase)
                    .opacity(0.7)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                phase = 200 // explicit height needed in implementation usually
            }
        }
    }
}

// MARK: - Data Stream Text

struct DataStreamText: View {
    let text: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 4) {
            Rectangle()
                .fill(color)
                .frame(width: 2, height: 12)
            
            Text(text.uppercased())
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(color)
                .tracking(2)
        }
    }
}
