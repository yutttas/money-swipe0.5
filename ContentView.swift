//
//  ContentView.swift
//  MoneySwipe
//
//  Main app view with tab navigation
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            SwipeView()
                .tabItem {
                    Label("スワイプ", systemImage: "arrow.left.arrow.right")
                }

            DashboardView()
                .tabItem {
                    Label("ダッシュボード", systemImage: "chart.bar.fill")
                }

            HistoryView()
                .tabItem {
                    Label("履歴", systemImage: "list.bullet")
                }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: MoneyRecord.self, inMemory: true)
}
