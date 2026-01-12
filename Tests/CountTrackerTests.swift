//
//  CountTrackerTests.swift
//  BlackjackEngineTests
//
//  Unit tests for count tracking logic
//

import XCTest
@testable import BlackjackEngine

class CountTrackerTests: XCTestCase {
    
    var tracker: CountTracker!
    
    override func setUp() {
        super.setUp()
        tracker = CountTracker(totalDecks: 6)
    }
    
    func testRunningCount() {
        // 2, 3, 4, 5, 6 -> +1 each
        // 7, 8, 9 -> 0
        // 10, J, Q, K, A -> -1 each
        
        tracker.processCard(Card(.two))
        XCTAssertEqual(tracker.runningCount, 1)
        
        tracker.processCard(Card(.ten))
        XCTAssertEqual(tracker.runningCount, 0)
        
        tracker.processCard(Card(.ace))
        XCTAssertEqual(tracker.runningCount, -1)
        
        tracker.processCard(Card(.five))
        XCTAssertEqual(tracker.runningCount, 0)
    }
    
    func testTrueCountCalculation() {
        // Deal 1 deck (52 cards), RC = +10
        tracker.setCardsSeen(52)
        tracker.setRunningCount(10)
        
        // Remaining = 5 decks
        // TC = 10 / 5 = 2.0
        XCTAssertEqual(tracker.trueCountDouble, 2.0, accuracy: 0.01)
    }
    
    func testTrueCountDeepPenetration() {
        // Deal 5.5 decks (286 cards), RC = +4
        tracker.setCardsSeen(286)
        tracker.setRunningCount(4)
        
        // Remaining = 0.5 decks
        // TC = 4 / 0.5 = 8.0
        XCTAssertEqual(tracker.trueCountDouble, 8.0, accuracy: 0.01)
    }
    
    func testConfidence() {
        // Start: Low confidence
        XCTAssertLessThan(Double(truncating: tracker.confidence as NSNumber), 0.5)
        
        // Half shoe: Moderate
        tracker.setCardsSeen(3 * 52)
        let confHalf = Double(truncating: tracker.confidence as NSNumber)
        XCTAssertGreaterThan(confHalf, 0.5)
        XCTAssertLessThan(confHalf, 0.9)
        
        // Deep shoe: High
        tracker.setCardsSeen(5 * 52)
        XCTAssertGreaterThan(Double(truncating: tracker.confidence as NSNumber), 0.9)
    }
}
