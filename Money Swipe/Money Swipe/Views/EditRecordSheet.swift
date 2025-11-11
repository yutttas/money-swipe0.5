//
//  EditRecordSheet.swift
//  MoneySwipe
//
//  Edit sheet for modifying records
//

import SwiftUI
import SwiftData

struct EditRecordSheet: View {
    let record: MoneyRecord
    let modelContext: ModelContext
    @Binding var isPresented: Bool

    @State private var editedTitle: String = ""
    @State private var editedAmount: String = ""
    @State private var editedType: RecordType = .saved

    var body: some View {
        NavigationStack {
            ZStack {
                ColorTheme.pastelGradient
                    .ignoresSafeArea()

                VStack(spacing: 24) {
                    // Header icon
                    Image(systemName: "pencil.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(ColorTheme.accentPink)
                        .padding(.top, 20)

                    // Title field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("項目名")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(ColorTheme.textSecondary)

                        TextField("", text: $editedTitle)
                            .font(.system(size: 17, weight: .medium))
                            .foregroundColor(ColorTheme.textPrimary)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white)
                                    .shadow(color: ColorTheme.pastelPink.opacity(0.3), radius: 8, x: 0, y: 4)
                            )
                    }
                    .padding(.horizontal, 24)

                    // Amount field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("金額")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(ColorTheme.textSecondary)

                        TextField("", text: $editedAmount)
                            .font(.system(size: 17, weight: .medium))
                            .foregroundColor(ColorTheme.textPrimary)
                            .keyboardType(.numberPad)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white)
                                    .shadow(color: ColorTheme.pastelPink.opacity(0.3), radius: 8, x: 0, y: 4)
                            )
                    }
                    .padding(.horizontal, 24)

                    // Type selector
                    VStack(alignment: .leading, spacing: 8) {
                        Text("種類")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(ColorTheme.textSecondary)

                        HStack(spacing: 12) {
                            // Saved button
                            Button {
                                withAnimation {
                                    editedType = .saved
                                }
                            } label: {
                                HStack {
                                    Image(systemName: editedType == .saved ? "checkmark.circle.fill" : "checkmark.circle")
                                        .font(.system(size: 20))
                                    Text("我慢した")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                                .foregroundColor(editedType == .saved ? .white : ColorTheme.savedGreen)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(editedType == .saved ? ColorTheme.savedGreen : Color.white)
                                        .shadow(color: ColorTheme.savedGreen.opacity(0.3), radius: 8, x: 0, y: 4)
                                )
                            }

                            // Spent button
                            Button {
                                withAnimation {
                                    editedType = .spent
                                }
                            } label: {
                                HStack {
                                    Image(systemName: editedType == .spent ? "xmark.circle.fill" : "xmark.circle")
                                        .font(.system(size: 20))
                                    Text("使った")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                                .foregroundColor(editedType == .spent ? .white : ColorTheme.spentRed)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(editedType == .spent ? ColorTheme.spentRed : Color.white)
                                        .shadow(color: ColorTheme.spentRed.opacity(0.3), radius: 8, x: 0, y: 4)
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 24)

                    Spacer()

                    // Save button
                    Button {
                        saveChanges()
                    } label: {
                        Text("保存")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(ColorTheme.primaryGradient)
                                    .shadow(color: ColorTheme.accentPink.opacity(0.4), radius: 12, x: 0, y: 6)
                            )
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)
                    .disabled(editedTitle.isEmpty || editedAmount.isEmpty)
                    .opacity(editedTitle.isEmpty || editedAmount.isEmpty ? 0.5 : 1.0)
                }
            }
            .navigationTitle("記録を編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        isPresented = false
                    }
                    .foregroundColor(ColorTheme.accentPink)
                }
            }
        }
        .onAppear {
            editedTitle = record.title
            editedAmount = String(Int(record.amount))
            editedType = record.type
        }
    }

    private func saveChanges() {
        guard let amount = Double(editedAmount) else { return }

        record.title = editedTitle
        record.amount = amount
        record.type = editedType

        do {
            try modelContext.save()
            isPresented = false
        } catch {
            print("Failed to save changes: \(error)")
        }
    }
}
