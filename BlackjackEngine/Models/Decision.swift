//
//  Decision.swift
//  BlackjackEngine
//
//  Strategy decisions and actions
//

import Foundation

/// Possible player actions in blackjack
enum Action: String, Codable, CaseIterable, Hashable {
    case stand = "Stand"
    case hit = "Hit"
    case double = "Double"
    case split = "Split"
    case surrender = "Surrender"
    
    /// Single-letter symbol for compact display
    var symbol: String {
        switch self {
        case .stand: return "S"
        case .hit: return "H"
        case .double: return "D"
        case .split: return "P"      // Pair split
        case .surrender: return "R"  // suRrender
        }
    }
    
    /// Full action name for accessibility
    var displayName: String { rawValue }
    
    /// Color-coded action for display
    var colorName: String {
        switch self {
        case .stand: return "blue"
        case .hit: return "green"
        case .double: return "orange"
        case .split: return "purple"
        case .surrender: return "red"
        }
    }
}

/// Reason behind a decision
enum Rationale: Equatable {
    /// Standard basic strategy lookup
    case basicStrategy
    
    /// Index play deviation based on count
    case indexPlay(deviation: Deviation)
    
    /// Composition-dependent play (specific cards matter)
    case compositionDependent
    
    /// Rule override (action not available per rules)
    case ruleOverride(reason: String)
    
    /// Description for display
    var description: String {
        switch self {
        case .basicStrategy:
            return "Basic Strategy"
        case .indexPlay(let deviation):
            return "Index Play: \(deviation.name)"
        case .compositionDependent:
            return "Composition Dependent"
        case .ruleOverride(let reason):
            return reason
        }
    }
}

/// Alternative action with expected value delta
struct Alternative: Identifiable {
    let id = UUID()
    let action: Action
    let evDelta: Decimal  // EV difference from optimal (negative)
    
    /// Formatted EV delta for display
    var evDeltaString: String {
        let value = NSDecimalNumber(decimal: evDelta).doubleValue
        return String(format: "%+.3f", value)
    }
}

/// Complete decision output from the strategy engine
struct Decision: Identifiable {
    let id = UUID()
    
    /// Recommended optimal action
    let action: Action
    
    /// Reason for this decision
    let rationale: Rationale
    
    /// Alternative actions sorted by EV (best to worst)
    let alternatives: [Alternative]
    
    /// Confidence level (0.0-1.0) based on count reliability
    let confidence: Decimal
    
    /// Display-friendly confidence percentage
    var confidencePercentage: Int {
        Int(truncating: (confidence * 100) as NSDecimalNumber)
    }
    
    /// Whether this is a close decision (small EV difference to next best)
    var isClose: Bool {
        guard let first = alternatives.first else { return false }
        let delta = NSDecimalNumber(decimal: first.evDelta).doubleValue
        return abs(delta) < 0.02  // Within 2% EV
    }
}

// MARK: - Codable Support

extension Rationale: Codable {
    enum CodingKeys: String, CodingKey {
        case type, deviation, reason
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(String.self, forKey: .type)
        
        switch type {
        case "basicStrategy":
            self = .basicStrategy
        case "indexPlay":
            let deviation = try container.decode(Deviation.self, forKey: .deviation)
            self = .indexPlay(deviation: deviation)
        case "compositionDependent":
            self = .compositionDependent
        case "ruleOverride":
            let reason = try container.decode(String.self, forKey: .reason)
            self = .ruleOverride(reason: reason)
        default:
            self = .basicStrategy
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        switch self {
        case .basicStrategy:
            try container.encode("basicStrategy", forKey: .type)
        case .indexPlay(let deviation):
            try container.encode("indexPlay", forKey: .type)
            try container.encode(deviation, forKey: .deviation)
        case .compositionDependent:
            try container.encode("compositionDependent", forKey: .type)
        case .ruleOverride(let reason):
            try container.encode("ruleOverride", forKey: .type)
            try container.encode(reason, forKey: .reason)
        }
    }
}
