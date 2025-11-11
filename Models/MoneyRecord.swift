//
//  MoneyRecord.swift
//  MoneySwipe
//
//  Data model for money records
//

import Foundation
import SwiftData

@Model
final class MoneyRecord {
    var id: UUID
    var title: String
    var amount: Double
    var date: Date
    var type: RecordType

    init(id: UUID = UUID(), title: String, amount: Double, date: Date = Date(), type: RecordType) {
        self.id = id
        self.title = title
        self.amount = amount
        self.date = date
        self.type = type
    }
}

enum RecordType: String, Codable {
    case saved
    case spent
}
