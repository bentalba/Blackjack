//
//  GameRules+Presets.swift
//  BlackjackEngine
//
//  Bundled casino rule presets
//

import Foundation

extension GameRules {
    
    // MARK: - Vegas Presets
    
    /// Standard Vegas Strip rules (6 deck, S17, DAS, LS, 3:2)
    static let vegasStripStandard = GameRules(
        name: "Vegas Strip Standard",
        deckCount: 6,
        penetration: 0.75,
        dealerHitsSoft17: false,  // S17
        doubleAfterSplit: true,
        resplitAces: false,
        resplitLimit: 4,
        doubleRestriction: .any,
        surrenderType: .late,
        blackjackPayout: 1.5,     // 3:2
        notes: "Typical Vegas Strip 6-deck shoe game"
    )
    
    /// Downtown Vegas rules (2 deck, H17)
    static let downtownVegas = GameRules(
        name: "Downtown Vegas",
        deckCount: 2,
        penetration: 0.65,
        dealerHitsSoft17: true,   // H17
        doubleAfterSplit: true,
        resplitAces: false,
        resplitLimit: 4,
        doubleRestriction: .any,
        surrenderType: .none,
        blackjackPayout: 1.5,     // 3:2
        notes: "Typical Downtown Las Vegas double-deck game"
    )
    
    /// Vegas 6:5 game (worse for player)
    static let vegas6to5 = GameRules(
        name: "Vegas 6:5",
        deckCount: 6,
        penetration: 0.75,
        dealerHitsSoft17: true,
        doubleAfterSplit: true,
        resplitAces: false,
        resplitLimit: 4,
        doubleRestriction: .any,
        surrenderType: .none,
        blackjackPayout: 1.2,     // 6:5
        notes: "6:5 blackjack payout - avoid if possible"
    )
    
    /// Single deck Vegas (best odds if available)
    static let singleDeck = GameRules(
        name: "Single Deck",
        deckCount: 1,
        penetration: 0.65,
        dealerHitsSoft17: true,
        doubleAfterSplit: false,
        resplitAces: false,
        resplitLimit: 2,
        doubleRestriction: .restricted([10, 11]),
        surrenderType: .none,
        blackjackPayout: 1.5,
        notes: "Single deck with restricted rules"
    )
    
    // MARK: - European Presets
    
    /// European no-hole-card rules
    static let europeanNoHole = GameRules(
        name: "European No-Hole-Card",
        deckCount: 6,
        penetration: 0.70,
        dealerHitsSoft17: true,   // H17 common in Europe
        doubleAfterSplit: false,
        resplitAces: false,
        resplitLimit: 3,
        doubleRestriction: .restricted([9, 10, 11]),
        surrenderType: .none,
        blackjackPayout: 1.5,
        notes: "European rules - no hole card, ENHC strategy differs"
    )
    
    // MARK: - Atlantic City
    
    /// Atlantic City standard rules
    static let atlanticCity = GameRules(
        name: "Atlantic City",
        deckCount: 8,
        penetration: 0.75,
        dealerHitsSoft17: false,  // S17
        doubleAfterSplit: true,
        resplitAces: true,
        resplitLimit: 4,
        doubleRestriction: .any,
        surrenderType: .late,
        blackjackPayout: 1.5,
        notes: "Standard Atlantic City 8-deck shoe"
    )
    
    // MARK: - Presets Array
    
    /// All available preset rulesets
    static let allPresets: [GameRules] = [
        .vegasStripStandard,
        .downtownVegas,
        .singleDeck,
        .atlanticCity,
        .europeanNoHole,
        .vegas6to5
    ]
    
    /// Default ruleset
    static let `default` = vegasStripStandard
}
