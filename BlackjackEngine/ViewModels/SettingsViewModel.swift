//
//  SettingsViewModel.swift
//  BlackjackEngine
//
//  ViewModel for System Config.
//

import SwiftUI

class SettingsViewModel: ObservableObject {
    @Published var rules: GameRules
    
    init() {
        // Load default or saved rules
        // In a real app, this would pull from DatabaseManager or UserDefaults
        self.rules = .default
    }
    
    func save() {
        // Save logic
        print("Settings Saved: \(rules)")
    }
    
    func resetData() {
        print("Data Purged")
    }
}
