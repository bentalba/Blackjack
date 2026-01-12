//
//  PlayerHand.swift
//  BlackjackEngine
//
//  Hand representation with total calculation and state queries
//

import Foundation

/// Represents the total value of a blackjack hand
struct HandTotal: Equatable {
    /// Hard total (all aces counted as 1)
    let hard: Int
    
    /// Soft total (one ace counted as 11), nil if no usable ace
    let soft: Int?
    
    /// Best playable total (soft if ≤21, else hard)
    var best: Int {
        if let soft = soft, soft <= 21 {
            return soft
        }
        return hard
    }
    
    /// Whether this hand is busted
    var isBusted: Bool {
        hard > 21
    }
    
    /// Display string showing the hand value
    var displayString: String {
        if let soft = soft, soft <= 21, soft != hard {
            return "Soft \(soft)"
        }
        return "\(hard)"
    }
}

/// Represents a player's hand of cards
struct PlayerHand: Equatable {
    let cards: [Card]
    
    init(cards: [Card]) {
        self.cards = cards
    }
    
    /// Convenience initializer from card ranks
    init(_ ranks: CardRank...) {
        self.cards = ranks.map { Card(rank: $0) }
    }
    
    // MARK: - Computed Properties
    
    /// Calculate the hand total (hard and soft values)
    var total: HandTotal {
        var hard = 0
        var aceCount = 0
        
        for card in cards {
            if card.rank == .ace {
                aceCount += 1
                hard += 1  // Count ace as 1 initially
            } else {
                hard += card.value
            }
        }
        
        // Check if we can use one ace as 11 (soft hand)
        var soft: Int? = nil
        if aceCount > 0 && hard + 10 <= 21 {
            soft = hard + 10
        }
        
        return HandTotal(hard: hard, soft: soft)
    }
    
    /// Whether this is a pair (two cards of same rank)
    var isPair: Bool {
        guard cards.count == 2 else { return false }
        return cards[0].rank == cards[1].rank
    }
    
    /// Whether this hand contains a soft ace (ace counted as 11)
    var isSoft: Bool {
        total.soft != nil && total.soft! <= 21
    }
    
    /// Whether this hand can be split (true pair, same rank)
    var canSplit: Bool {
        guard cards.count == 2 else { return false }
        return cards[0].rank == cards[1].rank
    }
    
    /// Whether this hand can double (exactly 2 cards)
    var canDouble: Bool {
        cards.count == 2
    }
    
    /// Whether this hand is busted (over 21)
    var isBusted: Bool {
        total.isBusted
    }
    
    /// Whether this is a natural blackjack (A + 10-value, first 2 cards)
    var isBlackjack: Bool {
        guard cards.count == 2 else { return false }
        return total.soft == 21
    }
    
    /// The pair rank if this is a pair, nil otherwise
    var pairRank: CardRank? {
        guard isPair else { return nil }
        return cards[0].rank
    }
    
    // MARK: - Mutation
    
    /// Returns a new hand with an additional card
    func adding(_ card: Card) -> PlayerHand {
        PlayerHand(cards: cards + [card])
    }
    
    /// Returns a new hand with additional cards
    func adding(_ newCards: [Card]) -> PlayerHand {
        PlayerHand(cards: cards + newCards)
    }
}

// MARK: - CustomStringConvertible

extension PlayerHand: CustomStringConvertible {
    var description: String {
        let cardStr = cards.map(\.displayName).joined(separator: " ")
        return "\(cardStr) (\(total.displayString))"
    }
}

// MARK: - Codable

extension PlayerHand: Codable {
    enum CodingKeys: String, CodingKey {
        case cards
    }
}
