//
//  IntegrationTests.swift
//  BlackjackEngineTests
//
//  End-to-end integration tests
//

import XCTest
@testable import BlackjackEngine

class IntegrationTests: XCTestCase {
    
    func testFullSessionWorkflow() {
        // 1. Setup
        let rules = GameRules.vegasStripStandard
        let engine = StrategyEngine(rules: rules)
        let tracker = CountTracker(totalDecks: 6)
        
        // 2. Simulate Shoe
        // Deal 10 hands
        for _ in 0..<10 {
            // Deal random cards
            let p1 = Card(rank: .ten)
            let p2 = Card(rank: .six)
            let d1 = Card(rank: .ten)
            
            // Update count
            tracker.processCard(p1)
            tracker.processCard(p2)
            tracker.processCard(d1)
            
            // Get decision
            let decision = engine.decide(
                hand: PlayerHand(cards: [p1, p2]),
                dealerUpcard: d1,
                countInfo: tracker.currentCountInfo
            )
            
            // Should be 16 vs 10
            // If early in shoe (low count), Hit. If count matches deviation, Stand.
            XCTAssertNotNil(decision.action)
        }
        
        // 3. Verify state
        XCTAssertEqual(tracker.cardsSeen, 30)
    }
    
    func testDatabasePersistence() throws {
        let db = DatabaseManager.shared
        // Clean up before test
        db.clearAllData()
        
        // 1. Save custom rule
        let customRule = GameRules(name: "Test Rules", deckCount: 4)
        try db.saveGameRules(customRule)
        
        // 2. Load and verify
        let loadedRules = try db.loadAllGameRules()
        XCTAssertTrue(loadedRules.contains { $0.id == customRule.id })
        XCTAssertEqual(loadedRules.first { $0.id == customRule.id }?.deckCount, 4)
        
        // 3. Save stats
        var stats = OverallStats()
        stats.totalHands = 100
        stats.totalCorrect = 95
        try db.saveOverallStats(stats)
        
        let loadedStats = try db.loadOverallStats()
        XCTAssertEqual(loadedStats.totalHands, 100)
    }
}
