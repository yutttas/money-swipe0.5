//
//  Money_SwipeApp.swift
//  Money Swipe
//
//  Version 2.0.0
//

import SwiftUI
import SwiftData

@main
struct Money_SwipeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: MoneyRecord.self)
    }
}
