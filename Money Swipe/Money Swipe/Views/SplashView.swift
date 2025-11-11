//
//  SplashView.swift
//  MoneySwipe
//
//  Splash screen with fade-in animation
//

import SwiftUI

struct SplashView: View {
    @State private var opacity: Double = 0
    @State private var scale: CGFloat = 0.8
    @Binding var isActive: Bool

    private let pastelPinkLight = Color(red: 1.0, green: 0.93, blue: 0.95)
    private let pastelPink = Color(red: 1.0, green: 0.84, blue: 0.88)
    private let accentPink = Color(red: 1.0, green: 0.41, blue: 0.71)
    private let accentPinkDark = Color(red: 0.91, green: 0.33, blue: 0.65)
    private let textPrimary = Color(red: 0.2, green: 0.2, blue: 0.25)
    private let textSecondary = Color(red: 0.5, green: 0.5, blue: 0.55)

    var body: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                colors: [
                    pastelPinkLight,
                    pastelPink,
                    accentPink.opacity(0.3)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                // Heart icon
                Image(systemName: "heart.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [accentPink, accentPinkDark],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .opacity(opacity)
                    .scaleEffect(scale)

                // App title
                Text("Money Swipe")
                    .font(.system(size: 48, weight: .black))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [textPrimary, accentPink],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .opacity(opacity)
                    .scaleEffect(scale)

                // Subtitle
                Text("賢く節約、楽しく記録")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(textSecondary)
                    .opacity(opacity * 0.8)
            }
        }
        .task {
            // Fade-in animation
            withAnimation(.easeOut(duration: 1.0)) {
                opacity = 1.0
                scale = 1.0
            }

            // Transition to main app
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            await MainActor.run {
                withAnimation(.easeOut(duration: 0.5)) {
                    isActive = true
                }
            }
        }
    }
}

#Preview {
    SplashView(isActive: .constant(false))
}
