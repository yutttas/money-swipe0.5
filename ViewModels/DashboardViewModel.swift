//
//  DashboardViewModel.swift
//  MoneySwipe
//
//  ViewModel for dashboard screen
//

import Foundation
import SwiftData

@Observable
class DashboardViewModel {
    var totalSaved: Double = 0
    var totalSpent: Double = 0
    var savingsRate: Double = 0

    func calculateStats(records: [MoneyRecord]) {
        let calendar = Calendar.current
        let now = Date()

        // Filter records for current month
        let monthRecords = records.filter { record in
            calendar.isDate(record.date, equalTo: now, toGranularity: .month)
        }

        totalSaved = monthRecords
            .filter { $0.type == .saved }
            .reduce(0) { $0 + $1.amount }

        totalSpent = monthRecords
            .filter { $0.type == .spent }
            .reduce(0) { $0 + $1.amount }

        let total = totalSaved + totalSpent
        savingsRate = total > 0 ? (totalSaved / total) * 100 : 0
    }
}
