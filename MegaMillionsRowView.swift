//
//  MegaMillionsRowView.swift
//  NY Powerball
//
//  Created by Shanique Beckford on 3/23/26.
//

import SwiftUI
import UIKit

/// Displays a single Mega Millions drawing result
struct MegaMillionsRowView: View {
    let drawing: MegaMillionsDrawing
    let isLatest: Bool
    @ObservedObject var localization: LocalizationManager
    var isFeatured: Bool = false
    
    @State private var numberAnimation = false
    @State private var showShareSheet = false
    
    // Extract day of week and date components
    var dayOfWeek: String {
        guard let date = drawing.date else { return "" }
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.locale = Locale(identifier: getLocaleIdentifier())
        return formatter.string(from: date)
    }
    
    var monthDay: String {
        guard let date = drawing.date else { return "" }
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.locale = Locale(identifier: getLocaleIdentifier())
        return formatter.string(from: date)
    }
    
    private func getLocaleIdentifier() -> String {
        switch localization.currentLanguage.code {
        case "en": return "en_US"
        case "es": return "es_ES"
        case "fr": return "fr_FR"
        case "zh": return "zh_CN"
        default: return "en_US"
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Mega Millions Game Label
            HStack {
                Image(systemName: "circle.fill")
                    .font(.system(size: 8))
                    .foregroundColor(.orange)
                Text("MEGA MILLIONS")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1)
                    .foregroundColor(.orange)
                Spacer()
                if isLatest && isFeatured {
                    HStack(spacing: 6) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 12))
                        Text(localization.translate("drawings.latest"))
                            .font(.system(size: 14, weight: .bold))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color.orange, Color.orange.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
                    .foregroundColor(.white)
                    .shadow(color: Color.orange.opacity(0.3), radius: 6, x: 0, y: 3)
                }
            }
            
            // Drawing Date Section with Share Button
            HStack {
                Spacer()
                
                VStack(alignment: .center, spacing: 8) {
                    Text(dayOfWeek)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    
                    Text(monthDay)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                
                Spacer()
                
                Button {
                    showShareSheet = true
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 20))
                        .foregroundColor(.orange)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Color.orange.opacity(0.1)))
                }
            }
            .padding(.vertical, 8)
            
            // Divider
            Divider()
                .background(Color.gray.opacity(0.5))
            
            // Winning Numbers Section
            VStack(spacing: 16) {
                Text(localization.translate("mega.winningNumbers"))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.secondary)
                    .tracking(2)
                    .frame(maxWidth: .infinity)
                
                HStack(spacing: 8) {
                    Spacer(minLength: 0)
                    
                    // Main numbers
                    ForEach(drawing.mainNumbers, id: \.self) { number in
                        MegaNumberBall(number: number, isMegaBall: false)
                            .scaleEffect(numberAnimation ? 1 : 0.8)
                            .opacity(numberAnimation ? 1 : 0)
                    }
                    
                    Spacer(minLength: 0)
                }
                
                // Mega Ball Section
                VStack(spacing: 12) {
                    Divider()
                        .frame(width: 100)
                    
                    Text(localization.translate("mega.megaBall"))
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.secondary)
                        .tracking(1.5)
                    
                    if let megaBall = drawing.megaBallNumber {
                        MegaNumberBall(number: megaBall, isMegaBall: true)
                            .scaleEffect(numberAnimation ? 1 : 0.8)
                            .opacity(numberAnimation ? 1 : 0)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.vertical, 8)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 16, x: 0, y: 8)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.orange.opacity(0.3), Color.orange.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
        )
        .onAppear {
            numberAnimation = true
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [shareText()])
        }
    }
    
    private func shareText() -> String {
        let numbers = drawing.mainNumbers.map { "\($0)" }.joined(separator: ", ")
        let megaBall = drawing.megaBallNumber ?? 0
        return """
        \(localization.translate("share.megaResults"))
        \(dayOfWeek), \(monthDay)
        
        \(localization.translate("mega.winningNumbers")): \(numbers)
        \(localization.translate("mega.megaBall")): \(megaBall)
        
        \(localization.translate("share.checkWith")) NY Ball Watcher
        """
    }
}

/// Displays a single number ball for Mega Millions
struct MegaNumberBall: View {
    let number: Int
    let isMegaBall: Bool
    
    var ballColor: Color {
        return isMegaBall ? Color.orange : Color.blue
    }
    
    var body: some View {
        ZStack {
            // Outer glow
            Circle()
                .fill(ballColor.opacity(0.2))
                .frame(width: 46, height: 46)
                .blur(radius: 3)
            
            // Main ball
            Circle()
                .fill(
                    LinearGradient(
                        colors: [ballColor, ballColor.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 40, height: 40)
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 1.5)
                        .padding(1.5)
                )
                .shadow(color: ballColor.opacity(0.4), radius: 4, x: 0, y: 2)
            
            // Number
            Text(String(format: "%02d", number))
                .font(.system(size: 18, weight: .black, design: .rounded))
                .foregroundColor(.white)
        }
    }
}
