//
//  StatisticsView.swift
//  NY Powerball
//
//  Created by Shanique Beckford on 3/11/26.
//

import SwiftUI

struct StatisticsView: View {
    @ObservedObject var powerballService: PowerballService
    @ObservedObject var megaMillionsService: MegaMillionsService
    @ObservedObject var localization: LocalizationManager
    
    @State private var selectedLottery = 0 // 0 = Powerball, 1 = Mega Millions
    
    var body: some View {
        ZStack {
            // Soft gradient background
            LinearGradient(
                colors: [Color(.systemBackground), Color.orange.opacity(0.03)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Enhanced Header with Animation
                    VStack(spacing: 16) {
                        ZStack {
                            // Glowing background
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [Color.orange.opacity(0.3), Color.clear],
                                        center: .center,
                                        startRadius: 30,
                                        endRadius: 80
                                    )
                                )
                                .frame(width: 120, height: 120)
                            
                            // Main icon
                            Image(systemName: "chart.bar.fill")
                                .font(.system(size: 60, weight: .bold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.orange, Color.red],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: Color.orange.opacity(0.5), radius: 10, x: 0, y: 5)
                        }
                        
                        Text(localization.translate("stats.title"))
                            .font(.system(size: 32, weight: .black))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.orange, Color.red],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        
                        Text(localization.translate("stats.subtitle"))
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 30)
                        
                        // Lottery Selector with premium styling
                        Picker("Select Lottery", selection: $selectedLottery) {
                            Text("⚡️ Powerball").tag(0)
                            Text("✨ Mega Millions").tag(1)
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal, 30)
                        
                        // Data count badge
                        let drawingCount = selectedLottery == 0 ? powerballService.drawings.count : megaMillionsService.drawings.count
                        if drawingCount > 0 {
                            HStack(spacing: 8) {
                                Image(systemName: "chart.line.uptrend.xyaxis")
                                    .font(.system(size: 14))
                                Text("\(drawingCount) drawings analyzed")
                                    .font(.system(size: 14, weight: .semibold))
                            }
                            .foregroundColor(selectedLottery == 0 ? .red : .orange)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill((selectedLottery == 0 ? Color.red : Color.orange).opacity(0.15))
                            )
                        }
                    }
                    .padding(.top, 20)
                    
                    // Show statistics based on selected lottery
                    if selectedLottery == 0 {
                        // POWERBALL STATISTICS
                        if powerballService.drawings.isEmpty {
                            VStack(spacing: 20) {
                                Image(systemName: "chart.bar.xaxis")
                                    .font(.system(size: 60))
                                    .foregroundColor(.secondary)
                                
                                Text(localization.translate("stats.noData"))
                                    .font(.system(size: 18))
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxHeight: .infinity)
                            .padding(.top, 60)
                        } else {
                            // Hot Numbers Section
                            NumberFrequencySection(
                                title: localization.translate("stats.hotNumbers"),
                                subtitle: localization.translate("stats.hotNumbersDesc"),
                                numbers: getPowerballHotNumbers(),
                                color: .red,
                                icon: "flame.fill",
                                localization: localization
                            )
                            .padding(.horizontal, 20)
                            
                            // Banner Ad - Natural break between sections
                            BannerViewContainer(bannerAdType: .numberStatisticsViewAd)
                                .frame(height: 60)
                                .padding(.vertical, 12)
                            
                            // Cold Numbers Section
                            NumberFrequencySection(
                                title: localization.translate("stats.coldNumbers"),
                                subtitle: localization.translate("stats.coldNumbersDesc"),
                                numbers: getPowerballColdNumbers(),
                                color: .blue,
                                icon: "snowflake",
                                localization: localization
                            )
                            .padding(.horizontal, 20)
                            
                            // Most Common Powerball Section
                            PowerballFrequencySection(
                                title: localization.translate("stats.commonPowerball"),
                                subtitle: localization.translate("stats.commonPowerballDesc"),
                                powerballs: getCommonPowerballs(),
                                localization: localization,
                                color: .red,
                                icon: "bolt.fill"
                            )
                            .padding(.horizontal, 20)
                        }
                    } else {
                        // MEGA MILLIONS STATISTICS
                        if megaMillionsService.drawings.isEmpty {
                            VStack(spacing: 20) {
                                Image(systemName: "chart.bar.xaxis")
                                    .font(.system(size: 60))
                                    .foregroundColor(.secondary)
                                
                                Text(localization.translate("stats.noData"))
                                    .font(.system(size: 18))
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxHeight: .infinity)
                            .padding(.top, 60)
                        } else {
                            // Hot Numbers Section
                            NumberFrequencySection(
                                title: localization.translate("stats.hotNumbers"),
                                subtitle: localization.translate("stats.hotNumbersDesc"),
                                numbers: getMegaMillionsHotNumbers(),
                                color: .orange,
                                icon: "flame.fill",
                                localization: localization
                            )
                            .padding(.horizontal, 20)
                            
                            // Banner Ad - Natural break between sections
                            BannerViewContainer(bannerAdType: .numberStatisticsViewAd)
                                .frame(height: 60)
                                .padding(.vertical, 12)
                            
                            // Cold Numbers Section
                            NumberFrequencySection(
                                title: localization.translate("stats.coldNumbers"),
                                subtitle: localization.translate("stats.coldNumbersDesc"),
                                numbers: getMegaMillionsColdNumbers(),
                                color: .blue,
                                icon: "snowflake",
                                localization: localization
                            )
                            .padding(.horizontal, 20)
                            
                            // Most Common Mega Ball Section
                            PowerballFrequencySection(
                                title: localization.translate("stats.commonMegaBall"),
                                subtitle: localization.translate("stats.commonMegaBallDesc"),
                                powerballs: getCommonMegaBalls(),
                                localization: localization,
                                color: .yellow,
                                icon: "star.fill"
                            )
                            .padding(.horizontal, 20)
                        }
                    }
                }
                .padding(.bottom, 30)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Powerball Statistics Calculations
    
    private func getPowerballHotNumbers() -> [(number: Int, count: Int)] {
        var frequency: [Int: Int] = [:]
        
        // Count all main numbers from drawings
        for drawing in powerballService.drawings {
            for number in drawing.mainNumbers {
                frequency[number, default: 0] += 1
            }
        }
        
        // Sort by frequency and return top 10
        return frequency.sorted { $0.value > $1.value }
            .prefix(10)
            .map { (number: $0.key, count: $0.value) }
    }
    
    private func getPowerballColdNumbers() -> [(number: Int, count: Int)] {
        var frequency: [Int: Int] = [:]
        
        // Initialize all possible numbers with 0 (Powerball main numbers: 1-69)
        for i in 1...69 {
            frequency[i] = 0
        }
        
        // Count all main numbers from drawings
        for drawing in powerballService.drawings {
            for number in drawing.mainNumbers {
                frequency[number, default: 0] += 1
            }
        }
        
        // Sort by frequency (ascending) and return bottom 10
        return frequency.sorted { $0.value < $1.value }
            .prefix(10)
            .map { (number: $0.key, count: $0.value) }
    }
    
    private func getCommonPowerballs() -> [(number: Int, count: Int)] {
        var frequency: [Int: Int] = [:]
        
        // Count all powerball numbers from drawings
        for drawing in powerballService.drawings {
            if let powerball = drawing.powerballNumber {
                frequency[powerball, default: 0] += 1
            }
        }
        
        // Sort by frequency and return top 5
        return frequency.sorted { $0.value > $1.value }
            .prefix(5)
            .map { (number: $0.key, count: $0.value) }
    }
    
    // MARK: - Mega Millions Statistics Calculations
    
    private func getMegaMillionsHotNumbers() -> [(number: Int, count: Int)] {
        var frequency: [Int: Int] = [:]
        
        // Count all main numbers from drawings
        for drawing in megaMillionsService.drawings {
            for number in drawing.mainNumbers {
                frequency[number, default: 0] += 1
            }
        }
        
        // Sort by frequency and return top 10
        return frequency.sorted { $0.value > $1.value }
            .prefix(10)
            .map { (number: $0.key, count: $0.value) }
    }
    
    private func getMegaMillionsColdNumbers() -> [(number: Int, count: Int)] {
        var frequency: [Int: Int] = [:]
        
        // Initialize all possible numbers with 0 (Mega Millions main numbers: 1-70)
        for i in 1...70 {
            frequency[i] = 0
        }
        
        // Count all main numbers from drawings
        for drawing in megaMillionsService.drawings {
            for number in drawing.mainNumbers {
                frequency[number, default: 0] += 1
            }
        }
        
        // Sort by frequency (ascending) and return bottom 10
        return frequency.sorted { $0.value < $1.value }
            .prefix(10)
            .map { (number: $0.key, count: $0.value) }
    }
    
    private func getCommonMegaBalls() -> [(number: Int, count: Int)] {
        var frequency: [Int: Int] = [:]
        
        // Count all Mega Ball numbers from drawings
        for drawing in megaMillionsService.drawings {
            if let megaBall = drawing.megaBallNumber {
                frequency[megaBall, default: 0] += 1
            }
        }
        
        // Sort by frequency and return top 5
        return frequency.sorted { $0.value > $1.value }
            .prefix(5)
            .map { (number: $0.key, count: $0.value) }
    }
}

// MARK: - Number Frequency Section

struct NumberFrequencySection: View {
    let title: String
    let subtitle: String
    let numbers: [(number: Int, count: Int)]
    let color: Color
    let icon: String
    @ObservedObject var localization: LocalizationManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(color)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
            }
            
            // Numbers grid
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(numbers, id: \.number) { item in
                    VStack(spacing: 6) {
                        ZStack {
                            Circle()
                                .fill(color.opacity(0.2))
                                .frame(width: 50, height: 50)
                            
                            Circle()
                                .stroke(color, lineWidth: 2)
                                .frame(width: 50, height: 50)
                            
                            Text("\(item.number)")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.primary)
                        }
                        
                        Text("\(item.count)x")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(color.opacity(0.3), lineWidth: 2)
        )
    }
}

// MARK: - Powerball Frequency Section

struct PowerballFrequencySection: View {
    let title: String
    let subtitle: String
    let powerballs: [(number: Int, count: Int)]
    @ObservedObject var localization: LocalizationManager
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(color)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
            }
            
            // Special balls list
            VStack(spacing: 12) {
                ForEach(powerballs, id: \.number) { item in
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(color.opacity(0.2))
                                .frame(width: 50, height: 50)
                            
                            Circle()
                                .stroke(color, lineWidth: 2)
                                .frame(width: 50, height: 50)
                            
                            Text("\(item.number)")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.primary)
                        }
                        
                        Text(localization.translate("stats.drawnTimes"))
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text("\(item.count)")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(color)
                    }
                    
                    if item.number != powerballs.last?.number {
                        Divider()
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(color.opacity(0.3), lineWidth: 2)
        )
    }
}
