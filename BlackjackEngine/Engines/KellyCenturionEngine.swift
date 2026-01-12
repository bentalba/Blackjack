//
//  KellyCenturionEngine.swift
//  BlackjackEngine
//
//  Advanced fractional Kelly betting strategy with
//  100-level "Centurion" progression system.
//

import Foundation

/// The main engine for calculating optimal bet sizes and managing progression
class KellyCenturionEngine: ObservableObject {
    
    // MARK: - Types
    
    struct KellyParameters: Codable {
        var bankroll: Decimal
        var odds: Decimal = 1.0           // Even money usually
        var kellyFraction: Decimal = 1.0  // 1.0 = Full Kelly
        var maxBetPercent: Decimal = 0.02 // Max 2% of bankroll
    }
    
    struct ProgressionState: Codable {
        var currentLevel: Int = 1
        var currentBankroll: Decimal
        var startingBankrollForLevel: Decimal
        var levelHistory: [LevelTransition] = []
        var recentOutcomes: [HandOutcome] = [] // For trend analysis
        
        // Progress to next level (0.0 - 1.0)
        func progressToNext(targetMultiplier: Decimal) -> Decimal {
            let gain = currentBankroll - startingBankrollForLevel
            let targetGain = startingBankrollForLevel * (targetMultiplier - 1.0)
            guard targetGain > 0 else { return 0 }
            return max(0, min(1, gain / targetGain))
        }
    }
    
    // MARK: - Published State
    
    @Published var state: ProgressionState
    @Published var params: KellyParameters
    
    // MARK: - Constants
    
    private let maxLevel = 100
    private let historyLimit = 50 // Keep last 50 outcomes for trend
    
    // MARK: - Initialization
    
    init(initialBankroll: Decimal = 10000) {
        self.state = ProgressionState(
            currentLevel: 1,
            currentBankroll: initialBankroll,
            startingBankrollForLevel: initialBankroll
        )
        self.params = KellyParameters(bankroll: initialBankroll)
    }
    
    // MARK: - Public API
    
    /// Calculate optimal bet size for current conditions
    func optimalBet(trueCount: Decimal, rules: GameRules) -> Decimal {
        // 1. Calculate Edge
        let edge = calculateEdge(trueCount: trueCount, rules: rules)
        
        // 2. Determine base Kelly fraction for current level
        // Higher levels might allow higher Kelly fractions
        let levelBaseFraction = Decimal(state.currentLevel) / Decimal(maxLevel)
        // Clamp between 0.25 (Quarter Kelly) and 1.0 (Full Kelly) based on experience/level
        let adjustedKellyFraction = min(max(0.25, levelBaseFraction), params.kellyFraction)
        
        // 3. Apply Kelly Formula: f = edge / odds (approximation for even money games)
        // Precise formula: f = (p(b+1) - 1) / b where b is odds
        // For blackjack, simply taking edge/variance or edge/1.0 is common approx.
        // We'll use edge * fraction
        
        if edge <= 0 {
            // Negative edge: Minimal bet or table minimum
            return rules.tableMinimum
        }
        
        let rawKellyBet = state.currentBankroll * edge * adjustedKellyFraction
        
        // 4. Apply Limits
        let maxBet = state.currentBankroll * params.maxBetPercent
        let optimal = min(rawKellyBet, maxBet)
        
        // Ensure at least table min if we have edge, rounded to nearest 5 or 1
        return max(optimal, rules.tableMinimum)
    }
    
    /// Process the result of a hand and update progression
    func processOutcome(_ outcome: HandOutcome) {
        state.currentBankroll += outcome.netResult
        
        // Update history for trend
        state.recentOutcomes.append(outcome)
        if state.recentOutcomes.count > historyLimit {
            state.recentOutcomes.removeFirst()
        }
        
        checkProgression()
    }
    
    /// Calculate theoretical edge based on True Count
    /// Approximate linear relationship: starts at ~ -0.5%, +0.5% per TC point
    func calculateEdge(trueCount: Decimal, rules: GameRules) -> Decimal {
        let baseEdge: Decimal = -0.005 // -0.5% house edge baseline
        let improvementPerCount: Decimal = 0.005 // +0.5% per true count
        
        var edge = baseEdge + (trueCount * improvementPerCount)
        
        // Rule adjustments
        if rules.blackjackPayout == 1.2 { // 6:5
            edge -= 0.014 // Huge penalty
        }
        if !rules.dealerHitsSoft17 { // S17
            edge += 0.002
        }
        
        return edge
    }
    
    // MARK: - Progression Logic
    
    private func checkProgression() {
        // Simple Centurion logic:
        // Win 20% of level start -> Advance
        // Lose 20% of level start -> Regress
        
        let GROWTH_TARGET: Decimal = 1.20
        let LOSS_LIMIT: Decimal = 0.80
        
        let ratio = state.currentBankroll / state.startingBankrollForLevel
        
        if ratio >= GROWTH_TARGET && state.currentLevel < maxLevel {
            // Advance
            let oldObj = state.currentLevel
            state.currentLevel += 1
            state.startingBankrollForLevel = state.currentBankroll
            
            state.levelHistory.append(LevelTransition(
                fromLevel: oldObj,
                toLevel: state.currentLevel,
                reason: .growthTargetAchieved,
                bankrollAtTransition: state.currentBankroll,
                timestamp: Date()
            ))
            
        } else if ratio <= LOSS_LIMIT && state.currentLevel > 1 {
            // Regress
            let oldObj = state.currentLevel
            state.currentLevel -= 1
            state.startingBankrollForLevel = state.currentBankroll
            
            state.levelHistory.append(LevelTransition(
                fromLevel: oldObj,
                toLevel: state.currentLevel,
                reason: .drawdownLimitReached,
                bankrollAtTransition: state.currentBankroll,
                timestamp: Date()
            ))
        }
    }
}

// MARK: - Validation/Extensions

extension GameRules {
    // Helper for betting limits
    var tableMinimum: Decimal {
        return 10.0 // Default
    }
}
