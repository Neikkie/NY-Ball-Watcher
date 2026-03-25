//
//  DrawingRowView.swift
//  NY Powerball
//
//  Created by Shanique Beckford on 3/7/26.
//

import SwiftUI
import UIKit

/// Displays a single Powerball drawing result
struct DrawingRowView: View {
    let drawing: PowerballDrawing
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
            // Powerball Game Label
            HStack {
                Image(systemName: "circle.fill")
                    .font(.system(size: 8))
                    .foregroundColor(.red)
                Text("POWERBALL")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1)
                    .foregroundColor(.red)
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
                                    colors: [Color.blue, Color.blue.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
                    .foregroundColor(.white)
                    .shadow(color: Color.blue.opacity(0.3), radius: 6, x: 0, y: 3)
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
                        .foregroundColor(.blue)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Color.blue.opacity(0.1)))
                }
            }
            .padding(.vertical, 8)
            
            // Divider
            Divider()
                .background(Color.gray.opacity(0.5))
            
            // Winning Numbers Section
            VStack(spacing: 16) {
                Text(localization.translate("drawings.winningNumbers"))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.secondary)
                    .tracking(2)
                    .frame(maxWidth: .infinity)
                
                HStack(spacing: 8) {
                    Spacer(minLength: 0)
                    // Main numbers
                    ForEach(Array(drawing.mainNumbers.enumerated()), id: \.element) { index, number in
                        NumberBall(number: number, isPowerball: false)
                            .scaleEffect(numberAnimation ? 1 : 0.5)
                            .opacity(numberAnimation ? 1 : 0)
                            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(Double(index) * 0.05), value: numberAnimation)
                    }
                    
                    // Separator
                    Rectangle()
                        .fill(Color.gray.opacity(0.4))
                        .frame(width: 2, height: 40)
                        .padding(.horizontal, 6)
                    
                    // Powerball number
                    if let powerball = drawing.powerballNumber {
                        NumberBall(number: powerball, isPowerball: true)
                            .scaleEffect(numberAnimation ? 1 : 0.5)
                            .opacity(numberAnimation ? 1 : 0)
                            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3), value: numberAnimation)
                    }
                    Spacer(minLength: 0)
                }
            }
            
            // Multiplier
            HStack {
                Spacer()
                HStack(spacing: 8) {
                    Image(systemName: "multiply.circle.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.orange)
                    Text(localization.translate("drawings.powerPlay"))
                        .font(.system(size: 16, weight: .semibold))
                    Text("\(drawing.multiplier)×")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.orange)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(Color.orange.opacity(0.15))
                )
                Spacer()
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.blue.opacity(0.3), Color.blue.opacity(0.1)],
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
        let powerball = drawing.powerballNumber ?? 0
        return """
        \(localization.translate("share.drawingResults"))
        \(dayOfWeek), \(monthDay)
        
        \(localization.translate("drawings.winningNumbers")): \(numbers)
        \(localization.translate("drawings.powerPlay")): \(powerball)
        
        \(localization.translate("share.checkWith")) NY Ball Watcher
        """
    }
}

/// Displays a single number ball
struct NumberBall: View {
    let number: Int
    let isPowerball: Bool
    var isMatched: Bool = false
    
    var ballColor: Color {
        if isMatched {
            return Color.green
        }
        return isPowerball ? Color.red : Color.blue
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

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // No updates needed
    }
}
