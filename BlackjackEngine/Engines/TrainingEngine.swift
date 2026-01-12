//
//  TrainingEngine.swift
//  BlackjackEngine
//
//  Adaptive training drill system
//

import Foundation

/// Difficulty level for drills
enum DrillDifficulty: String, Codable, CaseIterable {
    case basic          // No count, basic strategy only
    case intermediate   // Count-dependent, common scenarios
    case advanced       // Edge cases, composition-dependent
    
    var displayName: String { rawValue.capitalized }
}

/// Focus area for targeted practice
enum FocusArea: String, Codable, CaseIterable {
    case hardHands = "Hard Hands"
    case softHands = "Soft Hands"
    case pairs = "Pairs"
    case surrender = "Surrender"
    case indexPlays = "Index Plays"
    case extremeCounts = "Extreme Counts"
    case random = "Random"
    
    var displayName: String { rawValue }
}

/// A single training drill
struct Drill: Identifiable {
    let id = UUID()
    let hand: PlayerHand
    let dealerUpcard: Card
    let correctAction: Action
    let countInfo: CountInfo
    let difficulty: DrillDifficulty
    let focusArea: FocusArea
    let startTime: Date
    
    init(
        hand: PlayerHand,
        dealerUpcard: Card,
        correctAction: Action,
        countInfo: CountInfo,
        difficulty: DrillDifficulty,
        focusArea: FocusArea
    ) {
        self.hand = hand
        self.dealerUpcard = dealerUpcard
        self.correctAction = correctAction
        self.countInfo = countInfo
        self.difficulty = difficulty
        self.focusArea = focusArea
        self.startTime = Date()
    }
}

/// Result of answering a drill
struct DrillResult {
    let isCorrect: Bool
    let correctAction: Action
    let userAction: Action
    let explanation: String
    let responseTime: TimeInterval
}

/// Statistics for a training session
struct SessionStats: Codable {
    var totalHands: Int = 0
    var correctHands: Int = 0
    var totalResponseTimeMs: Int = 0
    
    var accuracy: Double {
        guard totalHands > 0 else { return 0 }
        return Double(correctHands) / Double(totalHands)
    }
    
    var accuracyPercentage: Int {
        Int(accuracy * 100)
    }
    
    var averageResponseTimeMs: Int {
        guard totalHands > 0 else { return 0 }
        return totalResponseTimeMs / totalHands
    }
}

/// Performance tracking for a specific scenario
struct ScenarioPerformance: Codable, Identifiable {
    let id: String  // Hash of scenario
    var errorCount: Int
    var practiceCount: Int
    var lastPracticed: Date
    
    var errorRate: Double {
        guard practiceCount > 0 else { return 0 }
        return Double(errorCount) / Double(practiceCount)
    }
}

/// A hand scenario for tracking weak spots
struct HandScenario: Hashable, Codable {
    let handDescription: String  // e.g., "Hard 16", "Soft 18", "Pair 8s"
    let dealerUpcard: CardRank
    let countRange: CountRange
    
    enum CountRange: String, Codable {
        case negative = "TC < 0"
        case neutral = "TC 0"
        case positive = "TC > 0"
        case high = "TC >= 3"
    }
    
    var id: String {
        "\(handDescription)_vs_\(dealerUpcard.displayName)_\(countRange.rawValue)"
    }
}

/// Training engine managing drills and progress
class TrainingEngine: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var currentDrill: Drill?
    @Published var sessionStats = SessionStats()
    @Published var weakSpots: [String: ScenarioPerformance] = [:]
    
    // MARK: - Dependencies
    
    private let strategyEngine: StrategyEngine
    private let countTracker: CountTracker
    
    // MARK: - Initialization
    
    init(strategyEngine: StrategyEngine, countTracker: CountTracker) {
        self.strategyEngine = strategyEngine
        self.countTracker = countTracker
    }
    
    convenience init() {
        self.init(
            strategyEngine: StrategyEngine(),
            countTracker: CountTracker()
        )
    }
    
    // MARK: - Drill Generation
    
    /// Generate a new drill
    func generateDrill(focusArea: FocusArea = .random) -> Drill {
        let difficulty = selectDifficulty()
        
        // Generate hand based on focus area
        let (hand, dealer) = generateScenario(focusArea: focusArea, difficulty: difficulty)
        
        // Generate count info based on difficulty
        let countInfo = generateCountInfo(difficulty: difficulty)
        
        // Get correct answer
        let decision = strategyEngine.decide(
            hand: hand,
            dealerUpcard: dealer,
            countInfo: countInfo
        )
        
        let drill = Drill(
            hand: hand,
            dealerUpcard: dealer,
            correctAction: decision.action,
            countInfo: countInfo,
            difficulty: difficulty,
            focusArea: focusArea
        )
        
        currentDrill = drill
        return drill
    }
    
    /// Check the user's answer
    func checkAnswer(_ userAction: Action) -> DrillResult {
        guard let drill = currentDrill else {
            fatalError("No active drill")
        }
        
        let isCorrect = userAction == drill.correctAction
        let responseTime = Date().timeIntervalSince(drill.startTime)
        
        // Update session stats
        sessionStats.totalHands += 1
        sessionStats.totalResponseTimeMs += Int(responseTime * 1000)
        
        if isCorrect {
            sessionStats.correctHands += 1
        } else {
            // Record mistake for weak spot tracking
            recordMistake(drill: drill)
        }
        
        // Generate explanation
        let explanation = generateExplanation(drill: drill, userAction: userAction)
        
        return DrillResult(
            isCorrect: isCorrect,
            correctAction: drill.correctAction,
            userAction: userAction,
            explanation: explanation,
            responseTime: responseTime
        )
    }
    
    // MARK: - Session Management
    
    /// Reset session statistics
    func resetSession() {
        sessionStats = SessionStats()
        currentDrill = nil
    }
    
    // MARK: - Private Helpers
    
    private func selectDifficulty() -> DrillDifficulty {
        // Weight based on session progress
        let accuracy = sessionStats.accuracy
        
        if sessionStats.totalHands < 10 {
            return .basic
        } else if accuracy > 0.9 {
            return .advanced
        } else if accuracy > 0.7 {
            return .intermediate
        } else {
            return .basic
        }
    }
    
    private func generateScenario(
        focusArea: FocusArea,
        difficulty: DrillDifficulty
    ) -> (PlayerHand, Card) {
        
        switch focusArea {
        case .hardHands:
            return generateHardHandScenario()
        case .softHands:
            return generateSoftHandScenario()
        case .pairs:
            return generatePairScenario()
        case .surrender:
            return generateSurrenderScenario()
        case .indexPlays:
            return generateIndexPlayScenario()
        case .extremeCounts:
            return generateExtremeCountScenario()
        case .random:
            return generateRandomScenario()
        }
    }
    
    private func generateHardHandScenario() -> (PlayerHand, Card) {
        // Common hard total situations
        let scenarios: [(PlayerHand, CardRank)] = [
            (PlayerHand(.ten, .six), .ten),     // 16 vs 10
            (PlayerHand(.ten, .two), .four),    // 12 vs 4
            (PlayerHand(.ten, .three), .two),   // 13 vs 2
            (PlayerHand(.nine, .two), .three),  // 11 vs 3
            (PlayerHand(.seven, .five), .six),  // 12 vs 6
            (PlayerHand(.eight, .seven), .ten), // 15 vs 10
            (PlayerHand(.six, .three), .five),  // 9 vs 5
        ]
        
        let scenario = scenarios.randomElement()!
        return (scenario.0, Card(rank: scenario.1))
    }
    
    private func generateSoftHandScenario() -> (PlayerHand, Card) {
        let scenarios: [(PlayerHand, CardRank)] = [
            (PlayerHand(.ace, .seven), .nine),  // Soft 18 vs 9
            (PlayerHand(.ace, .six), .four),    // Soft 17 vs 4
            (PlayerHand(.ace, .five), .five),   // Soft 16 vs 5
            (PlayerHand(.ace, .four), .six),    // Soft 15 vs 6
            (PlayerHand(.ace, .three), .five),  // Soft 14 vs 5
            (PlayerHand(.ace, .two), .six),     // Soft 13 vs 6
        ]
        
        let scenario = scenarios.randomElement()!
        return (scenario.0, Card(rank: scenario.1))
    }
    
    private func generatePairScenario() -> (PlayerHand, Card) {
        let scenarios: [(PlayerHand, CardRank)] = [
            (PlayerHand(.eight, .eight), .ten),   // 8s vs 10
            (PlayerHand(.nine, .nine), .seven),   // 9s vs 7
            (PlayerHand(.six, .six), .seven),     // 6s vs 7
            (PlayerHand(.four, .four), .five),    // 4s vs 5
            (PlayerHand(.two, .two), .seven),     // 2s vs 7
            (PlayerHand(.ace, .ace), .ace),       // As vs A
        ]
        
        let scenario = scenarios.randomElement()!
        return (scenario.0, Card(rank: scenario.1))
    }
    
    private func generateSurrenderScenario() -> (PlayerHand, Card) {
        // Fab 4 and related surrender situations
        let scenarios: [(PlayerHand, CardRank)] = [
            (PlayerHand(.ten, .six), .ten),       // 16 vs 10
            (PlayerHand(.ten, .five), .ten),      // 15 vs 10
            (PlayerHand(.nine, .six), .nine),     // 15 vs 9
            (PlayerHand(.ten, .four), .ten),      // 14 vs 10
        ]
        
        let scenario = scenarios.randomElement()!
        return (scenario.0, Card(rank: scenario.1))
    }
    
    private func generateIndexPlayScenario() -> (PlayerHand, Card) {
        // Illustrious 18 scenarios
        let scenarios: [(PlayerHand, CardRank)] = [
            (PlayerHand(.ten, .six), .ten),       // 16 vs 10 (I18 #2)
            (PlayerHand(.ten, .two), .three),     // 12 vs 3 (I18 #5)
            (PlayerHand(.ten, .two), .two),       // 12 vs 2 (I18 #6)
            (PlayerHand(.six, .five), .ace),      // 11 vs A (I18 #7)
        ]
        
        let scenario = scenarios.randomElement()!
        return (scenario.0, Card(rank: scenario.1))
    }
    
    private func generateExtremeCountScenario() -> (PlayerHand, Card) {
        // Any scenario, but with extreme counts
        return generateRandomScenario()
    }
    
    private func generateRandomScenario() -> (PlayerHand, Card) {
        let allRanks = CardRank.allCases
        
        // Generate player hand (2 cards)
        let card1 = Card(rank: allRanks.randomElement()!)
        let card2 = Card(rank: allRanks.randomElement()!)
        let hand = PlayerHand(cards: [card1, card2])
        
        // Generate dealer upcard
        let dealerCard = Card(rank: allRanks.randomElement()!)
        
        return (hand, dealerCard)
    }
    
    private func generateCountInfo(difficulty: DrillDifficulty) -> CountInfo {
        let totalDecks = strategyEngine.rules.deckCount
        
        switch difficulty {
        case .basic:
            // Zero count
            return CountInfo(runningCount: 0, cardsSeen: 52, totalDecks: totalDecks)
            
        case .intermediate:
            // Moderate counts (-3 to +3)
            let rc = Int.random(in: -15...15)
            let cardsSeen = Int.random(in: 52...156)  // 1-3 decks
            return CountInfo(runningCount: rc, cardsSeen: cardsSeen, totalDecks: totalDecks)
            
        case .advanced:
            // Extreme counts or deep penetration
            let rc = Int.random(in: -25...25)
            let cardsSeen = Int.random(in: 156...260)  // 3-5 decks
            return CountInfo(runningCount: rc, cardsSeen: cardsSeen, totalDecks: totalDecks)
        }
    }
    
    private func recordMistake(drill: Drill) {
        let scenario = HandScenario(
            handDescription: drill.hand.description,
            dealerUpcard: drill.dealerUpcard.rank,
            countRange: categorizeCount(drill.countInfo.trueCount)
        )
        
        if var performance = weakSpots[scenario.id] {
            performance.errorCount += 1
            performance.practiceCount += 1
            performance.lastPracticed = Date()
            weakSpots[scenario.id] = performance
        } else {
            weakSpots[scenario.id] = ScenarioPerformance(
                id: scenario.id,
                errorCount: 1,
                practiceCount: 1,
                lastPracticed: Date()
            )
        }
    }
    
    private func categorizeCount(_ trueCount: Decimal) -> HandScenario.CountRange {
        let tc = NSDecimalNumber(decimal: trueCount).doubleValue
        if tc >= 3 { return .high }
        if tc > 0 { return .positive }
        if tc < 0 { return .negative }
        return .neutral
    }
    
    private func generateExplanation(drill: Drill, userAction: Action) -> String {
        let correct = drill.correctAction
        
        if userAction == correct {
            return "Correct! \(correct.displayName) is the optimal play."
        }
        
        var explanation = "\(correct.displayName) is correct, not \(userAction.displayName). "
        
        // Add context based on hand type
        if drill.hand.isSoft {
            explanation += "With a soft hand, you have more flexibility. "
        } else if drill.hand.isPair {
            explanation += "Pair decisions can be tricky. "
        }
        
        // Add count context if relevant
        let tc = drill.countInfo.trueCountDouble
        if abs(tc) >= 2 {
            explanation += String(format: "At TC %+.1f, index plays may apply.", tc)
        }
        
        return explanation
    }
}
