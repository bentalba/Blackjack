//
//  ContentView2026.swift
//  BlackjackEngine
//
//  Main container for the 2026 overhaul.
//  Uses a ZStack approach instead of TabView for custom transitions.
//

import SwiftUI

struct ContentView2026: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var countTracker: CountTracker
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // 1. Ambient Background Layer
            BackgroundMesh()
            
            // 2. Content Layer
            ZStack {
                switch appState.selectedTab {
                case .decision:
                    HolographicTable()
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                case .training:
                    TrainingView2026()
                        .transition(.opacity)
                case .stats:
                    CommandCenterView()
                        .transition(.move(edge: .trailing))
                case .settings:
                    SettingsView2026()
                        .transition(.move(edge: .bottom))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // 3. Navigation Layer
            FloatingDock(selectedTab: $appState.selectedTab)
                .ignoresSafeArea(.keyboard)
        }
        .preferredColorScheme(.dark) // Force dark mode for 2026 theme
    }
}

// Placeholder for the new Decision View
struct DecisionView2026: View {
    var body: some View {
        VStack {
            Text("TACTICAL INTERFACE")
                .font(.caption)
                .tracking(4)
                .foregroundColor(Theme2026.Colors.cyberBlue)
            
            Spacer()
            
            NeonCard()
                .frame(height: 300)
                .padding()
            
            Spacer()
        }
    }
}

struct NeonCard: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(Color.black.opacity(0.3))
            .glass()
            .overlay(
                Text("WAITING FOR INPUT...")
                    .font(.system(.title3, design: .monospaced))
                    .foregroundColor(.white.opacity(0.5))
            )
    }
}

#Preview {
    ContentView2026()
        .environmentObject(AppState())
}
