//
//  HistoryView.swift
//  MoneySwipe
//
//  History screen showing all records
//

import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MoneyRecord.date, order: .reverse) private var records: [MoneyRecord]

    var body: some View {
        NavigationStack {
            Group {
                if records.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "list.bullet.clipboard")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.5))

                        Text("履歴がありません")
                            .font(.headline)
                            .foregroundColor(.secondary)

                        Text("スワイプ画面で記録を追加しましょう")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(records) { record in
                            HistoryRowView(record: record)
                        }
                        .onDelete(perform: deleteRecords)
                    }
                }
            }
            .navigationTitle("履歴")
            .toolbar {
                if !records.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        EditButton()
                    }
                }
            }
        }
    }

    private func deleteRecords(at offsets: IndexSet) {
        for index in offsets {
            let record = records[index]
            modelContext.delete(record)
        }

        do {
            try modelContext.save()
        } catch {
            print("Failed to delete record: \(error)")
        }
    }
}

struct HistoryRowView: View {
    let record: MoneyRecord

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter
    }

    var body: some View {
        HStack(spacing: 15) {
            // Icon
            ZStack {
                Circle()
                    .fill(record.type == .saved ? Color.green.opacity(0.2) : Color.red.opacity(0.2))
                    .frame(width: 50, height: 50)

                Image(systemName: record.type == .saved ? "checkmark.circle.fill" : "creditcard.fill")
                    .font(.title3)
                    .foregroundColor(record.type == .saved ? .green : .red)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(record.title)
                    .font(.headline)

                Text(dateFormatter.string(from: record.date))
                    .font(.caption)
                    .foregroundColor(.secondary)

                Text(record.type == .saved ? "我慢した" : "使った")
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(record.type == .saved ? Color.green.opacity(0.2) : Color.red.opacity(0.2))
                    )
                    .foregroundColor(record.type == .saved ? .green : .red)
            }

            Spacer()

            Text("¥\(Int(record.amount))")
                .font(.headline)
                .foregroundColor(record.type == .saved ? .green : .red)
        }
        .padding(.vertical, 5)
    }
}

#Preview {
    HistoryView()
        .modelContainer(for: MoneyRecord.self, inMemory: true)
}
