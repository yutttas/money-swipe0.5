//
//  SwipeView.swift
//  MoneySwipe
//
//  Modern Tinder-style swipe screen
//

import SwiftUI
import SwiftData

struct SwipeView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = SwipeViewModel()
    @FocusState private var focusedField: Field?

    enum Field {
        case title
        case amount
    }

    var body: some View {
        ZStack {
            // Background gradient
            ColorTheme.pastelGradient
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header (empty for cleaner look)
                Spacer()
                    .frame(height: 16)

                // Card area
                ZStack {
                    ModernSwipeCardView(
                        title: $viewModel.title,
                        amount: $viewModel.amount,
                        isValid: viewModel.isInputValid,
                        onSwipe: { type in
                            viewModel.saveRecord(type: type, modelContext: modelContext)
                            focusedField = nil
                        },
                        focusedField: $focusedField
                    )
                }
                .frame(maxWidth: .infinity, maxHeight: 420)
                .padding(.top, 10)

                // Input fields below card
                VStack(spacing: 16) {
                    // Title input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("何に使った？")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(ColorTheme.textSecondary)
                            .padding(.leading, 4)

                        TextField("例: コンビニでお菓子", text: $viewModel.title)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(ColorTheme.textPrimary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color.white)
                                    .shadow(color: ColorTheme.pastelPink.opacity(0.2), radius: 8, x: 0, y: 2)
                            )
                            .focused($focusedField, equals: .title)
                            .submitLabel(.next)
                            .onSubmit {
                                focusedField = .amount
                            }
                    }

                    // Amount input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("いくら使った？")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(ColorTheme.textSecondary)
                            .padding(.leading, 4)

                        HStack(spacing: 12) {
                            Text("¥")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(ColorTheme.accentPink)

                            TextField("0", text: $viewModel.amount)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(ColorTheme.accentPink)
                                .keyboardType(.numberPad)
                                .focused($focusedField, equals: .amount)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.white)
                                .shadow(color: ColorTheme.pastelPink.opacity(0.2), radius: 8, x: 0, y: 2)
                        )
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)

                // Instructions
                VStack(spacing: 8) {
                    HStack(spacing: 20) {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.left")
                                .font(.system(size: 14, weight: .semibold))
                            Text("使った")
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundColor(ColorTheme.spentRed)

                        Rectangle()
                            .fill(ColorTheme.textSecondary.opacity(0.3))
                            .frame(width: 1, height: 16)

                        HStack(spacing: 8) {
                            Text("我慢した")
                                .font(.system(size: 14, weight: .medium))
                            Image(systemName: "arrow.right")
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundColor(ColorTheme.savedGreen)
                    }

                    Text("カードをスワイプして記録")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(ColorTheme.textSecondary)
                }
                .padding(.top, 20)
                .padding(.bottom, 20)

                Spacer()
            }

            // Result overlay
            if viewModel.showResult {
                ZStack {
                    if viewModel.resultType == .saved {
                        // Success animation - bright and cheerful
                        LinearGradient(
                            colors: [ColorTheme.savedGreen.opacity(0.95), ColorTheme.savedGreenLight],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .ignoresSafeArea()

                        VStack(spacing: 28) {
                            // Animated checkmark with sparkles
                            ZStack {
                                // Sparkle effects
                                ForEach(0..<8) { index in
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 8, height: 8)
                                        .offset(
                                            x: cos(Double(index) * .pi / 4) * 80,
                                            y: sin(Double(index) * .pi / 4) * 80
                                        )
                                        .opacity(0.8)
                                }

                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 120))
                                    .foregroundColor(.white)
                                    .shadow(color: ColorTheme.savedGreen, radius: 20)
                            }

                            VStack(spacing: 12) {
                                Text("偉い！")
                                    .font(.system(size: 42, weight: .black))
                                    .foregroundColor(.white)

                                if let amount = Double(viewModel.amount) {
                                    Text("¥\(Int(amount))円貯金したよ！")
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundColor(.white)
                                }

                                Text("素晴らしい自制心です！")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.white.opacity(0.9))
                                    .padding(.top, 8)
                            }
                        }
                        .padding(50)
                    } else {
                        // Regret animation - darker and somber
                        LinearGradient(
                            colors: [ColorTheme.spentRed.opacity(0.9), ColorTheme.spentRedLight.opacity(0.95)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .ignoresSafeArea()

                        VStack(spacing: 28) {
                            // Sad face with tear drop
                            ZStack {
                                Image(systemName: "face.dashed.fill")
                                    .font(.system(size: 120))
                                    .foregroundColor(ColorTheme.spentRed)
                                    .opacity(0.8)

                                // Tear drop
                                Image(systemName: "drop.fill")
                                    .font(.system(size: 30))
                                    .foregroundColor(.blue.opacity(0.7))
                                    .offset(x: 35, y: 40)
                            }

                            VStack(spacing: 12) {
                                Text("あーあ...")
                                    .font(.system(size: 38, weight: .black))
                                    .foregroundColor(ColorTheme.spentRed)

                                if let amount = Double(viewModel.amount) {
                                    Text("¥\(Int(amount))円使っちゃった")
                                        .font(.system(size: 24, weight: .bold))
                                        .foregroundColor(ColorTheme.textPrimary)
                                }

                                Text("次は我慢できるはず...")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(ColorTheme.textSecondary)
                                    .padding(.top, 8)
                            }
                        }
                        .padding(50)
                    }
                }
                .transition(.asymmetric(
                    insertion: .scale.combined(with: .opacity),
                    removal: .opacity
                ))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.showResult)
        .onTapGesture {
            focusedField = nil
        }
    }
}

#Preview {
    SwipeView()
        .modelContainer(for: MoneyRecord.self, inMemory: true)
}
