//
//  SwipeCardView.swift
//  MoneySwipe
//
//  Tinder-style swipe card UI
//

import SwiftUI

struct SwipeCardView: View {
    let title: String
    let amount: String
    let onSwipe: (RecordType) -> Void

    @State private var offset = CGSize.zero
    @State private var rotation: Double = 0

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [Color.blue.opacity(0.6), Color.purple.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(radius: 10)

            VStack(spacing: 20) {
                Text(title)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Text("¥\(amount)")
                    .font(.system(size: 48, weight: .heavy))
                    .foregroundColor(.white)

                HStack(spacing: 40) {
                    VStack {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 30))
                        Text("使った")
                            .font(.caption)
                    }
                    .foregroundColor(.white.opacity(0.7))

                    VStack {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 30))
                        Text("我慢した")
                            .font(.caption)
                    }
                    .foregroundColor(.white.opacity(0.7))
                }
                .padding(.top, 20)
            }
            .padding(40)

            // Swipe indicators
            if offset.width < -50 {
                Text("使った")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.red)
                    .opacity(Double(-offset.width) / 100)
                    .offset(x: -100, y: -150)
            }

            if offset.width > 50 {
                Text("我慢した")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
                    .opacity(Double(offset.width) / 100)
                    .offset(x: 100, y: -150)
            }
        }
        .frame(width: 300, height: 400)
        .offset(offset)
        .rotationEffect(.degrees(rotation))
        .gesture(
            DragGesture()
                .onChanged { gesture in
                    offset = gesture.translation
                    rotation = Double(gesture.translation.width / 20)
                }
                .onEnded { gesture in
                    if gesture.translation.width > 150 {
                        // Swiped right - saved
                        withAnimation(.spring()) {
                            offset = CGSize(width: 500, height: 0)
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            onSwipe(.saved)
                        }
                    } else if gesture.translation.width < -150 {
                        // Swiped left - spent
                        withAnimation(.spring()) {
                            offset = CGSize(width: -500, height: 0)
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            onSwipe(.spent)
                        }
                    } else {
                        // Return to center
                        withAnimation(.spring()) {
                            offset = .zero
                            rotation = 0
                        }
                    }
                }
        )
    }
}
