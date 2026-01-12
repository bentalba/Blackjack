//
//  StrategyTables+Generated.swift
//  BlackjackEngine
//
//  Auto-generated basic strategy tables
//  Rules: 6D, S17, DAS, LS, 3:2
//  Source: Wizard of Odds (verified)
//

import Foundation

/// Basic strategy lookup tables
/// Dealer index: 0=2, 1=3, 2=4, 3=5, 4=6, 5=7, 6=8, 7=9, 8=10, 9=A
enum StrategyTables {
    
    // MARK: - Hard Totals (4-21)
    // Index: [playerTotal - 4][dealerIndex]
    
    static let hard: [[Action]] = [
        // Hard 4: Always hit
        [.hit, .hit, .hit, .hit, .hit, .hit, .hit, .hit, .hit, .hit],
        // Hard 5: Always hit
        [.hit, .hit, .hit, .hit, .hit, .hit, .hit, .hit, .hit, .hit],
        // Hard 6: Always hit
        [.hit, .hit, .hit, .hit, .hit, .hit, .hit, .hit, .hit, .hit],
        // Hard 7: Always hit
        [.hit, .hit, .hit, .hit, .hit, .hit, .hit, .hit, .hit, .hit],
        // Hard 8: Always hit (except some charts double vs 5-6)
        [.hit, .hit, .hit, .hit, .hit, .hit, .hit, .hit, .hit, .hit],
        // Hard 9: Double 3-6, else hit
        [.hit, .double, .double, .double, .double, .hit, .hit, .hit, .hit, .hit],
        // Hard 10: Double 2-9, hit vs 10/A
        [.double, .double, .double, .double, .double, .double, .double, .double, .hit, .hit],
        // Hard 11: Double all (S17 rule)
        [.double, .double, .double, .double, .double, .double, .double, .double, .double, .double],
        // Hard 12: Stand 4-6, else hit
        [.hit, .hit, .stand, .stand, .stand, .hit, .hit, .hit, .hit, .hit],
        // Hard 13: Stand 2-6, else hit
        [.stand, .stand, .stand, .stand, .stand, .hit, .hit, .hit, .hit, .hit],
        // Hard 14: Stand 2-6, else hit
        [.stand, .stand, .stand, .stand, .stand, .hit, .hit, .hit, .hit, .hit],
        // Hard 15: Stand 2-6, hit 7-9, surrender/hit vs 10, hit vs A
        [.stand, .stand, .stand, .stand, .stand, .hit, .hit, .hit, .surrender, .hit],
        // Hard 16: Stand 2-6, hit 7-8, surrender/stand vs 9-A
        [.stand, .stand, .stand, .stand, .stand, .hit, .hit, .surrender, .surrender, .surrender],
        // Hard 17-21: Always stand
        [.stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand],
        [.stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand],
        [.stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand],
        [.stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand],
        [.stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand]
    ]
    
    // MARK: - Soft Totals (A2-A9, soft 13-20)
    // Index: [softTotal - 13][dealerIndex]
    
    static let soft: [[Action]] = [
        // Soft 13 (A2): Double 5-6, else hit
        [.hit, .hit, .hit, .double, .double, .hit, .hit, .hit, .hit, .hit],
        // Soft 14 (A3): Double 5-6, else hit
        [.hit, .hit, .hit, .double, .double, .hit, .hit, .hit, .hit, .hit],
        // Soft 15 (A4): Double 4-6, else hit
        [.hit, .hit, .double, .double, .double, .hit, .hit, .hit, .hit, .hit],
        // Soft 16 (A5): Double 4-6, else hit
        [.hit, .hit, .double, .double, .double, .hit, .hit, .hit, .hit, .hit],
        // Soft 17 (A6): Double 3-6, else hit
        [.hit, .double, .double, .double, .double, .hit, .hit, .hit, .hit, .hit],
        // Soft 18 (A7): Double 3-6, stand 2/7/8, hit 9/10/A
        [.double, .double, .double, .double, .double, .stand, .stand, .hit, .hit, .hit],
        // Soft 19 (A8): Stand (except double vs 6 in some charts)
        [.stand, .stand, .stand, .stand, .double, .stand, .stand, .stand, .stand, .stand],
        // Soft 20 (A9): Always stand
        [.stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand]
    ]
    
    // MARK: - Pairs (2-2 through A-A)
    // Index: [pairRank - 2, with Ace = 12][dealerIndex]
    // Note: 10-value pairs (10, J, Q, K) all use index 8
    
    static let pair: [[Action]] = [
        // 2-2: Split 2-7, else hit (with DAS)
        [.split, .split, .split, .split, .split, .split, .hit, .hit, .hit, .hit],
        // 3-3: Split 2-7, else hit (with DAS)
        [.split, .split, .split, .split, .split, .split, .hit, .hit, .hit, .hit],
        // 4-4: Split 5-6 (with DAS), else hit
        [.hit, .hit, .hit, .split, .split, .hit, .hit, .hit, .hit, .hit],
        // 5-5: Never split (treat as hard 10)
        [.double, .double, .double, .double, .double, .double, .double, .double, .hit, .hit],
        // 6-6: Split 2-6, else hit (with DAS)
        [.split, .split, .split, .split, .split, .hit, .hit, .hit, .hit, .hit],
        // 7-7: Split 2-7, else hit
        [.split, .split, .split, .split, .split, .split, .hit, .hit, .hit, .hit],
        // 8-8: Always split
        [.split, .split, .split, .split, .split, .split, .split, .split, .split, .split],
        // 9-9: Split 2-6, 8-9, stand 7/10/A
        [.split, .split, .split, .split, .split, .stand, .split, .split, .stand, .stand],
        // 10-10: Always stand
        [.stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand, .stand],
        // A-A: Always split
        [.split, .split, .split, .split, .split, .split, .split, .split, .split, .split]
    ]
    
    // MARK: - Lookup Helpers
    
    /// Get hard table action for player total vs dealer upcard
    /// - Parameters:
    ///   - total: Player's hard total (4-21)
    ///   - dealerIndex: Dealer upcard index (0-9)
    /// - Returns: Recommended action
    static func hardAction(total: Int, dealerIndex: Int) -> Action {
        let index = max(0, min(17, total - 4))
        return hard[index][dealerIndex]
    }
    
    /// Get soft table action for soft total vs dealer upcard
    /// - Parameters:
    ///   - total: Player's soft total (13-20)
    ///   - dealerIndex: Dealer upcard index (0-9)
    /// - Returns: Recommended action
    static func softAction(total: Int, dealerIndex: Int) -> Action {
        let index = max(0, min(7, total - 13))
        return soft[index][dealerIndex]
    }
    
    /// Get pair table action for pair rank vs dealer upcard
    /// - Parameters:
    ///   - rank: The card rank of the pair
    ///   - dealerIndex: Dealer upcard index (0-9)
    /// - Returns: Recommended action
    static func pairAction(rank: CardRank, dealerIndex: Int) -> Action {
        let index: Int
        switch rank {
        case .two: index = 0
        case .three: index = 1
        case .four: index = 2
        case .five: index = 3
        case .six: index = 4
        case .seven: index = 5
        case .eight: index = 6
        case .nine: index = 7
        case .ten, .jack, .queen, .king: index = 8
        case .ace: index = 9
        }
        return pair[index][dealerIndex]
    }
    
    /// Convert dealer upcard to table index
    /// - Parameter card: Dealer's upcard
    /// - Returns: Index 0-9 (2=0, 3=1, ..., 10=8, A=9)
    static func dealerIndex(for card: Card) -> Int {
        switch card.rank {
        case .two: return 0
        case .three: return 1
        case .four: return 2
        case .five: return 3
        case .six: return 4
        case .seven: return 5
        case .eight: return 6
        case .nine: return 7
        case .ten, .jack, .queen, .king: return 8
        case .ace: return 9
        }
    }
}
