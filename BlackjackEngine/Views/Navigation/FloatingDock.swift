//
//  FloatingDock.swift
//  BlackjackEngine
//
//  Floating gesture-based navigation dock.
//

import SwiftUI

struct FloatingDock: View {
    @Binding var selectedTab: AppState.AppTab
    
    // Smooth namespace for sliding selection
    @Namespace private var dockNamespace
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppState.AppTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 22, weight: selectedTab == tab ? .bold : .regular))
                            .symbolEffect(.bounce, value: selectedTab == tab) // iOS 17 bounce
                        
                        if selectedTab == tab {
                            Circle()
                                .fill(Theme2026.Colors.cyberBlue)
                                .frame(width: 4, height: 4)
                                .matchedGeometryEffect(id: "dot", in: dockNamespace)
                        } else {
                            Circle().fill(.clear).frame(width: 4, height: 4)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 60)
                    .foregroundColor(selectedTab == tab ? .white : .white.opacity(0.4))
                    .contentShape(Rectangle())
                }
            }
        }
        .padding(.horizontal, 16)
        .background(.ultraThinMaterial)
        .background(Color.black.opacity(0.4))
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(
                    LinearGradient(
                        colors: [.white.opacity(0.2), .clear, .white.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: .black.opacity(0.3), radius: 15, x: 0, y: 10)
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
    }
}

#Preview {
    ZStack {
        BackgroundMesh()
        VStack {
            Spacer()
            FloatingDock(selectedTab: .constant(.decision))
        }
    }
}
