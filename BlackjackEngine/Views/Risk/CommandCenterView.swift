//
//  CommandCenterView.swift
//  BlackjackEngine
//
//  The "Risk Intelligence" interface (formerly RiskDashboardView).
//  Aesthetic: Sci-Fi Cockpit / Financial Terminal.
//

import SwiftUI
import Charts

struct CommandCenterView: View {
    @StateObject private var kellyEngine = KellyCenturionEngine()
    @State private var riskAssessment: RiskAssessment?
    
    var body: some View {
        ZStack {
            // Background grid
            CockpitGrid()
            
            VStack(spacing: 0) {
                // Top Header
                HStack {
                    Image("AppLogo") // The new logo
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 40, height: 40)
                        .glow(color: Theme2026.Colors.electricPurple, radius: 5)
                    
                    VStack(alignment: .leading) {
                        Text("RISK INTELLIGENCE")
                            .font(.caption)
                            .tracking(2)
                            .foregroundColor(Theme2026.Colors.textSecondary)
                        Text("COMMAND CENTER")
                            .font(.headline)
                            .fontWeight(.black)
                            .foregroundColor(.white)
                    }
                    Spacer()
                    
                    LiveStatusBadge()
                }
                .padding()
                .background(.ultraThinMaterial)
                
                ScrollView {
                    VStack(spacing: 24) {
                        // 1. Primary Flight Display (Risk Gauges)
                        HStack(spacing: 16) {
                            CockpitGauge(
                                value: Double(truncating: riskAssessment?.riskOfRuin as NSNumber? ?? 0),
                                title: "RISK OF RUIN",
                                color: Theme2026.Colors.plasmaPink,
                                style: .circular
                            )
                            
                            CockpitGauge(
                                value: Double(truncating: kellyEngine.params.kellyFraction as NSNumber),
                                title: "KELLY LEVEL",
                                color: Theme2026.Colors.cyberBlue,
                                style: .vertical
                            )
                        }
                        .frame(height: 180)
                        
                        // 2. Bankroll Hologram
                        HoloBankrollProjector(risk: riskAssessment, currentBankroll: kellyEngine.state.currentBankroll)
                            .frame(height: 250)
                        
                        // 3. Control Deck (Sliders & Inputs)
                        ControlDeck(kellyFraction: Binding(
                            get: { Double(truncating: kellyEngine.params.kellyFraction as NSNumber) },
                            set: { kellyEngine.params.kellyFraction = Decimal($0) }
                        ))
                    }
                    .padding()
                }
            }
        }
        .onAppear {
            // Simulate data load
            Task {
                let engine = MonteCarloRiskEngine()
                let result = await engine.simulateSession(startBankroll: 10000, hands: 1000)
                await MainActor.run { self.riskAssessment = result }
            }
        }
    }
}

// MARK: - Cockpit Components

struct CockpitGrid: View {
    var body: some View {
        GeometryReader { geo in
            Path { path in
                let step: CGFloat = 40
                for x in stride(from: 0, to: geo.size.width, by: step) {
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: geo.size.height))
                }
                for y in stride(from: 0, to: geo.size.height, by: step) {
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: geo.size.width, y: y))
                }
            }
            .stroke(Theme2026.Colors.cyberBlue.opacity(0.05), lineWidth: 1)
        }
    }
}

struct CockpitGauge: View {
    let value: Double
    let title: String
    let color: Color
    enum Style { case circular, vertical }
    let style: Style
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.black.opacity(0.4))
                .glass()
            
            VStack {
                HStack {
                    Image(systemName: "cpu.fill")
                        .font(.caption2)
                    Text(title)
                        .font(.caption2)
                        .fontWeight(.bold)
                        .tracking(1)
                }
                .foregroundColor(color.opacity(0.8))
                .padding(.top, 12)
                
                Spacer()
                
                if style == .circular {
                    ZStack {
                        Circle()
                            .trim(from: 0, to: 0.75)
                            .stroke(Color.gray.opacity(0.2), style: StrokeStyle(lineWidth: 12, lineCap: .round))
                            .rotationEffect(.degrees(135))
                        
                        Circle()
                            .trim(from: 0, to: CGFloat(value) * 0.75)
                            .stroke(color, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                            .rotationEffect(.degrees(135))
                            .shadow(color: color, radius: 10)
                        
                        VStack(spacing: 0) {
                            Text("\(Int(value * 100))%")
                                .font(.system(size: 24, weight: .black, design: .monospaced))
                                .foregroundColor(.white)
                            Text("PROBABILITY")
                                .font(.system(size: 8))
                                .foregroundColor(.gray)
                        }
                    }
                    .frame(width: 100, height: 100)
                } else {
                    HStack(alignment: .bottom, spacing: 4) {
                        ForEach(0..<10) { i in
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Double(i) / 10.0 < value ? color : Color.gray.opacity(0.2))
                                .frame(width: 20, height: 8 + (CGFloat(i) * 8))
                                .shadow(color: Double(i) / 10.0 < value ? color : .clear, radius: 5)
                        }
                    }
                    .frame(height: 100)
                }
                
                Spacer()
            }
        }
    }
}

struct HoloBankrollProjector: View {
    let risk: RiskAssessment?
    let currentBankroll: Decimal
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.black.opacity(0.6))
                .glass()
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Theme2026.Colors.electricPurple.opacity(0.3), lineWidth: 1)
                )
            
            VStack {
                HStack {
                    Text("PROJECTION.SIM")
                        .font(.caption2)
                        .tracking(2)
                        .foregroundColor(Theme2026.Colors.electricPurple)
                    Spacer()
                    Text("1000 HANDS")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
                .padding()
                
                if let risk = risk {
                    Chart {
                        RuleMark(y: .value("Start", Double(truncating: currentBankroll as NSNumber)))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [5]))
                            .foregroundStyle(.white.opacity(0.5))
                        
                        AreaMark(
                            x: .value("Time", "End"),
                            yStart: .value("Min", Double(truncating: risk.confidence95.low as NSNumber)),
                            yEnd: .value("Max", Double(truncating: risk.confidence95.high as NSNumber))
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Theme2026.Colors.electricPurple.opacity(0.4), .clear],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    }
                    .chartYAxis(.hidden)
                    .frame(height: 150)
                    .padding(.horizontal)
                } else {
                    ProgressView()
                }
            }
        }
    }
}

struct ControlDeck: View {
    @Binding var kellyFraction: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("MANUAL OVERRIDE")
                .font(.caption)
                .tracking(2)
                .foregroundColor(Theme2026.Colors.warningOrange)
            
            HStack {
                Text("KELLY FACTOR")
                    .font(.caption2)
                    .foregroundColor(.gray)
                Spacer()
                Text("\(kellyFraction, specifier: "%.2f")x")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(Theme2026.Colors.warningOrange)
            }
            
            Slider(value: $kellyFraction, in: 0...1)
                .tint(Theme2026.Colors.warningOrange)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.black.opacity(0.4))
                .glass()
        )
    }
}

struct LiveStatusBadge: View {
    @State private var blink = false
    
    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(Theme2026.Colors.toxicGreen)
                .frame(width: 6, height: 6)
                .opacity(blink ? 1 : 0.2)
            Text("LIVE")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(Theme2026.Colors.toxicGreen)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule().stroke(Theme2026.Colors.toxicGreen.opacity(0.5), lineWidth: 1)
        )
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8).repeatForever()) {
                blink.toggle()
            }
        }
    }
}

#Preview {
    ZStack {
        Theme2026.Colors.background.ignoresSafeArea()
        CommandCenterView()
    }
    .preferredColorScheme(.dark)
}
