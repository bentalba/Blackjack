//
//  HapticsManager.swift
//  BlackjackEngine
//
//  Advanced CoreHaptics engine for cinematic tactile feedback.
//

import CoreHaptics
import UIKit

class HapticsManager: ObservableObject {
    static let shared = HapticsManager()
    private var engine: CHHapticEngine?
    
    private init() {
        prepareHaptics()
    }
    
    /// Prepare the haptic engine
    func prepareHaptics() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        
        do {
            engine = try CHHapticEngine()
            try engine?.start()
            
            // Restart engine if stopped (e.g. backgrounding)
            engine?.resetHandler = { [weak self] in
                try? self?.engine?.start()
            }
        } catch {
            print("Haptics Error: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Haptic Patterns
    
    /// A sharp, crisp click for UI buttons
    func playClick() {
        playSimpleEvent(type: .hapticTransient, intensity: 0.5, sharpness: 1.0)
    }
    
    /// A heavy thud for card landing
    func playCardLand() {
        playSimpleEvent(type: .hapticTransient, intensity: 0.8, sharpness: 0.2)
    }
    
    /// A rapid vibration for shuffling/dealing
    func playDealLoop() {
        // Pseudo loop using transient events for simplicity
        Task {
            for _ in 0..<3 {
                playSimpleEvent(type: .hapticTransient, intensity: 0.4, sharpness: 0.6)
                try? await Task.sleep(nanoseconds: 50_000_000) // 50ms
            }
        }
    }
    
    /// Success pattern (Ascending crisp taps)
    func playSuccess() {
        guard let engine = engine else { return }
        
        let events = [
            CHHapticEvent(eventType: .hapticTransient, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.4),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5)
            ], relativeTime: 0),
            CHHapticEvent(eventType: .hapticTransient, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.8),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.8)
            ], relativeTime: 0.1)
        ]
        
        do {
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            print("Flow Error: \(error)")
        }
    }
    
    /// Failure pattern (Descending heavy thuds)
    func playError() {
        guard let engine = engine else { return }
        
        let events = [
            CHHapticEvent(eventType: .hapticTransient, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.1)
            ], relativeTime: 0),
            CHHapticEvent(eventType: .hapticContinuous, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.5),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.1)
            ], relativeTime: 0.1, duration: 0.2)
        ]
        
        do {
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            print("Flow Error: \(error)")
        }
    }
    
    // MARK: - Private Helper
    
    private func playSimpleEvent(type: CHHapticEvent.EventType, intensity: Float, sharpness: Float) {
        guard let engine = engine else { return }
        
        let intensityParam = CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity)
        let sharpnessParam = CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
        let event = CHHapticEvent(eventType: type, parameters: [intensityParam, sharpnessParam], relativeTime: 0)
        
        do {
            let pattern = try CHHapticPattern(events: [event], parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            // print("Failed to play haptic: \(error)") 
            // Silently fail if engine busy
        }
    }
}
