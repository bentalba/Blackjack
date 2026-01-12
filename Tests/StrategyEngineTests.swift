//
//  StrategyEngineTests.swift
//  BlackjackEngineTests
//
//  Unit tests for decision logic
//

import XCTest
@testable import BlackjackEngine

class StrategyEngineTests: XCTestCase {
    
    var engine: StrategyEngine!
    
    override func setUp() {
        super.setUp()
        // Use standard rules for testing (6D, S17, DAS, LS)
        engine = StrategyEngine(
            rules: .vegasStripStandard,
            deviations: Deviation.standardDeviations
        )
    }
    
    // MARK: - Basic Strategy Tests (Hard Hands)
    
    func testHard16vs10() {
        // Basic strategy: Hit 16 vs 10
        let decision = engine.decide(
            hand: PlayerHand(.ten, .six),
            dealerUpcard: Card(.ten),
            countInfo: zeroCount
        )
        XCTAssertEqual(decision.action, .hit)
        XCTAssertEqual(decision.rationale, .basicStrategy)
    }
    
    func testHard17vs10() {
        // Basic strategy: Stand 17 vs 10
        let decision = engine.decide(
            hand: PlayerHand(.ten, .seven),
            dealerUpcard: Card(.ten),
            countInfo: zeroCount
        )
        XCTAssertEqual(decision.action, .stand)
    }
    
    func testHard11vsAlpha() {
        // Basic strategy: Double 11 vs Any
        let decision = engine.decide(
            hand: PlayerHand(.six, .five),
            dealerUpcard: Card(.ace),
            countInfo: zeroCount
        )
        XCTAssertEqual(decision.action, .double)
    }
    
    // MARK: - Soft Hands
    
    func testSoft18vs9() {
        // Basic strategy: Hit Soft 18 vs 9
        let decision = engine.decide(
            hand: PlayerHand(.ace, .seven),
            dealerUpcard: Card(.nine),
            countInfo: zeroCount
        )
        XCTAssertEqual(decision.action, .hit)
    }
    
    func testSoft13vs5() {
        // Basic strategy: Double Soft 13 vs 5
        let decision = engine.decide(
            hand: PlayerHand(.ace, .two),
            dealerUpcard: Card(.five),
            countInfo: zeroCount
        )
        XCTAssertEqual(decision.action, .double)
    }
    
    // MARK: - Pairs
    
    func test8sVs10() {
        // Basic strategy: Split 8s vs 10
        let decision = engine.decide(
            hand: PlayerHand(.eight, .eight),
            dealerUpcard: Card(.ten),
            countInfo: zeroCount
        )
        XCTAssertEqual(decision.action, .split)
    }
    
    func test10sVs6() {
        // Basic strategy: Stand 10s vs 6
        let decision = engine.decide(
            hand: PlayerHand(.ten, .ten),
            dealerUpcard: Card(.six),
            countInfo: zeroCount
        )
        XCTAssertEqual(decision.action, .stand) // Never split 10s in basic strategy
    }
    
    // MARK: - Deviations (Illustrious 18)
    
    func test16vs10IndexPlay() {
        // Deviation: Stand 16 vs 10 at TC >= 0
        let countInfo = CountInfo(runningCount: 0, cardsSeen: 52, totalDecks: 6) // TC = 0
        
        let decision = engine.decide(
            hand: PlayerHand(.ten, .six),
            dealerUpcard: Card(.ten),
            countInfo: countInfo
        )
        
        XCTAssertEqual(decision.action, .stand) // Deviation triggered
        if case .indexPlay(let dev) = decision.rationale {
            XCTAssertEqual(dev.name, "16 vs 10: Stand")
        } else {
            XCTFail("Should be index play")
        }
    }
    
    func testInsuranceIndexPlay() {
        // Deviation: Insurance at TC >= +3
        let countInfo = CountInfo(runningCount: 15, cardsSeen: 52, totalDecks: 6) // TC = +3
        
        // Insurance is checked separately in a real game flow, but here modeled as action on any hand vs Ace
        // Note: The engine logic needs to specifically handle insurance if we treat it as an action
        // For this test, we verify the deviation is found
        let dev = engine.deviations.first { $0.name == "Insurance" }!
        XCTAssertTrue(dev.applies(trueCount: countInfo.trueCount))
    }
    
    func testFab4Surrender() {
        // Deviation: Surrender 15 vs 10 at TC >= 0
        let countInfo = CountInfo(runningCount: 0, cardsSeen: 52, totalDecks: 6) // TC = 0
        
        // Need to ensure rules allow surrender (S17 default does)
        let decision = engine.decide(
            hand: PlayerHand(.ten, .five),
            dealerUpcard: Card(.ten),
            countInfo: countInfo
        )
        
        XCTAssertEqual(decision.action, .surrender)
    }
    
    // MARK: - Helpers
    
    var zeroCount: CountInfo {
        CountInfo(runningCount: 0, cardsSeen: 0, totalDecks: 6)
    }
}
