//
//  GameRules.swift
//  BlackjackEngine
//
//  Configurable casino rules for strategy calculation
//

import Foundation

/// Restriction on when doubling is allowed
enum DoubleOption: Codable, Hashable, Equatable {
    /// Double on any two cards
    case any
    
    /// Double only on specific totals (e.g., 9-11 or 10-11)
    case restricted(Set<Int>)
    
    /// Check if doubling is allowed for a given hand total
    func isAllowed(forTotal total: Int) -> Bool {
        switch self {
        case .any:
            return true
        case .restricted(let allowedTotals):
            return allowedTotals.contains(total)
        }
    }
}

/// Type of surrender allowed
enum SurrenderOption: String, Codable, CaseIterable {
    /// No surrender allowed
    case none
    
    /// Late surrender (after dealer checks for blackjack)
    case late
    
    /// Early surrender (before dealer checks for blackjack)
    case early
    
    var displayName: String {
        switch self {
        case .none: return "No Surrender"
        case .late: return "Late Surrender"
        case .early: return "Early Surrender"
        }
    }
}

/// Complete ruleset for a blackjack game
struct GameRules: Codable, Hashable, Identifiable {
    let id: UUID
    let name: String
    
    // MARK: - Deck Configuration
    
    /// Number of decks in the shoe
    var deckCount: Int
    
    /// Penetration (0.0 to 1.0)
    var penetration: Decimal
    
    // MARK: - Dealer Rules
    
    /// Whether dealer hits on soft 17
    var dealerHitsSoft17: Bool
    
    // MARK: - Player Options
    
    /// Can double after split
    var doubleAfterSplit: Bool
    
    /// Whether player can resplit aces (RSA)
    var resplitAces: Bool
    
    /// Maximum number of hands after splits (typically 4)
    var resplitLimit: Int
    
    /// Restriction on which totals can be doubled
    var doubleRestriction: DoubleOption
    
    // MARK: - Surrender
    
    /// Type of surrender allowed
    var surrenderType: SurrenderOption
    
    // MARK: - Payouts
    
    /// Blackjack payout multiplier (1.5 = 3:2, 1.2 = 6:5, 1.0 = even)
    var blackjackPayout: Decimal
    
    // MARK: - Metadata
    
    /// Optional notes about this ruleset
    var notes: String
    
    /// When this ruleset was created
    var createdDate: Date
    
    // MARK: - Initialization
    
    init(
        id: UUID = UUID(),
        name: String,
        deckCount: Int = 6,
        penetration: Decimal = 0.75,
        dealerHitsSoft17: Bool = false,
        doubleAfterSplit: Bool = true,
        resplitAces: Bool = false,
        resplitLimit: Int = 4,
        doubleRestriction: DoubleOption = .any,
        surrenderType: SurrenderOption = .none,
        blackjackPayout: Decimal = 1.5,
        notes: String = "",
        createdDate: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.deckCount = deckCount
        self.penetration = penetration
        self.dealerHitsSoft17 = dealerHitsSoft17
        self.doubleAfterSplit = doubleAfterSplit
        self.resplitAces = resplitAces
        self.resplitLimit = resplitLimit
        self.doubleRestriction = doubleRestriction
        self.surrenderType = surrenderType
        self.blackjackPayout = blackjackPayout
        self.notes = notes
        self.createdDate = createdDate
    }
    
    // MARK: - Computed Properties
    
    /// Short description of key rules
    var shortDescription: String {
        var parts: [String] = []
        parts.append("\(deckCount)D")
        parts.append(dealerHitsSoft17 ? "H17" : "S17")
        if doubleAfterSplit { parts.append("DAS") }
        if resplitAces { parts.append("RSA") }
        if surrenderType == .late { parts.append("LS") }
        if surrenderType == .early { parts.append("ES") }
        
        let payoutStr: String
        if blackjackPayout == 1.5 {
            payoutStr = "3:2"
        } else if blackjackPayout == 1.2 {
            payoutStr = "6:5"
        } else {
            payoutStr = "1:1"
        }
        parts.append(payoutStr)
        
        return parts.joined(separator: ", ")
    }
    
    /// Whether surrender of any type is available
    var surrenderAllowed: Bool {
        get { surrenderType != .none }
        set { surrenderType = newValue ? .late : .none }
    }
}

// MARK: - CustomStringConvertible

extension GameRules: CustomStringConvertible {
    var description: String {
        "\(name): \(shortDescription)"
    }
}
