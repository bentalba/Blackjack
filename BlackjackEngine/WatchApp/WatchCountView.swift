//
//  WatchCountView.swift
//  BlackjackEngine Watch App
//
//  Main watch interface for discrete counting
//

import SwiftUI
import WatchKit

struct WatchCountView: View {
    @StateObject private var session = WatchSession()
    @State private var crownValue: Double = 0.0
    
    var body: some View {
        VStack(spacing: 8) {
            // Header
            Text("Blackjack Engine")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.secondary)
                .textCase(.uppercase)
            
            Spacer()
            
            // Main Count Display
            Text("\(session.runningCount)")
                .font(.system(size: 64, weight: .bold, design: .rounded))
                .foregroundColor(countColor)
                .focusable(true)
                .digitalCrownRotation(
                    $crownValue,
                    from: -50,
                    through: 50,
                    by: 1,
                    sensitivity: .low,
                    isContinuous: false,
                    isHapticFeedbackEnabled: true
                )
                .onChange(of: crownValue) { newValue in
                    session.updateFromCrown(newValue)
                }
            
            // Sub-info
            HStack(spacing: 12) {
                VStack(spacing: 0) {
                    Text("RC")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }
                
                Divider()
                    .frame(height: 16)
                
                VStack(spacing: 0) {
                    Text(String(format: "TC %+.1f", session.trueCount))
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(countColor)
                }
            }
            
            Spacer()
        }
        .edgesIgnoringSafeArea(.bottom)
        .onTapGesture(count: 2) {
            // Double tap to reset
            session.reset()
            crownValue = 0
            WKInterfaceDevice.current().play(.success)
        }
        .onAppear {
            crownValue = Double(session.runningCount)
        }
        .onChange(of: session.runningCount) { newValue in
            // Sync crown if update came from phone
            if Int(crownValue) != newValue {
                crownValue = Double(newValue)
            }
        }
    }
    
    private var countColor: Color {
        if session.runningCount >= 2 { return .green }
        if session.runningCount <= -2 { return .red }
        return .white
    }
}

#Preview {
    WatchCountView()
}
