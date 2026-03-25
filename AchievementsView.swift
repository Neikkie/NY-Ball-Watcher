//
//  AchievementsView.swift
//  NY Powerball
//
//  Created by Shanique Beckford on 3/11/26.
//

import SwiftUI

struct AchievementsView: View {
    @ObservedObject var achievementManager: AchievementManager
    @ObservedObject var localization: LocalizationManager
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(.systemBackground), Color.yellow.opacity(0.03)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "trophy.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.yellow)
                        
                        Text(localization.translate("achievements.title"))
                            .font(.system(size: 28, weight: .bold))
                        
                        Text(localization.translate("achievements.subtitle"))
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)
                    
                    // Progress Stats
                    HStack(spacing: 16) {
                        StatCard(
                            value: "\(achievementManager.unlockedAchievements.count)",
                            label: localization.translate("achievements.unlocked"),
                            total: "\(Achievement.allAchievements.count)",
                            icon: "star.fill",
                            color: .yellow
                        )
                        
                        StatCard(
                            value: "\(achievementManager.ticketsAdded)",
                            label: localization.translate("achievements.ticketsAdded"),
                            total: nil,
                            icon: "ticket.fill",
                            color: .blue
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // Achievements Grid
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        ForEach(Achievement.allAchievements) { achievement in
                            AchievementCard(
                                achievement: achievement,
                                isUnlocked: achievementManager.unlockedAchievements.contains(achievement.id),
                                localization: localization
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 30)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Mark all achievements as viewed when user opens the tab
            achievementManager.markAchievementsAsViewed()
        }
    }
}

struct StatCard: View {
    let value: String
    let label: String
    let total: String?
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(color)
            
            if let total = total {
                Text("\(value)/\(total)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.primary)
            } else {
                Text(value)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.primary)
            }
            
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 5)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(color.opacity(0.3), lineWidth: 2)
        )
    }
}

struct AchievementCard: View {
    let achievement: Achievement
    let isUnlocked: Bool
    @ObservedObject var localization: LocalizationManager
    
    var achievementColor: Color {
        switch achievement.color {
        case "blue": return .blue
        case "purple": return .purple
        case "orange": return .orange
        case "green": return .green
        case "teal": return .teal
        case "red": return .red
        case "pink": return .pink
        default: return .gray
        }
    }
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(isUnlocked ? achievementColor.opacity(0.2) : Color.gray.opacity(0.1))
                    .frame(width: 70, height: 70)
                
                Circle()
                    .stroke(isUnlocked ? achievementColor : Color.gray.opacity(0.3), lineWidth: 3)
                    .frame(width: 70, height: 70)
                
                Image(systemName: achievement.icon)
                    .font(.system(size: 32))
                    .foregroundColor(isUnlocked ? achievementColor : .gray.opacity(0.5))
            }
            
            Text(localization.translate(achievement.titleKey))
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(isUnlocked ? .primary : .secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            
            Text(localization.translate(achievement.descriptionKey))
                .font(.system(size: 11))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .padding(16)
        .frame(height: 180)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(isUnlocked ? 0.08 : 0.04), radius: 8, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(
                    isUnlocked ? achievementColor.opacity(0.4) : Color.gray.opacity(0.2),
                    lineWidth: isUnlocked ? 2 : 1
                )
        )
        .opacity(isUnlocked ? 1.0 : 0.6)
    }
}
