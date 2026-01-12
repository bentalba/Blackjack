//
//  CountInfo.swift
//  BlackjackEngine
//
//  Card counting information and calculations
//

import Foundation

/// Snapshot of current counting state
struct CountInfo: Equatable {
    /// Current running count (Hi-Lo)
    let runningCount: Int
    
    /// Number of cards seen since last shuffle
    let cardsSeen: Int
    
    /// Total decks in the shoe
    let totalDecks: Int
    
    // MARK: - Computed Properties
    
    /// Estimated decks remaining (floored at 0.25 to prevent div by zero)
    var decksRemaining: Decimal {
        let totalCards = Decimal(totalDecks * 52)
        let remaining = totalCards - Decimal(cardsSeen)
        // Floor at 0.25 decks (13 cards) to prevent extreme values
        return max(remaining / 52, Decimal(0.25))
    }
    
    /// True count = running count / decks remaining
    var trueCount: Decimal {
        Decimal(runningCount) / decksRemaining
    }
    
    /// True count as a Double for display formatting
    var trueCountDouble: Double {
        NSDecimalNumber(decimal: trueCount).doubleValue
    }
    
    /// Shoe penetration (0.0 - 1.0)
    var penetration: Decimal {
        let totalCards = Decimal(totalDecks * 52)
        return Decimal(cardsSeen) / totalCards
    }
    
    /// Penetration as percentage (0-100)
    var penetrationPercentage: Int {
        Int(truncating: (penetration * 100) as NSDecimalNumber)
    }
    
    // MARK: - Confidence
    
    /// Confidence level based on penetration
    /// Deeper penetration = more reliable count
    var confidence: Decimal {
        let pen = NSDecimalNumber(decimal: penetration).doubleValue
        
        if pen < 0.25 {
            return Decimal(0.3)   // Low confidence, early in shoe
        } else if pen < 0.50 {
            return Decimal(0.6)   // Moderate
        } else if pen < 0.75 {
            return Decimal(0.85)  // High
        } else {
            return Decimal(0.95)  // Very high, deep penetration
        }
    }
    
    /// Confidence as percentage
    var confidencePercentage: Int {
        Int(truncating: (confidence * 100) as NSDecimalNumber)
    }
    
    // MARK: - Error Bounds
    
    /// Estimated error bounds on true count
    /// Based on ±0.5 deck estimation error
    var errorBounds: (low: Decimal, high: Decimal) {
        // Assume ±0.5 deck estimation error
        let error = Decimal(0.5) / decksRemaining
        return (trueCount - error, trueCount + error)
    }
    
    /// Error margin for display
    var errorMargin: Decimal {
        Decimal(0.5) / decksRemaining
    }
    
    // MARK: - Display Helpers
    
    /// Formatted true count string
    var trueCountString: String {
        String(format: "%+.1f", trueCountDouble)
    }
    
    /// Formatted decks remaining string
    var decksRemainingString: String {
        String(format: "%.1f", NSDecimalNumber(decimal: decksRemaining).doubleValue)
    }
    
    /// Whether the count is favorable for the player
    var isFavorable: Bool {
        trueCount >= 1
    }
    
    /// Whether the count is highly favorable (betting opportunity)
    var isHighlyFavorable: Bool {
        trueCount >= 2
    }
    
    /// Whether the count is unfavorable
    var isUnfavorable: Bool {
        trueCount <= -1
    }
}

// MARK: - Codable

extension CountInfo: Codable {}

// MARK: - CustomStringConvertible

extension CountInfo: CustomStringConvertible {
    var description: String {
        "RC: \(runningCount), TC: \(trueCountString), Decks Left: \(decksRemainingString)"
    }
}
