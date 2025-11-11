//
//  ModernHistoryView.swift
//  MoneySwipe
//
//  Modern history view with pastel pink theme
//

import SwiftUI
import SwiftData

struct ModernHistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MoneyRecord.date, order: .reverse) private var records: [MoneyRecord]
    @State private var recordToEdit: MoneyRecord?
    @State private var showEditSheet = false
    @State private var isEditMode = false

    var body: some View {
        ZStack {
            ColorTheme.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("履歴")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(ColorTheme.textPrimary)

                        Text("\(records.count)件の記録")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(ColorTheme.textSecondary)
                    }

                    Spacer()

                    // Edit button
                    if !records.isEmpty {
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                isEditMode.toggle()
                            }
                        } label: {
                            Text(isEditMode ? "完了" : "編集")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(ColorTheme.accentPink)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(isEditMode ? ColorTheme.accentPink.opacity(0.15) : Color.clear)
                                )
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 16)

                if records.isEmpty {
                    // Empty state
                    Spacer()

                    VStack(spacing: 20) {
                        Image(systemName: "list.bullet.clipboard.fill")
                            .font(.system(size: 70))
                            .foregroundColor(ColorTheme.pastelPink)

                        Text("まだ履歴がありません")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(ColorTheme.textPrimary)

                        Text("スワイプ画面で記録を追加しましょう")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(ColorTheme.textSecondary)
                    }

                    Spacer()
                } else {
                    // List of records
                    List {
                        ForEach(records) { record in
                            ModernHistoryRowView(
                                record: record,
                                isEditMode: isEditMode,
                                onDelete: {
                                    withAnimation {
                                        deleteRecord(record)
                                    }
                                }
                            )
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 6, leading: 24, bottom: 6, trailing: 24))
                            .listRowSeparator(.hidden)
                            .onTapGesture {
                                if isEditMode {
                                    recordToEdit = record
                                    showEditSheet = true
                                }
                            }
                            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    withAnimation {
                                        deleteRecord(record)
                                    }
                                } label: {
                                    Label("削除", systemImage: "trash")
                                }
                            }
                            .contextMenu {
                                Button {
                                    recordToEdit = record
                                    showEditSheet = true
                                } label: {
                                    Label("編集", systemImage: "pencil")
                                }

                                Button(role: .destructive) {
                                    deleteRecord(record)
                                } label: {
                                    Label("削除", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .padding(.top, 8)
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            if let record = recordToEdit {
                EditRecordSheet(record: record, modelContext: modelContext, isPresented: $showEditSheet)
            }
        }
    }

    private func deleteRecord(_ record: MoneyRecord) {
        withAnimation {
            modelContext.delete(record)

            do {
                try modelContext.save()
            } catch {
                print("Failed to delete record: \(error)")
            }
        }
    }
}

struct ModernHistoryRowView: View {
    let record: MoneyRecord
    let isEditMode: Bool
    var onDelete: (() -> Void)?

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日 HH:mm"
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter
    }

    var body: some View {
        HStack(spacing: 16) {
            // Edit mode indicator
            if isEditMode {
                Image(systemName: "pencil.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(ColorTheme.accentPink)
                    .transition(.scale.combined(with: .opacity))
            }

            // Icon
            ZStack {
                Circle()
                    .fill(
                        record.type == .saved
                            ? ColorTheme.savedGreen.opacity(0.15)
                            : ColorTheme.spentRed.opacity(0.15)
                    )
                    .frame(width: 56, height: 56)

                Image(systemName: record.type == .saved ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 26))
                    .foregroundColor(record.type == .saved ? ColorTheme.savedGreen : ColorTheme.spentRed)
            }

            // Content
            VStack(alignment: .leading, spacing: 6) {
                Text(record.title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(ColorTheme.textPrimary)
                    .lineLimit(1)

                HStack(spacing: 8) {
                    Text(dateFormatter.string(from: record.date))
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(ColorTheme.textSecondary)

                    Circle()
                        .fill(ColorTheme.textSecondary.opacity(0.3))
                        .frame(width: 3, height: 3)

                    Text(record.type == .saved ? "我慢した" : "使った")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(record.type == .saved ? ColorTheme.savedGreen : ColorTheme.spentRed)
                }
            }

            Spacer()

            // Amount
            VStack(alignment: .trailing, spacing: 4) {
                Text("¥\(Int(record.amount))")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(record.type == .saved ? ColorTheme.savedGreen : ColorTheme.spentRed)
            }

            // Delete button
            Button {
                onDelete?()
            } label: {
                Image(systemName: "trash.fill")
                    .font(.system(size: 18))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(
                        Circle()
                            .fill(ColorTheme.spentRed)
                    )
                    .shadow(color: ColorTheme.spentRed.opacity(0.3), radius: 4, x: 0, y: 2)
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .shadow(color: ColorTheme.pastelPink.opacity(0.15), radius: 10, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(ColorTheme.accentPink, lineWidth: isEditMode ? 2 : 0)
        )
    }
}

#Preview {
    ModernHistoryView()
        .modelContainer(for: MoneyRecord.self, inMemory: true)
}
