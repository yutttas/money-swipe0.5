//
//  SwipeView.swift
//  MoneySwipe
//
//  Main swipe screen
//

import SwiftUI
import SwiftData

struct SwipeView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = SwipeViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                VStack(spacing: 30) {
                    // Input form
                    VStack(spacing: 20) {
                        TextField("項目名（例: コーヒー）", text: $viewModel.title)
                            .textFieldStyle(.roundedBorder)
                            .padding(.horizontal)

                        TextField("金額", text: $viewModel.amount)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.numberPad)
                            .padding(.horizontal)

                        Button(action: {
                            viewModel.createCard()
                        }) {
                            Text("カードを生成")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .cornerRadius(10)
                        }
                        .padding(.horizontal)
                        .disabled(viewModel.title.isEmpty || viewModel.amount.isEmpty)
                    }
                    .padding(.top, 40)

                    Spacer()

                    // Card view
                    if viewModel.showCard && !viewModel.showResult {
                        SwipeCardView(
                            title: viewModel.title,
                            amount: viewModel.amount
                        ) { type in
                            viewModel.saveRecord(type: type, modelContext: modelContext)
                        }
                        .transition(.scale.combined(with: .opacity))
                    }

                    Spacer()

                    // Instructions
                    if viewModel.showCard && !viewModel.showResult {
                        VStack(spacing: 10) {
                            Text("👈 左スワイプで「使った」")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("👉 右スワイプで「我慢した」")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.bottom, 20)
                    }
                }

                // Result overlay
                if viewModel.showResult {
                    ZStack {
                        Color.black.opacity(0.3)
                            .ignoresSafeArea()

                        VStack(spacing: 20) {
                            Text(viewModel.resultMessage)
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .padding()

                            if viewModel.resultType == .saved {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 80))
                                    .foregroundColor(.green)
                            } else {
                                Image(systemName: "creditcard.fill")
                                    .font(.system(size: 80))
                                    .foregroundColor(.orange)
                            }
                        }
                        .padding(40)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white.opacity(0.9))
                        )
                        .padding(.horizontal, 40)
                    }
                    .transition(.opacity)
                }
            }
            .navigationTitle("MoneySwipe")
            .animation(.spring(), value: viewModel.showCard)
            .animation(.easeInOut, value: viewModel.showResult)
        }
    }
}

#Preview {
    SwipeView()
        .modelContainer(for: MoneyRecord.self, inMemory: true)
}
