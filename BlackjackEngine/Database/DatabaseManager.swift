//
//  DatabaseManager.swift
//  BlackjackEngine
//
//  Local SQLite persistence with GRDB
//

import Foundation

// Note: This file requires GRDB package to be added to the project
// Add via SPM: https://github.com/groue/GRDB.swift

/// Database manager for local persistence
/// Uses GRDB for SQLite operations
class DatabaseManager {
    
    // MARK: - Singleton
    
    static let shared = DatabaseManager()
    
    // MARK: - Properties
    
    private var dbPath: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("blackjack.db")
    }
    
    // MARK: - Initialization
    
    private init() {
        // Database setup would happen here with GRDB
        // For now, we'll use UserDefaults as a simpler alternative
    }
    
    // MARK: - Game Rules CRUD
    
    /// Save a custom game rules profile
    func saveGameRules(_ rules: GameRules) throws {
        var allRules = try loadAllGameRules()
        
        // Update or append
        if let index = allRules.firstIndex(where: { $0.id == rules.id }) {
            allRules[index] = rules
        } else {
            allRules.append(rules)
        }
        
        let data = try JSONEncoder().encode(allRules)
        UserDefaults.standard.set(data, forKey: "custom_game_rules")
    }
    
    /// Load all saved game rules
    func loadAllGameRules() throws -> [GameRules] {
        guard let data = UserDefaults.standard.data(forKey: "custom_game_rules") else {
            return []
        }
        return try JSONDecoder().decode([GameRules].self, from: data)
    }
    
    /// Delete a game rules profile
    func deleteGameRules(id: UUID) throws {
        var allRules = try loadAllGameRules()
        allRules.removeAll { $0.id == id }
        
        let data = try JSONEncoder().encode(allRules)
        UserDefaults.standard.set(data, forKey: "custom_game_rules")
    }
    
    // MARK: - Training Sessions
    
    /// Save a training session
    func saveTrainingSession(_ session: TrainingSession) throws {
        var sessions = try loadTrainingSessions()
        sessions.append(session)
        
        // Keep only last 100 sessions
        if sessions.count > 100 {
            sessions = Array(sessions.suffix(100))
        }
        
        let data = try JSONEncoder().encode(sessions)
        UserDefaults.standard.set(data, forKey: "training_sessions")
    }
    
    /// Load all training sessions
    func loadTrainingSessions() throws -> [TrainingSession] {
        guard let data = UserDefaults.standard.data(forKey: "training_sessions") else {
            return []
        }
        return try JSONDecoder().decode([TrainingSession].self, from: data)
    }
    
    // MARK: - Weak Spots
    
    /// Save weak spot data
    func saveWeakSpots(_ weakSpots: [String: ScenarioPerformance]) throws {
        let data = try JSONEncoder().encode(weakSpots)
        UserDefaults.standard.set(data, forKey: "weak_spots")
    }
    
    /// Load weak spots
    func loadWeakSpots() throws -> [String: ScenarioPerformance] {
        guard let data = UserDefaults.standard.data(forKey: "weak_spots") else {
            return [:]
        }
        return try JSONDecoder().decode([String: ScenarioPerformance].self, from: data)
    }
    
    // MARK: - Statistics
    
    /// Save overall statistics
    func saveOverallStats(_ stats: OverallStats) throws {
        let data = try JSONEncoder().encode(stats)
        UserDefaults.standard.set(data, forKey: "overall_stats")
    }
    
    /// Load overall statistics
    func loadOverallStats() throws -> OverallStats {
        guard let data = UserDefaults.standard.data(forKey: "overall_stats") else {
            return OverallStats()
        }
        return try JSONDecoder().decode(OverallStats.self, from: data)
    }
    
    // MARK: - Data Export
    
    /// Export all data to JSON
    func exportAllData() throws -> Data {
        let exportData = ExportData(
            gameRules: try loadAllGameRules(),
            sessions: try loadTrainingSessions(),
            weakSpots: try loadWeakSpots(),
            overallStats: try loadOverallStats(),
            exportDate: Date()
        )
        
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        
        return try encoder.encode(exportData)
    }
    
    /// Import data from JSON
    func importData(_ data: Data) throws {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        let importData = try decoder.decode(ExportData.self, from: data)
        
        // Merge game rules
        for rules in importData.gameRules {
            try saveGameRules(rules)
        }
        
        // Merge sessions
        for session in importData.sessions {
            try saveTrainingSession(session)
        }
        
        // Merge weak spots
        var currentWeakSpots = try loadWeakSpots()
        for (key, value) in importData.weakSpots {
            if let existing = currentWeakSpots[key] {
                // Combine counts
                currentWeakSpots[key] = ScenarioPerformance(
                    id: key,
                    errorCount: existing.errorCount + value.errorCount,
                    practiceCount: existing.practiceCount + value.practiceCount,
                    lastPracticed: max(existing.lastPracticed, value.lastPracticed)
                )
            } else {
                currentWeakSpots[key] = value
            }
        }
        try saveWeakSpots(currentWeakSpots)
    }
    
    // MARK: - Clear Data
    
    /// Clear all training data
    func clearTrainingData() {
        UserDefaults.standard.removeObject(forKey: "training_sessions")
        UserDefaults.standard.removeObject(forKey: "weak_spots")
        UserDefaults.standard.removeObject(forKey: "overall_stats")
    }
    
    /// Clear all data including custom rules
    func clearAllData() {
        clearTrainingData()
        UserDefaults.standard.removeObject(forKey: "custom_game_rules")
    }
}

// MARK: - Supporting Types

/// A complete training session record
struct TrainingSession: Codable, Identifiable {
    let id: UUID
    let startedAt: Date
    let endedAt: Date
    let totalHands: Int
    let correctHands: Int
    let focusArea: String
    
    var accuracy: Double {
        guard totalHands > 0 else { return 0 }
        return Double(correctHands) / Double(totalHands)
    }
    
    var duration: TimeInterval {
        endedAt.timeIntervalSince(startedAt)
    }
}

/// Overall accumulated statistics
struct OverallStats: Codable {
    var totalHands: Int = 0
    var totalCorrect: Int = 0
    var totalTimeMs: Int = 0
    var sessionsCompleted: Int = 0
    
    var accuracy: Double {
        guard totalHands > 0 else { return 0 }
        return Double(totalCorrect) / Double(totalHands)
    }
    
    var averageTimeMs: Int {
        guard totalHands > 0 else { return 0 }
        return totalTimeMs / totalHands
    }
}

/// Container for data export/import
struct ExportData: Codable {
    let gameRules: [GameRules]
    let sessions: [TrainingSession]
    let weakSpots: [String: ScenarioPerformance]
    let overallStats: OverallStats
    let exportDate: Date
}
