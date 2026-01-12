//
//  Deviation.swift
//  BlackjackEngine
//
//  Index play deviations from basic strategy
//

import Foundation

/// Condition for when a deviation applies to a player hand
enum PlayerCondition: Codable, Hashable, Equatable {
    /// Hard total (e.g., hard 16)
    case hardTotal(Int)
    
    /// Soft total (e.g., soft 18 = A7)
    case softTotal(Int)
    
    /// Pair of specific rank (e.g., pair of 10s)
    case pair(CardRank)
    
    /// Any hand (used for insurance)
    case any
    
    /// Description for display
    var description: String {
        switch self {
        case .hardTotal(let total):
            return "Hard \(total)"
        case .softTotal(let total):
            return "Soft \(total)"
        case .pair(let rank):
            return "\(rank.displayName)\(rank.displayName)"
        case .any:
            return "Any Hand"
        }
    }
    
    /// Check if this condition matches a given hand
    func matches(_ hand: PlayerHand) -> Bool {
        switch self {
        case .hardTotal(let total):
            return !hand.isSoft && hand.total.hard == total
        case .softTotal(let total):
            return hand.isSoft && hand.total.soft == total
        case .pair(let rank):
            return hand.isPair && hand.cards[0].rank == rank
        case .any:
            return true
        }
    }
}

/// An index play deviation from basic strategy
struct Deviation: Codable, Identifiable, Hashable, Equatable {
    let id: UUID
    
    /// Human-readable name (e.g., "Insurance at +3")
    let name: String
    
    /// Player hand condition for this deviation
    let playerCondition: PlayerCondition
    
    /// Dealer upcard that triggers this deviation
    let dealerUpcard: CardRank
    
    /// True count threshold at which to deviate
    /// Positive = deviate when TC >= threshold
    /// Negative = deviate when TC <= threshold
    let trueCountThreshold: Decimal
    
    /// Action to take when deviation applies
    let action: Action
    
    /// Source of this deviation (e.g., "Illustrious 18", "Fab 4")
    let source: String
    
    /// Priority for display ordering (lower = more important)
    let priority: Int
    
    // MARK: - Initialization
    
    init(
        id: UUID = UUID(),
        name: String,
        playerCondition: PlayerCondition,
        dealerUpcard: CardRank,
        trueCountThreshold: Decimal,
        action: Action,
        source: String,
        priority: Int = 0
    ) {
        self.id = id
        self.name = name
        self.playerCondition = playerCondition
        self.dealerUpcard = dealerUpcard
        self.trueCountThreshold = trueCountThreshold
        self.action = action
        self.source = source
        self.priority = priority
    }
    
    // MARK: - Checking
    
    /// Check if this deviation applies given the current true count
    /// For positive thresholds: deviate when TC >= threshold
    /// For negative thresholds: deviate when TC <= threshold
    func applies(trueCount: Decimal) -> Bool {
        if trueCountThreshold >= 0 {
            return trueCount >= trueCountThreshold
        } else {
            return trueCount <= trueCountThreshold
        }
    }
    
    /// Full check: hand matches, dealer matches, and count triggers
    func shouldApply(
        hand: PlayerHand,
        dealerCard: Card,
        trueCount: Decimal
    ) -> Bool {
        // Check player condition
        guard playerCondition.matches(hand) else { return false }
        
        // Check dealer upcard (10-value cards all match .ten)
        let dealerMatches: Bool
        switch dealerUpcard {
        case .ten, .jack, .queen, .king:
            dealerMatches = [.ten, .jack, .queen, .king].contains(dealerCard.rank)
        default:
            dealerMatches = dealerCard.rank == dealerUpcard
        }
        guard dealerMatches else { return false }
        
        // Check true count threshold
        return applies(trueCount: trueCount)
    }
}

// MARK: - CustomStringConvertible

extension Deviation: CustomStringConvertible {
    var description: String {
        let thresholdStr = trueCountThreshold >= 0 ? "+\(trueCountThreshold)" : "\(trueCountThreshold)"
        return "\(name): \(action.symbol) at TC \(thresholdStr)"
    }
}
