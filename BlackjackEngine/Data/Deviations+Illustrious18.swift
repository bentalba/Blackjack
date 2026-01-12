//
//  Deviations+Illustrious18.swift
//  BlackjackEngine
//
//  The Illustrious 18 - Most profitable index plays
//

import Foundation

extension Deviation {
    
    /// The Illustrious 18 deviations from basic strategy
    /// These are the most valuable index plays based on expected value gain
    /// Source: Don Schlesinger's "Blackjack Attack"
    static let illustrious18: [Deviation] = [
        
        // #1 - Insurance
        Deviation(
            name: "Insurance",
            playerCondition: .any,
            dealerUpcard: .ace,
            trueCountThreshold: 3,
            action: .stand,  // Take insurance (modeled as action marker)
            source: "Illustrious 18",
            priority: 1
        ),
        
        // #2 - 16 vs 10: Stand at TC >= 0
        Deviation(
            name: "16 vs 10: Stand",
            playerCondition: .hardTotal(16),
            dealerUpcard: .ten,
            trueCountThreshold: 0,
            action: .stand,
            source: "Illustrious 18",
            priority: 2
        ),
        
        // #3 - 15 vs 10: Stand at TC >= +4
        Deviation(
            name: "15 vs 10: Stand",
            playerCondition: .hardTotal(15),
            dealerUpcard: .ten,
            trueCountThreshold: 4,
            action: .stand,
            source: "Illustrious 18",
            priority: 3
        ),
        
        // #4 - 10 vs 10: Double at TC >= +4
        Deviation(
            name: "10 vs 10: Double",
            playerCondition: .hardTotal(10),
            dealerUpcard: .ten,
            trueCountThreshold: 4,
            action: .double,
            source: "Illustrious 18",
            priority: 4
        ),
        
        // #5 - 12 vs 3: Stand at TC >= +2
        Deviation(
            name: "12 vs 3: Stand",
            playerCondition: .hardTotal(12),
            dealerUpcard: .three,
            trueCountThreshold: 2,
            action: .stand,
            source: "Illustrious 18",
            priority: 5
        ),
        
        // #6 - 12 vs 2: Stand at TC >= +3
        Deviation(
            name: "12 vs 2: Stand",
            playerCondition: .hardTotal(12),
            dealerUpcard: .two,
            trueCountThreshold: 3,
            action: .stand,
            source: "Illustrious 18",
            priority: 6
        ),
        
        // #7 - 11 vs A: Double at TC >= +1
        Deviation(
            name: "11 vs A: Double",
            playerCondition: .hardTotal(11),
            dealerUpcard: .ace,
            trueCountThreshold: 1,
            action: .double,
            source: "Illustrious 18",
            priority: 7
        ),
        
        // #8 - 9 vs 2: Double at TC >= +1
        Deviation(
            name: "9 vs 2: Double",
            playerCondition: .hardTotal(9),
            dealerUpcard: .two,
            trueCountThreshold: 1,
            action: .double,
            source: "Illustrious 18",
            priority: 8
        ),
        
        // #9 - 10 vs A: Double at TC >= +4
        Deviation(
            name: "10 vs A: Double",
            playerCondition: .hardTotal(10),
            dealerUpcard: .ace,
            trueCountThreshold: 4,
            action: .double,
            source: "Illustrious 18",
            priority: 9
        ),
        
        // #10 - 9 vs 7: Double at TC >= +3
        Deviation(
            name: "9 vs 7: Double",
            playerCondition: .hardTotal(9),
            dealerUpcard: .seven,
            trueCountThreshold: 3,
            action: .double,
            source: "Illustrious 18",
            priority: 10
        ),
        
        // #11 - 16 vs 9: Stand at TC >= +5
        Deviation(
            name: "16 vs 9: Stand",
            playerCondition: .hardTotal(16),
            dealerUpcard: .nine,
            trueCountThreshold: 5,
            action: .stand,
            source: "Illustrious 18",
            priority: 11
        ),
        
        // #12 - 13 vs 2: Hit at TC <= -1
        Deviation(
            name: "13 vs 2: Hit",
            playerCondition: .hardTotal(13),
            dealerUpcard: .two,
            trueCountThreshold: -1,
            action: .hit,
            source: "Illustrious 18",
            priority: 12
        ),
        
        // #13 - 12 vs 4: Hit at TC <= 0
        Deviation(
            name: "12 vs 4: Hit",
            playerCondition: .hardTotal(12),
            dealerUpcard: .four,
            trueCountThreshold: 0,
            action: .hit,
            source: "Illustrious 18",
            priority: 13
        ),
        
        // #14 - 12 vs 5: Hit at TC <= -2
        Deviation(
            name: "12 vs 5: Hit",
            playerCondition: .hardTotal(12),
            dealerUpcard: .five,
            trueCountThreshold: -2,
            action: .hit,
            source: "Illustrious 18",
            priority: 14
        ),
        
        // #15 - 12 vs 6: Hit at TC <= -1
        Deviation(
            name: "12 vs 6: Hit",
            playerCondition: .hardTotal(12),
            dealerUpcard: .six,
            trueCountThreshold: -1,
            action: .hit,
            source: "Illustrious 18",
            priority: 15
        ),
        
        // #16 - 13 vs 3: Hit at TC <= -2
        Deviation(
            name: "13 vs 3: Hit",
            playerCondition: .hardTotal(13),
            dealerUpcard: .three,
            trueCountThreshold: -2,
            action: .hit,
            source: "Illustrious 18",
            priority: 16
        ),
        
        // #17 - TT vs 5: Split at TC >= +5
        Deviation(
            name: "TT vs 5: Split",
            playerCondition: .pair(.ten),
            dealerUpcard: .five,
            trueCountThreshold: 5,
            action: .split,
            source: "Illustrious 18",
            priority: 17
        ),
        
        // #18 - TT vs 6: Split at TC >= +4
        Deviation(
            name: "TT vs 6: Split",
            playerCondition: .pair(.ten),
            dealerUpcard: .six,
            trueCountThreshold: 4,
            action: .split,
            source: "Illustrious 18",
            priority: 18
        )
    ]
}
