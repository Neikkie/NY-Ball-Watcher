//
//  OnboardingView.swift
//  NY Powerball
//
//  Created by Shanique Beckford on 3/11/26.
//

import SwiftUI

struct OnboardingView: View {
    @ObservedObject var localization: LocalizationManager
    @Binding var hasCompletedOnboarding: Bool
    
    @State private var currentPage = 0
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color.blue.opacity(0.1), Color.teal.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            TabView(selection: $currentPage) {
                // Page 1: Language Selection
                LanguageSelectionPage(localization: localization)
                    .tag(0)
                
                // Page 2: Welcome
                WelcomePage(localization: localization)
                    .tag(1)
                
                // Page 3: Features
                FeaturesPage(localization: localization)
                    .tag(2)
                
                // Page 4: Legal Disclaimer
                DisclaimerPage(
                    localization: localization,
                    hasCompletedOnboarding: $hasCompletedOnboarding
                )
                .tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
        }
    }
}

// MARK: - Language Selection Page

struct LanguageSelectionPage: View {
    @ObservedObject var localization: LocalizationManager
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Globe icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.teal.opacity(0.3), Color.blue.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 150, height: 150)
                    .blur(radius: 20)
                
                Image(systemName: "globe")
                    .font(.system(size: 100))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.teal, Color.blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            VStack(spacing: 12) {
                Text("Select Your Language")
                    .font(.system(size: 32, weight: .bold))
                Text("选择语言 • Seleccionar idioma • Choisir la langue")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            // Language options
            VStack(spacing: 16) {
                ForEach(LocalizationManager.Language.allCases) { language in
                    Button {
                        withAnimation {
                            localization.currentLanguage = language
                        }
                    } label: {
                        HStack {
                            // Flag or icon (using text for simplicity)
                            Text(languageFlag(for: language))
                                .font(.system(size: 32))
                            
                            Text(language.rawValue)
                                .font(.system(size: 20, weight: localization.currentLanguage == language ? .bold : .regular))
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            if localization.currentLanguage == language {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(.teal)
                            } else {
                                Image(systemName: "circle")
                                    .font(.system(size: 28))
                                    .foregroundColor(.gray.opacity(0.3))
                            }
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(localization.currentLanguage == language ? Color.teal.opacity(0.1) : Color(.systemBackground))
                                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(localization.currentLanguage == language ? Color.teal : Color.gray.opacity(0.2), lineWidth: 2)
                        )
                    }
                }
            }
            .padding(.horizontal, 30)
            
            Spacer()
            
            // Continue hint
            VStack(spacing: 8) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 20))
                    .foregroundColor(.secondary)
                Text("Swipe to continue")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            .padding(.bottom, 50)
        }
    }
    
    private func languageFlag(for language: LocalizationManager.Language) -> String {
        switch language {
        case .english: return "🇺🇸"
        case .spanish: return "🇪🇸"
        case .french: return "🇫🇷"
        case .chinese: return "🇨🇳"
        }
    }
}

// MARK: - Welcome Page

struct WelcomePage: View {
    @ObservedObject var localization: LocalizationManager
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Animated logo/icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.blue.opacity(0.3), Color.teal.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 150, height: 150)
                    .blur(radius: 20)
                
                Image(systemName: "chart.line.uptrend.xyaxis.circle.fill")
                    .font(.system(size: 100))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.blue, Color.teal],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            VStack(spacing: 12) {
                Text(localization.translate("onboarding.welcome"))
                    .font(.system(size: 36, weight: .bold))
                    .multilineTextAlignment(.center)
                
                Text(localization.translate("onboarding.welcomeSubtitle"))
                    .font(.system(size: 18))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
            }
            
            Spacer()
            
            // Swipe hint
            VStack(spacing: 8) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 20))
                    .foregroundColor(.secondary)
                Text(localization.translate("onboarding.swipe"))
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            .padding(.bottom, 50)
        }
        .padding()
    }
}

// MARK: - Features Page

struct FeaturesPage: View {
    @ObservedObject var localization: LocalizationManager
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            Text(localization.translate("onboarding.features"))
                .font(.system(size: 32, weight: .bold))
            
            VStack(spacing: 24) {
                FeatureRow(
                    icon: "calendar.badge.clock",
                    title: localization.translate("onboarding.feature1Title"),
                    description: localization.translate("onboarding.feature1Desc"),
                    color: .blue
                )
                
                FeatureRow(
                    icon: "ticket.fill",
                    title: localization.translate("onboarding.feature2Title"),
                    description: localization.translate("onboarding.feature2Desc"),
                    color: .green
                )
                
                FeatureRow(
                    icon: "globe",
                    title: localization.translate("onboarding.feature3Title"),
                    description: localization.translate("onboarding.feature3Desc"),
                    color: .teal
                )
                
                FeatureRow(
                    icon: "lock.shield.fill",
                    title: localization.translate("onboarding.feature4Title"),
                    description: localization.translate("onboarding.feature4Desc"),
                    color: .purple
                )
            }
            .padding(.horizontal, 30)
            
            Spacer()
            
            // Swipe hint
            VStack(spacing: 8) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 20))
                    .foregroundColor(.secondary)
                Text(localization.translate("onboarding.swipe"))
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            .padding(.bottom, 50)
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(.white)
                .frame(width: 60, height: 60)
                .background(
                    LinearGradient(
                        colors: [color, color.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(15)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
}

// MARK: - Disclaimer Page

struct DisclaimerPage: View {
    @ObservedObject var localization: LocalizationManager
    @Binding var hasCompletedOnboarding: Bool
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            // Warning icon
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 70))
                .foregroundColor(.orange)
            
            Text(localization.translate("onboarding.disclaimer"))
                .font(.system(size: 28, weight: .bold))
            
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(localization.translate("settings.disclaimerText"))
                        .font(.system(size: 15))
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "link.circle.fill")
                                .foregroundColor(.blue)
                            Text(localization.translate("settings.dataSource"))
                                .font(.system(size: 14, weight: .semibold))
                        }
                        
                        Link("data.ny.gov/d6yy-54nr", destination: URL(string: "https://data.ny.gov/Government-Finance/Lottery-Powerball-Winning-Numbers-Beginning-2010/d6yy-54nr/about_data")!)
                            .font(.system(size: 13))
                            .foregroundColor(.blue)
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.systemBackground))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.orange.opacity(0.3), lineWidth: 2)
                )
            }
            .frame(maxHeight: 300)
            .padding(.horizontal, 20)
            
            Spacer()
            
            // Accept button
            Button {
                withAnimation {
                    hasCompletedOnboarding = true
                    UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
                }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 22))
                    Text(localization.translate("onboarding.understand"))
                        .font(.system(size: 20, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(
                    LinearGradient(
                        colors: [Color.blue, Color.teal],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
                .shadow(color: Color.blue.opacity(0.3), radius: 10, x: 0, y: 5)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 50)
        }
    }
}
