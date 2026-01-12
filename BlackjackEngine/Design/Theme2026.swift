//
//  Theme2026.swift
//  BlackjackEngine
//
//  The "Spatial Deep-Lux" Design System
//  Defines the core visual language of the 2026 overhaul.
//

import SwiftUI

struct Theme2026 {
    
    // MARK: - Colors
    
    struct Colors {
        static let background = Color(hex: "050510") // Deep Void
        static let surface = Color(hex: "121225")    // Dark Graphite
        
        // Neon Accents
        static let cyberBlue = Color(hex: "00F0FF")
        static let plasmaPink = Color(hex: "FF0055")
        static let toxicGreen = Color(hex: "39FF14")
        static let electricPurple = Color(hex: "BC13FE")
        static let warningOrange = Color(hex: "FF5E00")
        
        static let textPrimary = Color.white.opacity(0.95)
        static let textSecondary = Color.white.opacity(0.6)
        static let textTertiary = Color.white.opacity(0.3)
    }
    
    // MARK: - Gradients
    
    struct Gradients {
        static let mainBackground = LinearGradient(
            colors: [Colors.background, Color(hex: "0A0A1F")],
            startPoint: .top,
            endPoint: .bottom
        )
        
        static let cyberBlue = LinearGradient(
            colors: [Colors.cyberBlue, Colors.electricPurple],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        static let fire = LinearGradient(
            colors: [Colors.warningOrange, Colors.plasmaPink],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Modifiers

struct GlassModifier: ViewModifier {
    var cornerRadius: CGFloat
    
    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial)
            .background(Color.white.opacity(0.05)) // Frost
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(.white.opacity(0.15), lineWidth: 0.5)
            )
            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
    }
}

struct GlowModifier: ViewModifier {
    var color: Color
    var radius: CGFloat
    
    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(0.6), radius: radius, x: 0, y: 0)
            .shadow(color: color.opacity(0.3), radius: radius * 2, x: 0, y: 0)
    }
}

// MARK: - Extensions

extension View {
    func glass(cornerRadius: CGFloat = 20) -> some View {
        modifier(GlassModifier(cornerRadius: cornerRadius))
    }
    
    func glow(color: Color, radius: CGFloat = 10) -> some View {
        modifier(GlowModifier(color: color, radius: radius))
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
