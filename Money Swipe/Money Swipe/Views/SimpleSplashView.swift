//
//  SimpleSplashView.swift
//  MoneySwipe
//
//  Simple and reliable splash screen
//

import SwiftUI

struct SimpleSplashView: View {
    @State private var opacity: Double = 0
    @State private var scale: CGFloat = 0.8
    let onComplete: () -> Void

    var body: some View {
        ZStack {
            // Background
            Color(red: 1.0, green: 0.84, blue: 0.88)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                // Heart icon
                Image(systemName: "heart.fill")
                    .font(.system(size: 80))
                    .foregroundColor(Color(red: 1.0, green: 0.41, blue: 0.71))
                    .opacity(opacity)
                    .scaleEffect(scale)

                // App title
                Text("Money Swipe")
                    .font(.system(size: 48, weight: .black))
                    .foregroundColor(Color(red: 0.2, green: 0.2, blue: 0.25))
                    .opacity(opacity)
                    .scaleEffect(scale)

                // Subtitle
                Text("賢く節約、楽しく記録")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.55))
                    .opacity(opacity * 0.8)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                opacity = 1.0
                scale = 1.0
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                onComplete()
            }
        }
    }
}

#Preview {
    SimpleSplashView(onComplete: {})
}
