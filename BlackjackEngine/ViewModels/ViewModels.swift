//
//  ViewModels.swift
//  BlackjackEngine
//
//  View models for Decision and Training
//

import Foundation
import SwiftUI

// MARK: - Decision View Model

/// View model for the main decision view
class DecisionViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var playerCards: [Card] = []
    @Published var dealerUpcard: Card?
    @Published var currentDecision: Decision?
    
    // MARK: - Dependencies
    
    private let strategyEngine: StrategyEngine
    private let countTracker: CountTracker
    
    // MARK: - Initialization
    
    init(strategyEngine: StrategyEngine, countTracker: CountTracker) {
        self.strategyEngine = strategyEngine
        self.countTracker = countTracker
    }
    
    convenience init(rules: GameRules = .default, countTracker: CountTracker) {
        self.init(
            strategyEngine: StrategyEngine(rules: rules),
            countTracker: countTracker
        )
    }
    
    // MARK: - Computed Properties
    
    var playerHand: PlayerHand? {
        guard playerCards.count >= 2 else { return nil }
        return PlayerHand(cards: playerCards)
    }
    
    var canCalculate: Bool {
        playerCards.count >= 2 && dealerUpcard != nil
    }
    
    // MARK: - Actions
    
    /// Calculate decision based on current inputs
    func calculateDecision() {
        guard let hand = playerHand,
              let dealer = dealerUpcard else {
            currentDecision = nil
            return
        }
        
        currentDecision = strategyEngine.decide(
            hand: hand,
            dealerUpcard: dealer,
            countInfo: countTracker.currentCountInfo
        )
    }
    
    /// Add a card to player hand
    func addPlayerCard(_ rank: CardRank) {
        playerCards.append(Card(rank: rank))
        calculateDecision()
    }
    
    /// Remove a card from player hand
    func removePlayerCard(_ card: Card) {
        playerCards.removeAll { $0.id == card.id }
        calculateDecision()
    }
    
    /// Set dealer upcard
    func setDealerCard(_ rank: CardRank) {
        dealerUpcard = Card(rank: rank)
        calculateDecision()
    }
    
    /// Clear all inputs
    func clearAll() {
        playerCards = []
        dealerUpcard = nil
        currentDecision = nil
    }
    
    /// Apply a preset scenario
    func applyPreset(playerRanks: [CardRank], dealerRank: CardRank) {
        playerCards = playerRanks.map { Card(rank: $0) }
        dealerUpcard = Card(rank: dealerRank)
        calculateDecision()
    }
}

// MARK: - Training View Model

/// View model for the training drill view
class TrainingViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var currentDrill: Drill?
    @Published var lastResult: DrillResult?
    @Published var showResult = false
    @Published var sessionStats = SessionStats()
    @Published var selectedFocus: FocusArea = .random
    @Published var isSessionActive = false
    
    // MARK: - Dependencies
    
    private let trainingEngine: TrainingEngine
    private let databaseManager = DatabaseManager.shared
    
    // MARK: - Session Tracking
    
    private var sessionStartTime: Date?
    
    // MARK: - Initialization
    
    init(trainingEngine: TrainingEngine = TrainingEngine()) {
        self.trainingEngine = trainingEngine
    }
    
    // MARK: - Session Management
    
    /// Start a new training session
    func startSession() {
        isSessionActive = true
        sessionStartTime = Date()
        sessionStats = SessionStats()
        generateNextDrill()
    }
    
    /// End the current session
    func endSession() {
        isSessionActive = false
        
        // Save session to database
        if let startTime = sessionStartTime, sessionStats.totalHands > 0 {
            let session = TrainingSession(
                id: UUID(),
                startedAt: startTime,
                endedAt: Date(),
                totalHands: sessionStats.totalHands,
                correctHands: sessionStats.correctHands,
                focusArea: selectedFocus.rawValue
            )
            
            do {
                try databaseManager.saveTrainingSession(session)
            } catch {
                print("Failed to save session: \(error)")
            }
        }
        
        sessionStartTime = nil
        currentDrill = nil
        lastResult = nil
        showResult = false
    }
    
    /// Reset session without saving
    func resetSession() {
        isSessionActive = false
        sessionStartTime = nil
        sessionStats = SessionStats()
        currentDrill = nil
        lastResult = nil
        showResult = false
    }
    
    // MARK: - Drill Management
    
    /// Generate the next drill
    func generateNextDrill() {
        withAnimation {
            showResult = false
            lastResult = nil
            currentDrill = trainingEngine.generateDrill(focusArea: selectedFocus)
        }
    }
    
    /// Submit an answer for the current drill
    func submitAnswer(_ action: Action) {
        let result = trainingEngine.checkAnswer(action)
        
        // Update local stats
        sessionStats.totalHands += 1
        if result.isCorrect {
            sessionStats.correctHands += 1
        }
        sessionStats.totalResponseTimeMs += Int(result.responseTime * 1000)
        
        withAnimation(.spring(response: 0.3)) {
            lastResult = result
            showResult = true
        }
    }
    
    /// Continue to the next drill after viewing result
    func continueToNext() {
        generateNextDrill()
    }
    
    // MARK: - Focus Area
    
    /// Change the focus area
    func setFocusArea(_ focus: FocusArea) {
        selectedFocus = focus
        
        // Generate new drill in the new focus area if session is active
        if isSessionActive {
            generateNextDrill()
        }
    }
}
