//
//  Card.swift
//  BlackjackEngine
//
//  Core card representation with Hi-Lo counting values
//

import Foundation

/// Represents the rank of a playing card
enum CardRank: Int, CaseIterable, Codable, Hashable {
    case two = 2
    case three = 3
    case four = 4
    case five = 5
    case six = 6
    case seven = 7
    case eight = 8
    case nine = 9
    case ten = 10
    case jack = 11
    case queen = 12
    case king = 13
    case ace = 14
    
    /// Hi-Lo counting system value
    /// Low cards (2-6): +1
    /// Neutral (7-9): 0
    /// High cards (10-A): -1
    var hiLoValue: Int {
        switch self {
        case .two, .three, .four, .five, .six:
            return 1
        case .seven, .eight, .nine:
            return 0
        case .ten, .jack, .queen, .king, .ace:
            return -1
        }
    }
    
    /// Blackjack point value
    /// Face cards = 10, Ace = 11 (soft), others = pip value
    var blackjackValue: Int {
        switch self {
        case .ace:
            return 11  // Soft ace, handled separately in hand evaluation
        case .jack, .queen, .king, .ten:
            return 10
        default:
            return self.rawValue
        }
    }
    
    /// Human-readable card symbol
    var displayName: String {
        switch self {
        case .ace: return "A"
        case .king: return "K"
        case .queen: return "Q"
        case .jack: return "J"
        default: return "\(rawValue)"
        }
    }
    
    /// Full card name for accessibility
    var fullName: String {
        switch self {
        case .ace: return "Ace"
        case .king: return "King"
        case .queen: return "Queen"
        case .jack: return "Jack"
        default: return "\(rawValue)"
        }
    }
}

/// Represents a playing card (rank only - suit not needed for strategy)
struct Card: Codable, Hashable, Identifiable {
    let id: UUID
    let rank: CardRank
    
    init(rank: CardRank) {
        self.id = UUID()
        self.rank = rank
    }
    
    init(_ rank: CardRank) {
        self.init(rank: rank)
    }
    
    /// Blackjack point value (delegate to rank)
    var value: Int { rank.blackjackValue }
    
    /// Hi-Lo count value (delegate to rank)
    var countValue: Int { rank.hiLoValue }
    
    /// Display string
    var displayName: String { rank.displayName }
}

// MARK: - Convenience Extensions

extension Card: CustomStringConvertible {
    var description: String { rank.displayName }
}

extension CardRank: Comparable {
    static func < (lhs: CardRank, rhs: CardRank) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
