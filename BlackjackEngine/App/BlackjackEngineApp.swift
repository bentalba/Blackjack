//
//  BlackjackEngineApp.swift
//  BlackjackEngine
//
//  Main app entry point
//

import SwiftUI

@main
struct BlackjackEngineApp: App {
    
    // MARK: - State Objects
    
    @StateObject private var countTracker = CountTracker(totalDecks: 6)
    @StateObject private var appState = AppState()
    
    // optional connectivity manager
    @State private var connectivityManager: WatchConnectivityManager?
    
    var body: some Scene {
        WindowGroup {
            ContentView2026() // 2026 Overhaul active
                .environmentObject(countTracker)
                .environmentObject(appState)
                .onAppear {
                    // Initialize connectivity only once
                    if connectivityManager == nil {
                        connectivityManager = WatchConnectivityManager(countTracker: countTracker)
                    }
                }
        }
    }
}

/// Global app state
class AppState: ObservableObject {
    @Published var currentRules: GameRules = .default
    @Published var selectedTab: AppTab = .decision
    
    enum AppTab: String, CaseIterable {
        case decision = "Strategy"
        case training = "Training"
        case stats = "Stats"
        case settings = "Settings"
        
        var icon: String {
            switch self {
            case .decision: return "brain.head.profile"
            case .training: return "figure.run"
            case .stats: return "chart.bar.fill"
            case .settings: return "gearshape.fill"
            }
        }
    }
}
