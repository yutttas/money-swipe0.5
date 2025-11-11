//
//  ContentView.swift
//  MoneySwipe
//
//  Main app view with splash screen and tab navigation
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var showingSplash = true

    var body: some View {
        if showingSplash {
            SimpleSplashView {
                showingSplash = false
            }
        } else {
            TabView {
                SwipeView()
                    .tabItem {
                        Label("スワイプ", systemImage: "heart.fill")
                    }

                ModernDashboardView()
                    .tabItem {
                        Label("統計", systemImage: "chart.bar.fill")
                    }

                ModernHistoryView()
                    .tabItem {
                        Label("履歴", systemImage: "list.bullet")
                    }
            }
            .tint(ColorTheme.accentPink)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: MoneyRecord.self, inMemory: true)
}
