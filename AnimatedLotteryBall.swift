//
//  AnimatedLotteryBall.swift
//  NY Powerball
//
//  Created by Shanique Beckford on 3/10/26.
//

import SwiftUI

/// A subtle animated lottery ball that floats gently
struct AnimatedLotteryBall: View {
    @State private var isAnimating = false
    @State private var rotation = 0.0
    
    var body: some View {
        ZStack {
            // Outer glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.blue.opacity(0.3), Color.clear],
                        center: .center,
                        startRadius: 20,
                        endRadius: 50
                    )
                )
                .frame(width: 100, height: 100)
                .blur(radius: 10)
                .scaleEffect(isAnimating ? 1.1 : 0.9)
            
            // Main ball
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.blue.opacity(0.7), Color.blue.opacity(0.4)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 60, height: 60)
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.4), lineWidth: 3)
                        .padding(4)
                )
                .shadow(color: Color.blue.opacity(0.3), radius: 15, x: 0, y: 8)
                .offset(y: isAnimating ? -10 : 10)
            
            // Star sparkle
            Image(systemName: "sparkles")
                .font(.system(size: 20))
                .foregroundColor(.white.opacity(0.8))
                .rotationEffect(.degrees(rotation))
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                isAnimating = true
            }
            
            withAnimation(.linear(duration: 4.0).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
    }
}

/// Small floating lottery balls for background decoration
struct FloatingBallsBackground: View {
    @State private var animate1 = false
    @State private var animate2 = false
    @State private var animate3 = false
    
    var body: some View {
        ZStack {
            // Ball 1
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.red.opacity(0.15), Color.red.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 40, height: 40)
                .offset(x: -120, y: animate1 ? -50 : -30)
                .blur(radius: 2)
            
            // Ball 2
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.blue.opacity(0.15), Color.blue.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 35, height: 35)
                .offset(x: 130, y: animate2 ? 40 : 60)
                .blur(radius: 2)
            
            // Ball 3
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.green.opacity(0.12), Color.green.opacity(0.04)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 30, height: 30)
                .offset(x: 100, y: animate3 ? -80 : -60)
                .blur(radius: 2)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
                animate1 = true
            }
            withAnimation(.easeInOut(duration: 4.0).repeatForever(autoreverses: true).delay(0.5)) {
                animate2 = true
            }
            withAnimation(.easeInOut(duration: 3.5).repeatForever(autoreverses: true).delay(1.0)) {
                animate3 = true
            }
        }
    }
}
