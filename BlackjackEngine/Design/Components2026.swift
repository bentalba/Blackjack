//
//  BackgroundMesh.swift
//  BlackjackEngine
//
//  Ambient animated background for the 2026 theme.
//

import SwiftUI

struct BackgroundMesh: View {
    @State private var animate = false
    
    var body: some View {
        ZStack {
            Theme2026.Colors.background.ignoresSafeArea()
            
            // Native Aurora Layer
            GeometryReader { geo in
                ZStack {
                    // Deep Plasma
                    EllipticalGradient(
                        colors: [Theme2026.Colors.electricPurple.opacity(0.4), .clear],
                        center: .topLeading,
                        startRadiusFraction: 0,
                        endRadiusFraction: 0.8
                    )
                    .offset(x: animate ? -50 : 50, y: animate ? -50 : 50)
                    .blur(radius: 60)
                    
                    // Cyber Mist
                    EllipticalGradient(
                        colors: [Theme2026.Colors.cyberBlue.opacity(0.3), .clear],
                        center: .bottomTrailing,
                        startRadiusFraction: 0,
                        endRadiusFraction: 1.0
                    )
                    .offset(x: animate ? 50 : -50, y: animate ? 50 : -50)
                    .blur(radius: 60)
                    
                    // Moving Void
                    Color.black.opacity(0.2)
                        .mask(
                            Rectangle()
                                .overlay(
                                    Circle()
                                        .frame(width: 400, height: 400)
                                        .offset(x: animate ? -200 : 200, y: animate ? -100 : 100)
                                        .blur(radius: 100)
                                )
                                .compositingGroup()
                                .luminanceToAlpha()
                        )
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
                animate.toggle()
            }
        }
    }
}

struct NeoButton: View {
    let title: String
    let icon: String?
    var color: Color = Theme2026.Colors.cyberBlue
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                if let icon = icon {
                    Image(systemName: icon)
                }
                Text(title.uppercased())
                    .fontWeight(.bold)
                    .tracking(1)
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 24)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(color.opacity(0.1))
                    
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(color.opacity(0.5), lineWidth: 1)
                }
            )
            .glow(color: color, radius: 8)
            .foregroundColor(color)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .brightness(configuration.isPressed ? 0.2 : 0)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
    }
}

#Preview {
    ZStack {
        BackgroundMesh()
        NeoButton(title: "Engage System", icon: "power", action: {})
    }
}
