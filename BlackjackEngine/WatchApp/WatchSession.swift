//
//  WatchSession.swift
//  BlackjackEngine Watch App
//
//  Watch connectivity and session state
//

import Foundation
import WatchConnectivity
import Combine

class WatchSession: NSObject, ObservableObject, WCSessionDelegate {
    
    // MARK: - Published Properties
    
    @Published var runningCount: Int = 0
    @Published var cardsSeen: Int = 0
    @Published var totalDecks: Int = 6
    
    // MARK: - Internal State
    
    private let session: WCSession
    
    // MARK: - Initialization
    
    override init() {
        self.session = WCSession.default
        super.init()
        
        if WCSession.isSupported() {
            session.delegate = self
            session.activate()
        }
    }
    
    // MARK: - Count Calculations
    
    var trueCount: Double {
        let totalCards = Double(totalDecks * 52)
        // Floor decks remaining at 0.25 to prevent division by zero/extreme values
        let remainingDecks = max((totalCards - Double(cardsSeen)) / 52.0, 0.25)
        return Double(runningCount) / remainingDecks
    }
    
    // MARK: - Actions
    
    func reset() {
        runningCount = 0
        cardsSeen = 0
        sendUpdateToPhone()
    }
    
    func adjustCount(by delta: Int) {
        runningCount += delta
        // Assume 1 card seen per adjustment if not synced (rough approximation for standalone use)
        // In real usage, phone sync provides accurate cards seen
        cardsSeen += 1 
        sendUpdateToPhone()
    }
    
    func updateFromCrown(_ value: Double) {
        runningCount = Int(value)
        sendUpdateToPhone()
    }
    
    // MARK: - WCSessionDelegate
    
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let error = error {
            print("WCSession activation failed: \(error.localizedDescription)")
        }
    }
    
    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String : Any]) {
        DispatchQueue.main.async { [weak self] in
            if let rc = applicationContext["runningCount"] as? Int {
                self?.runningCount = rc
            }
            if let cs = applicationContext["cardsSeen"] as? Int {
                self?.cardsSeen = cs
            }
            if let decks = applicationContext["totalDecks"] as? Int {
                self?.totalDecks = decks
            }
        }
    }
    
    // MARK: - Private
    
    private func sendUpdateToPhone() {
        guard session.isReachable else { return }
        
        let context: [String: Any] = [
            "runningCount": runningCount,
            "cardsSeen": cardsSeen
        ]
        
        do {
            try session.updateApplicationContext(context)
        } catch {
            print("Failed to update application context: \(error)")
        }
    }
}
