//
//  ModernSwipeCardView.swift
//  MoneySwipe
//
//  Modern Tinder-style card with pastel pink theme
//

import SwiftUI

struct ModernSwipeCardView: View {
    @Binding var title: String
    @Binding var amount: String
    let isValid: Bool
    let onSwipe: (RecordType) -> Void
    @FocusState.Binding var focusedField: SwipeView.Field?

    @State private var offset = CGSize.zero
    @State private var rotation: Double = 0

    private var swipeProgress: CGFloat {
        let progress = abs(offset.width) / 150
        return min(progress, 1.0)
    }

    var body: some View {
        ZStack {
            // Background cards (stack effect)
            ForEach(0..<2, id: \.self) { index in
                RoundedRectangle(cornerRadius: 30)
                    .fill(ColorTheme.cardGradient)
                    .shadow(color: ColorTheme.pastelPink.opacity(0.3), radius: 20, x: 0, y: 10)
                    .frame(width: 340 - CGFloat(index * 10), height: 420 - CGFloat(index * 10))
                    .offset(y: CGFloat(index * 10))
                    .scaleEffect(1.0 - CGFloat(index) * 0.05)
                    .opacity(1.0 - Double(index) * 0.3)
            }

            // Main card - Display only (no input)
            RoundedRectangle(cornerRadius: 30)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 30)
                        .strokeBorder(
                            LinearGradient(
                                colors: [ColorTheme.pastelPink, ColorTheme.accentPink.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                )
                .shadow(color: ColorTheme.accentPink.opacity(0.2), radius: 30, x: 0, y: 15)
                .frame(width: 340, height: 420)

            // Card content - just display
            VStack(spacing: 24) {
                Spacer()

                // Title display
                if title.isEmpty {
                    Text("何に使った？")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(ColorTheme.textPrimary.opacity(0.3))
                } else {
                    Text(title)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(ColorTheme.textPrimary)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                }

                // Divider
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [
                                ColorTheme.pastelPink.opacity(0.3),
                                ColorTheme.accentPink.opacity(0.5),
                                ColorTheme.pastelPink.opacity(0.3)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 2)
                    .frame(width: 200)

                // Amount display
                HStack(spacing: 8) {
                    Text("¥")
                        .font(.system(size: 48, weight: .black))
                        .foregroundColor(ColorTheme.accentPink)

                    if amount.isEmpty {
                        Text("0")
                            .font(.system(size: 48, weight: .black))
                            .foregroundColor(ColorTheme.accentPink.opacity(0.3))
                    } else {
                        Text(amount)
                            .font(.system(size: 48, weight: .black))
                            .foregroundColor(ColorTheme.accentPink)
                    }
                }

                Spacer()
            }
            .padding(.horizontal, 30)

            // Swipe indicators with icons
            if offset.width < -30 && isValid {
                VStack(spacing: 8) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 70))
                        .foregroundColor(ColorTheme.spentRed)
                    Text("使った")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(ColorTheme.spentRed)
                }
                .opacity(swipeProgress)
                .scaleEffect(0.8 + (swipeProgress * 0.2))
                .rotationEffect(.degrees(-15))
                .offset(x: -80, y: -180)
            }

            if offset.width > 30 && isValid {
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 70))
                        .foregroundColor(ColorTheme.savedGreen)
                    Text("我慢した")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(ColorTheme.savedGreen)
                }
                .opacity(swipeProgress)
                .scaleEffect(0.8 + (swipeProgress * 0.2))
                .rotationEffect(.degrees(15))
                .offset(x: 80, y: -180)
            }

        }
        .offset(offset)
        .rotationEffect(.degrees(rotation))
        .gesture(
            DragGesture()
                .onChanged { gesture in
                    if isValid {
                        offset = gesture.translation
                        rotation = Double(gesture.translation.width / 25)
                    }
                }
                .onEnded { gesture in
                    if !isValid {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            offset = .zero
                            rotation = 0
                        }
                        return
                    }

                    if gesture.translation.width > 150 {
                        // Swiped right - saved
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            offset = CGSize(width: 500, height: 0)
                            rotation = 15
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            onSwipe(.saved)
                            resetCard()
                        }
                    } else if gesture.translation.width < -150 {
                        // Swiped left - spent
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            offset = CGSize(width: -500, height: 0)
                            rotation = -15
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            onSwipe(.spent)
                            resetCard()
                        }
                    } else {
                        // Return to center
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            offset = .zero
                            rotation = 0
                        }
                    }
                }
        )
    }

    private func resetCard() {
        offset = .zero
        rotation = 0
    }
}
