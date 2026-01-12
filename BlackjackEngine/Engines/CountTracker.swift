//
//  CountTracker.swift
//  BlackjackEngine
//
//  Observable count tracking with true count calculation
//

import Foundation

/// Tracks card counting state throughout a shoe
class CountTracker: ObservableObject {
    
    // MARK: - Published Properties
    
    /// Current running count (Hi-Lo)
    @Published private(set) var runningCount: Int = 0
    
    /// Number of cards seen since last shuffle
    @Published private(set) var cardsSeen: Int = 0
    
    // MARK: - Configuration
    
    /// Total decks in the shoe
    let totalDecks: Int
    
    // MARK: - Initialization
    
    init(totalDecks: Int = 6) {
        self.totalDecks = totalDecks
    }
    
    // MARK: - Card Processing
    
    /// Process a single card (add to count)
    func processCard(_ card: Card) {
        runningCount += card.countValue
        cardsSeen += 1
    }
    
    /// Process multiple cards at once
    func processCards(_ cards: [Card]) {
        for card in cards {
            processCard(card)
        }
    }
    
    /// Manually adjust the running count
    func adjustCount(by delta: Int) {
        runningCount += delta
    }
    
    /// Set the running count directly (for Watch sync or correction)
    func setRunningCount(_ count: Int) {
        runningCount = count
    }
    
    /// Set cards seen (for Watch sync)
    func setCardsSeen(_ count: Int) {
        cardsSeen = max(0, min(count, totalDecks * 52))
    }
    
    // MARK: - Reset
    
    /// Reset count for a new shoe
    func reset() {
        runningCount = 0
        cardsSeen = 0
    }
    
    // MARK: - Count Info
    
    /// Current snapshot of count information
    var currentCountInfo: CountInfo {
        CountInfo(
            runningCount: runningCount,
            cardsSeen: cardsSeen,
            totalDecks: totalDecks
        )
    }
    
    // MARK: - Convenience Properties
    
    /// True count (running count / decks remaining)
    var trueCount: Decimal {
        currentCountInfo.trueCount
    }
    
    /// True count as Double for display
    var trueCountDouble: Double {
        currentCountInfo.trueCountDouble
    }
    
    /// Decks remaining in shoe
    var decksRemaining: Decimal {
        currentCountInfo.decksRemaining
    }
    
    /// Current penetration (0.0 - 1.0)
    var penetration: Decimal {
        currentCountInfo.penetration
    }
    
    /// Confidence level of current count
    var confidence: Decimal {
        currentCountInfo.confidence
    }
    
    /// Whether the count is player-favorable
    var isFavorable: Bool {
        currentCountInfo.isFavorable
    }
}

// MARK: - Validation

extension CountTracker {
    
    /// Check if the current count state is valid
    var isValid: Bool {
        // Cards seen shouldn't exceed total cards
        guard cardsSeen <= totalDecks * 52 else { return false }
        
        // Running count should be within reasonable bounds
        // Maximum possible is if all remaining cards are low (+1 each)
        let maxPossible = totalDecks * 52  // All cards are low
        let minPossible = -totalDecks * 52 // All cards are high
        
        return runningCount >= minPossible && runningCount <= maxPossible
    }
    
    /// Validate and return any issues
    var validationIssues: [String] {
        var issues: [String] = []
        
        if cardsSeen > totalDecks * 52 {
            issues.append("Cards seen exceeds total cards in shoe")
        }
        
        if cardsSeen < 0 {
            issues.append("Cards seen is negative")
        }
        
        // Check if count is impossible given cards seen
        // Simplified check: absolute value shouldn't exceed cards seen
        if abs(runningCount) > cardsSeen {
            issues.append("Running count magnitude exceeds cards seen")
        }
        
        return issues
    }
}
