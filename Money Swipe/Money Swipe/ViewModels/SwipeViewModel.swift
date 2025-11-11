//
//  SwipeViewModel.swift
//  MoneySwipe
//
//  ViewModel for swipe screen
//

import Foundation
import SwiftData

@Observable
class SwipeViewModel {
    var title: String = ""
    var amount: String = ""
    var showResult: Bool = false
    var resultMessage: String = ""
    var resultType: RecordType?

    var isInputValid: Bool {
        !title.isEmpty && !amount.isEmpty && (Double(amount) ?? 0) > 0
    }

    func saveRecord(type: RecordType, modelContext: ModelContext) {
        guard let amountValue = Double(amount), amountValue > 0 else { return }

        let record = MoneyRecord(
            title: title,
            amount: amountValue,
            type: type
        )

        modelContext.insert(record)

        do {
            try modelContext.save()
        } catch {
            print("Failed to save record: \(error)")
        }

        // Show result animation
        resultType = type
        resultMessage = type == .saved ? "よく我慢したね！" : "使っちゃったね！"
        showResult = true

        // Reset form after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.resetForm()
        }
    }

    func resetForm() {
        title = ""
        amount = ""
        showResult = false
        resultMessage = ""
        resultType = nil
    }
}
