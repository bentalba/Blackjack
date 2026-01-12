//
//  StrategyEngine.swift
//  BlackjackEngine
//
//  Core decision engine with O(1) table lookup
//

import Foundation

/// Main strategy engine for blackjack decisions
class StrategyEngine {
    
    // MARK: - Configuration
    
    /// Current game rules
    let rules: GameRules
    
    /// Active deviations (index plays)
    let deviations: [Deviation]
    
    // MARK: - Initialization
    
    init(rules: GameRules = .default, deviations: [Deviation] = Deviation.standardDeviations) {
        self.rules = rules
        self.deviations = deviations
    }
    
    // MARK: - Main Decision Method
    
    /// Calculate optimal decision for a given hand
    /// - Parameters:
    ///   - hand: Player's current hand
    ///   - dealerUpcard: Dealer's visible card
    ///   - countInfo: Current counting information
    /// - Returns: Complete decision with action, rationale, and alternatives
    func decide(
        hand: PlayerHand,
        dealerUpcard: Card,
        countInfo: CountInfo
    ) -> Decision {
        
        // STEP 1: Handle blackjack
        if hand.isBlackjack {
            return Decision(
                action: .stand,
                rationale: .basicStrategy,
                alternatives: [],
                confidence: Decimal(1)
            )
        }
        
        // STEP 2: Check for applicable deviations
        if let deviation = findApplicableDeviation(
            hand: hand,
            dealerUpcard: dealerUpcard,
            trueCount: countInfo.trueCount
        ) {
            let action = adjustForRules(deviation.action, hand: hand)
            return Decision(
                action: action,
                rationale: .indexPlay(deviation: deviation),
                alternatives: calculateAlternatives(hand: hand, dealerUpcard: dealerUpcard, chosen: action),
                confidence: countInfo.confidence
            )
        }
        
        // STEP 3: Look up basic strategy
        var action = lookupBasicStrategy(hand: hand, dealerUpcard: dealerUpcard)
        
        // STEP 4: Adjust for rule restrictions
        action = adjustForRules(action, hand: hand)
        
        // STEP 5: Build response
        return Decision(
            action: action,
            rationale: .basicStrategy,
            alternatives: calculateAlternatives(hand: hand, dealerUpcard: dealerUpcard, chosen: action),
            confidence: countInfo.confidence
        )
    }
    
    // MARK: - Basic Strategy Lookup
    
    /// Look up basic strategy action from tables
    private func lookupBasicStrategy(hand: PlayerHand, dealerUpcard: Card) -> Action {
        let dealerIndex = StrategyTables.dealerIndex(for: dealerUpcard)
        
        // Priority: Pair > Soft > Hard
        
        // Check for pair (and splitting is allowed)
        if hand.isPair && hand.canSplit {
            if let pairRank = hand.pairRank {
                let action = StrategyTables.pairAction(rank: pairRank, dealerIndex: dealerIndex)
                // If pair table says split, check if DAS affects the decision
                if action == .split {
                    // 5-5 should never split (treat as hard 10)
                    if pairRank == .five {
                        return StrategyTables.hardAction(total: 10, dealerIndex: dealerIndex)
                    }
                    return .split
                }
                // If not splitting, fall through to hard/soft logic
                // But some pairs (like 5-5) have specific actions
                if pairRank == .five {
                    return StrategyTables.hardAction(total: 10, dealerIndex: dealerIndex)
                }
            }
        }
        
        // Check for soft hand
        if hand.isSoft {
            if let softTotal = hand.total.soft, softTotal >= 13 && softTotal <= 20 {
                return StrategyTables.softAction(total: softTotal, dealerIndex: dealerIndex)
            }
            // Soft 21 = stand
            if hand.total.soft == 21 {
                return .stand
            }
        }
        
        // Default to hard total
        let hardTotal = hand.total.best
        return StrategyTables.hardAction(total: hardTotal, dealerIndex: dealerIndex)
    }
    
    // MARK: - Deviation Checking
    
    /// Find the first applicable deviation for the current situation
    private func findApplicableDeviation(
        hand: PlayerHand,
        dealerUpcard: Card,
        trueCount: Decimal
    ) -> Deviation? {
        
        for deviation in deviations {
            if deviation.shouldApply(hand: hand, dealerCard: dealerUpcard, trueCount: trueCount) {
                return deviation
            }
        }
        
        return nil
    }
    
    // MARK: - Rule Adjustments
    
    /// Adjust action based on game rules
    private func adjustForRules(_ action: Action, hand: PlayerHand) -> Action {
        switch action {
        case .double:
            // Can't double on 3+ cards
            if !hand.canDouble {
                return .hit
            }
            // Check double restrictions
            let total = hand.total.best
            if !rules.doubleRestriction.isAllowed(forTotal: total) {
                return .hit
            }
            return .double
            
        case .surrender:
            // Check if surrender is allowed
            if rules.surrenderType == .none {
                return .hit
            }
            // Can only surrender on first two cards
            if hand.cards.count != 2 {
                return .hit
            }
            return .surrender
            
        case .split:
            // Can't split if already have 3+ cards
            if !hand.canSplit {
                // Fall back to hard total play
                return .hit
            }
            // Check resplit limits (not tracked here, would need context)
            return .split
            
        default:
            return action
        }
    }
    
    // MARK: - Alternatives
    
    /// Calculate EV differences for alternative actions
    private func calculateAlternatives(
        hand: PlayerHand,
        dealerUpcard: Card,
        chosen: Action
    ) -> [Alternative] {
        
        // Define which actions are possible for this situation
        var possibleActions: [Action] = [.stand, .hit]
        
        if hand.canDouble && rules.doubleRestriction.isAllowed(forTotal: hand.total.best) {
            possibleActions.append(.double)
        }
        
        if hand.canSplit {
            possibleActions.append(.split)
        }
        
        if rules.surrenderType != .none && hand.cards.count == 2 {
            possibleActions.append(.surrender)
        }
        
        // Remove chosen action and sort by estimated EV delta
        // (Simplified: we don't have full EV calculation, use rough estimates)
        let alternatives = possibleActions
            .filter { $0 != chosen }
            .map { action -> Alternative in
                let evDelta = estimateEVDelta(from: chosen, to: action, hand: hand)
                return Alternative(action: action, evDelta: evDelta)
            }
            .sorted { $0.evDelta > $1.evDelta }  // Best alternatives first
        
        return alternatives
    }
    
    /// Rough EV delta estimate (placeholder for full calculation)
    private func estimateEVDelta(from optimal: Action, to alternative: Action, hand: PlayerHand) -> Decimal {
        // Simplified estimates based on typical EV differences
        // In a full implementation, this would use simulation or exact calculation
        
        switch (optimal, alternative) {
        case (.stand, .hit):
            return Decimal(-0.05)
        case (.hit, .stand):
            return Decimal(-0.05)
        case (.double, .hit):
            return Decimal(-0.10)
        case (.hit, .double):
            return Decimal(-0.08)
        case (.split, .hit):
            return Decimal(-0.15)
        case (.surrender, .hit):
            return Decimal(-0.03)
        case (.stand, .surrender):
            return Decimal(-0.10)
        default:
            return Decimal(-0.10)
        }
    }
}

// MARK: - Public API

extension StrategyEngine {
    
    /// Quick decision without count (uses running count = 0)
    func decide(hand: PlayerHand, dealerUpcard: Card) -> Decision {
        let countInfo = CountInfo(runningCount: 0, cardsSeen: 0, totalDecks: rules.deckCount)
        return decide(hand: hand, dealerUpcard: dealerUpcard, countInfo: countInfo)
    }
    
    /// Create a new engine with different rules
    func with(rules: GameRules) -> StrategyEngine {
        StrategyEngine(rules: rules, deviations: deviations)
    }
    
    /// Create a new engine with different deviations
    func with(deviations: [Deviation]) -> StrategyEngine {
        StrategyEngine(rules: rules, deviations: deviations)
    }
}
