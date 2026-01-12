//
//  MonteCarloRiskEngine.swift
//  BlackjackEngine
//
//  Real-time risk assessment using concurrent Monte Carlo simulations.
//

import Foundation

/// Engine for simulating future game outcomes to assess risk
actor MonteCarloRiskEngine {
    
    // MARK: - Types
    
    struct SimulationParameters {
        let bankroll: Decimal
        let bettingStrategy: KellyCenturionEngine
        let gameRules: GameRules
        let handsToSimulate: Int
    }
    
    struct SimulationResult {
        let finalBankroll: Decimal
        let ruined: Bool
        let peakBankroll: Decimal
        let troughBankroll: Decimal
    }
    
    // MARK: - Public API
    
    /// Quick risk assessment using approximations (Closed-form)
    /// Returns instant feedback without running full simulations
    nonisolated func quickRiskAssessment(
        bankroll: Decimal,
        winRate: Decimal = 0.47, // Typical blackjack win rate excluding ties
        payoff: Decimal = 1.0,
        betSize: Decimal
    ) -> RiskAssessment {
        
        guard betSize > 0, bankroll > 0 else { return .zero }
        
        // Approximate Risk of Ruin using simplified formula:
        // RoR = ((1 - (W/L)) / (1 + (W/L))) ^ (Bankroll / Bet)
        // Where W = win prob, L = loss prob (simplified)
        
        let lossRate = 1.0 - winRate
        // Basic check to avoid math errors if edge is highly negative
        guard winRate < lossRate else {
            // If we have positive edge, RoR is technically < 1.0, but formula differs.
            // Using a standard approximation for edge > 0:
            // RoR = exp(-2 * edge * bankroll / variance)
            // Assuming variance ≈ 1.33 for BJ
            
            let edge: Decimal = 0.005 // Assume slight positive edge for calculation context
            let variance: Decimal = 1.33
            let ror = exp((-2.0 * Double(truncating: edge as NSNumber) * Double(truncating: bankroll as NSNumber)) / Double(truncating: variance as NSNumber))
            
            return RiskAssessment(
                riskOfRuin: Decimal(ror),
                expectedGrowth: betSize * edge * 100, // per 100 hands
                valueAtRisk: betSize * 20, // Rough 20 unit swing
                optimalKellyFraction: 0.75, // Conservative estimate
                confidence95: ConfidenceInterval(low: bankroll * 0.9, high: bankroll * 1.5)
            )
        }
        
        // Negative edge context (User asked for quick assessment)
        // RoR is effectively 100% over infinite time
        return RiskAssessment(
            riskOfRuin: 1.0,
            expectedGrowth: -0.005 * betSize * 100,
            valueAtRisk: betSize * 30,
            optimalKellyFraction: 0,
            confidence95: ConfidenceInterval(low: 0, high: bankroll)
        )
    }
    
    /// Run deep Monte Carlo simulation
    func simulateSession(
        startBankroll: Decimal,
        hands: Int,
        simulations: Int = 1000
    ) async -> RiskAssessment {
        
        var results: [SimulationResult] = []
        results.reserveCapacity(simulations)
        
        // Simple parallel loop
        // In a real optimized engine, we'd chunk this better or use Metal
        await withTaskGroup(of: SimulationResult.self) { group in
            for _ in 0..<simulations {
                group.addTask {
                    return self.runSingleTrace(bankroll: startBankroll, hands: hands)
                }
            }
            
            for await result in group {
                results.append(result)
            }
        }
        
        return analyzeResults(results, startBankroll: startBankroll)
    }
    
    // MARK: - Private Simulation Logic
    
    nonisolated private func runSingleTrace(bankroll: Decimal, hands: Int) -> SimulationResult {
        var current = bankroll
        var peak = bankroll
        var trough = bankroll
        var isRuined = false
        
        // Simplified trace: Assume random walk with slight variance
        // In full implementation, this uses the Deck/Shoe logic
        let winProb = 0.43
        let pushProb = 0.09
        let blackjackProb = 0.048
        
        // Assume fixed bet for simulation trace simplicity (or call betting strategy)
        let betUnit = max(10, current * 0.01) // 1% bets
        
        for _ in 0..<hands {
            if current <= 0 {
                isRuined = true
                break
            }
            
            let roll = Double.random(in: 0...1)
            
            if roll < blackjackProb {
                current += betUnit * 1.5
            } else if roll < (blackjackProb + winProb) {
                current += betUnit
            } else if roll < (blackjackProb + winProb + pushProb) {
                // Push
            } else {
                current -= betUnit
            }
            
            peak = max(peak, current)
            trough = min(trough, current)
        }
        
        return SimulationResult(
            finalBankroll: current,
            ruined: isRuined,
            peakBankroll: peak,
            troughBankroll: trough
        )
    }
    
    private func analyzeResults(_ results: [SimulationResult], startBankroll: Decimal) -> RiskAssessment {
        let ruinedCount = results.filter { $0.ruined }.count
        let ror = Decimal(ruinedCount) / Decimal(results.count)
        
        // Sort finals for VaR
        let finals = results.map { $0.finalBankroll }.sorted()
        let p5Index = Int(Double(results.count) * 0.05)
        let p95Index = Int(Double(results.count) * 0.95)
        
        let var95 = startBankroll - finals[p5Index]
        let growth = (finals.reduce(0, +) / Decimal(results.count)) - startBankroll
        
        return RiskAssessment(
            riskOfRuin: ror,
            expectedGrowth: growth,
            valueAtRisk: max(0, var95),
            optimalKellyFraction: 0.5, // Placeholder derived from variance analysis
            confidence95: ConfidenceInterval(low: finals[p5Index], high: finals[p95Index])
        )
    }
}
