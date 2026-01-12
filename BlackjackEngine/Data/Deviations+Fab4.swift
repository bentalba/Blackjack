//
//  Deviations+Fab4.swift
//  BlackjackEngine
//
//  The Fab 4 - Most profitable surrender deviations
//

import Foundation

extension Deviation {
    
    /// The Fab 4 surrender deviations
    /// These are the most valuable surrender index plays
    /// Source: Don Schlesinger's "Blackjack Attack"
    static let fab4: [Deviation] = [
        
        // #1 - 14 vs 10: Surrender at TC >= +3
        Deviation(
            name: "14 vs 10: Surrender",
            playerCondition: .hardTotal(14),
            dealerUpcard: .ten,
            trueCountThreshold: 3,
            action: .surrender,
            source: "Fab 4",
            priority: 1
        ),
        
        // #2 - 15 vs 10: Surrender at TC >= 0
        Deviation(
            name: "15 vs 10: Surrender",
            playerCondition: .hardTotal(15),
            dealerUpcard: .ten,
            trueCountThreshold: 0,
            action: .surrender,
            source: "Fab 4",
            priority: 2
        ),
        
        // #3 - 15 vs 9: Surrender at TC >= +2
        Deviation(
            name: "15 vs 9: Surrender",
            playerCondition: .hardTotal(15),
            dealerUpcard: .nine,
            trueCountThreshold: 2,
            action: .surrender,
            source: "Fab 4",
            priority: 3
        ),
        
        // #4 - 15 vs A: Surrender at TC >= +1
        Deviation(
            name: "15 vs A: Surrender",
            playerCondition: .hardTotal(15),
            dealerUpcard: .ace,
            trueCountThreshold: 1,
            action: .surrender,
            source: "Fab 4",
            priority: 4
        )
    ]
    
    /// Combined Illustrious 18 + Fab 4
    static let standardDeviations: [Deviation] = illustrious18 + fab4
}
