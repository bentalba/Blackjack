//
//  WatchConnectivityManager.swift
//  BlackjackEngine
//
//  Handles optional communication with Apple Watch.
//  Safely degrades if no Watch is paired or supported.
//

import Foundation
import WatchConnectivity
import Combine

class WatchConnectivityManager: NSObject, WCSessionDelegate, ObservableObject {
    
    // MARK: - Dependencies
    
    private weak var countTracker: CountTracker?
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    init(countTracker: CountTracker) {
        self.countTracker = countTracker
        super.init()
        
        // Only activate if supported (iPhone always supports it, but good practice)
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
            
            // Observe count tracker changes to send to watch
            setupObservations()
        }
    }
    
    private func setupObservations() {
        guard let tracker = countTracker else { return }
        
        // When running count changes, send update
        tracker.$runningCount
            .sink { [weak self] _ in self?.sendUpdate() }
            .store(in: &cancellables)
            
        // When cards seen changes, send update
        tracker.$cardsSeen
            .sink { [weak self] _ in self?.sendUpdate() }
            .store(in: &cancellables)
    }
    
    // MARK: - Sending Updates
    
    private func sendUpdate() {
        guard let tracker = countTracker,
              WCSession.default.activationState == .activated,
              WCSession.default.isWatchAppInstalled else { return }
        
        let context: [String: Any] = [
            "runningCount": tracker.runningCount,
            "cardsSeen": tracker.cardsSeen,
            "totalDecks": tracker.totalDecks
        ]
        
        do {
            try WCSession.default.updateApplicationContext(context)
        } catch {
            print("Connectivity Error: \(error.localizedDescription)")
        }
    }
    
    // MARK: - WCSessionDelegate
    
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let error = error {
            print("WCSession activation failed on iOS: \(error.localizedDescription)")
        } else {
            // Initial sync on activation
            sendUpdate()
        }
    }
    
    func sessionDidBecomeInactive(_ session: WCSession) {}
    
    func sessionDidDeactivate(_ session: WCSession) {
        // Re-activate for multi-watch support
        WCSession.default.activate()
    }
    
    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String : Any]) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self, let tracker = self.countTracker else { return }
            
            // Only update if values changed to avoid loops
            var changed = false
            
            if let rc = applicationContext["runningCount"] as? Int, rc != tracker.runningCount {
                tracker.setRunningCount(rc)
                changed = true
            }
            
            if let cs = applicationContext["cardsSeen"] as? Int, cs != tracker.cardsSeen {
                tracker.setCardsSeen(cs)
                changed = true
            }
            
            // Note: We don't reflect updates back to Watch here to avoid infinite loops,
            // relying on the fact that if Watch sent it, it already knows it.
        }
    }
}
