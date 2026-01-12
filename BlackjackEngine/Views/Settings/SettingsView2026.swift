//
//  SettingsView2026.swift
//  BlackjackEngine
//
//  "System Config" - Terminal style settings.
//  Includes all operational options for the app.
//

import SwiftUI

struct SettingsView2026: View {
    @StateObject private var settings = SettingsViewModel()
    
    var body: some View {
        ZStack {
            Theme2026.Colors.background.ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 0) {
                // Terminal Header
                HStack {
                    Text("> SYSTEM_CONFIG")
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundColor(Theme2026.Colors.cyberBlue)
                    Spacer()
                    BlinkingCursor()
                }
                .padding()
                .background(Color.black.opacity(0.5))
                
                ScrollView {
                    VStack(spacing: 32) {
                        
                        // SECTION 1: GAMEPLAY
                        ConfigSection(title: "GAME_RULES") {
                            ConfigToggle(title: "DEALER_HITS_SOFT_17", isOn: $settings.rules.dealerHitsSoft17)
                            ConfigToggle(title: "DAS_ALLOWED", isOn: $settings.rules.doubleAfterSplit)
                            ConfigToggle(title: "SURRENDER_ALLOWED", isOn: $settings.rules.surrenderAllowed)
                            
                            ConfigPicker(
                                title: "DECK_COUNT",
                                selection: $settings.rules.deckCount,
                                options: [1, 2, 6, 8]
                            )
                        }
                        
                        // SECTION 2: TRAINING
                        ConfigSection(title: "NEURAL_TRAINING") {
                            ConfigToggle(title: "HAPTIC_FEEDBACK", isOn: .constant(true)) // Placeholder binding
                            ConfigToggle(title: "HARD_MODE_ONLY", isOn: .constant(false))
                        }
                        
                        // SECTION 3: DATA
                        ConfigSection(title: "DATA_CORE") {
                            Button {
                                // Reset Action
                            } label: {
                                HStack {
                                    Text("PURGE_ALL_STATS")
                                        .font(.system(.body, design: .monospaced))
                                    Spacer()
                                    Image(systemName: "trash")
                                }
                                .foregroundColor(Theme2026.Colors.plasmaPink)
                                .padding()
                                .background(Theme2026.Colors.plasmaPink.opacity(0.1))
                                .cornerRadius(8)
                            }
                            
                            Button {
                                // Export Action
                            } label: {
                                HStack {
                                    Text("EXPORT_LOGS")
                                        .font(.system(.body, design: .monospaced))
                                    Spacer()
                                    Image(systemName: "square.and.arrow.up")
                                }
                                .foregroundColor(Theme2026.Colors.toxicGreen)
                                .padding()
                                .background(Theme2026.Colors.toxicGreen.opacity(0.1))
                                .cornerRadius(8)
                            }
                        }
                        
                        Spacer(minLength: 100)
                    }
                    .padding()
                }
            }
        }
    }
}

// MARK: - Config Components

struct ConfigSection<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("// \(title)")
                .font(.system(.subheadline, design: .monospaced))
                .foregroundColor(Theme2026.Colors.textTertiary)
            
            VStack(spacing: 12) {
                content
            }
        }
    }
}

struct ConfigToggle: View {
    let title: String
    @Binding var isOn: Bool
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(.body, design: .monospaced))
                .foregroundColor(.white)
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(Theme2026.Colors.cyberBlue)
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isOn ? Theme2026.Colors.cyberBlue.opacity(0.5) : Color.clear, lineWidth: 1)
        )
    }
}

struct ConfigPicker<T: Hashable & CustomStringConvertible>: View {
    let title: String
    @Binding var selection: T
    let options: [T]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(.body, design: .monospaced))
                .foregroundColor(.white)
            
            HStack(spacing: 8) {
                ForEach(options, id: \.self) { option in
                    Button {
                        selection = option
                    } label: {
                        Text("\(option.description)")
                            .font(.system(.caption, design: .monospaced))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(selection == option ? Theme2026.Colors.cyberBlue : Color.white.opacity(0.05))
                            .foregroundColor(selection == option ? .black : .white)
                            .cornerRadius(4)
                    }
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(8)
    }
}

struct BlinkingCursor: View {
    @State private var visible = true
    var body: some View {
        Rectangle()
            .fill(Theme2026.Colors.cyberBlue)
            .frame(width: 10, height: 24)
            .opacity(visible ? 1 : 0)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.5).repeatForever()) {
                    visible.toggle()
                }
            }
    }
}

#Preview {
    SettingsView2026()
}
