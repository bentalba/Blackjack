//
//  RiskModels.swift
//  BlackjackEngine
//
//  Shared data structures for Risk and Betting engines
//

import Foundation

/// Defines the outcome of a single hand for betting purposes
struct HandOutcome: Codable, Equatable {
    let netResult: Decimal
    let won: Bool
    let isBlackjack: Bool
    let wasPush: Bool
}

/// Trend analysis for bankroll management
enum BankrollTrend: Codable, Equatable {
    case stable
    case winningStreak(length: Int)
    case losingStreak(length: Int)
    case volatile(variance: Decimal)
}

/// Comprehensive risk assessment metrics
struct RiskAssessment: Codable, Equatable {
    let riskOfRuin: Decimal               // Probability of losing entire bankroll
    let expectedGrowth: Decimal           // Expected bankroll growth per 100 hands
    let valueAtRisk: Decimal              // 95% VaR
    let optimalKellyFraction: Decimal     // Suggested Kelly fraction
    
    // Confidence intervals for bankroll after N hands
    let confidence95: ConfidenceInterval
    
    static let zero = RiskAssessment(
        riskOfRuin: 0,
        expectedGrowth: 0,
        valueAtRisk: 0,
        optimalKellyFraction: 0,
        confidence95: ConfidenceInterval(low: 0, high: 0)
    )
}

struct ConfidenceInterval: Codable, Equatable {
    let low: Decimal
    let high: Decimal
}

/// Represents a level transition in the Centurion system
struct LevelTransition: Codable, Identifiable {
    var id = UUID()
    let fromLevel: Int
    let toLevel: Int
    let reason: TransitionReason
    let bankrollAtTransition: Decimal
    let timestamp: Date
    
    enum TransitionReason: String, Codable {
        case growthTargetAchieved
        case drawdownLimitReached
        case manualReset
    }
}
