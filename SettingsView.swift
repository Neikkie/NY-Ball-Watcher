//
//  SettingsView.swift
//  NY Powerball
//
//  Created by Shanique Beckford on 3/10/26.
//

import SwiftUI
import SafariServices

struct SettingsView: View {
    @ObservedObject var localization: LocalizationManager
    @ObservedObject var achievementManager: AchievementManager
    @StateObject private var notificationManager = NotificationManager()
    @State private var showLanguagePicker = false
    @State private var showWebView = false
    @State private var selectedURL: URL?
    
    var body: some View {
        ZStack {
            // Soft gradient background
            LinearGradient(
                colors: [Color(.systemBackground), Color.teal.opacity(0.03)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.teal)
                        
                        Text(localization.translate("settings.title"))
                            .font(.system(size: 28, weight: .bold))
                    }
                    .padding(.top, 20)
                    
                    // Language Selection
                    VStack(alignment: .leading, spacing: 16) {
                        Text(localization.translate("settings.language"))
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.primary)
                            .padding(.horizontal, 20)
                        
                        Button {
                            showLanguagePicker = true
                        } label: {
                            HStack {
                                Image(systemName: "globe")
                                    .font(.system(size: 24))
                                    .foregroundColor(.teal)
                                    .frame(width: 40)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(localization.translate("settings.selectLanguage"))
                                        .font(.system(size: 14))
                                        .foregroundColor(.secondary)
                                    
                                    Text(localization.currentLanguage.rawValue)
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.primary)
                                }
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                            }
                            .padding(20)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(.systemBackground))
                                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.teal.opacity(0.3), lineWidth: 2)
                            )
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Notifications Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text(localization.translate("settings.notifications"))
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.primary)
                            .padding(.horizontal, 20)
                        
                        VStack(spacing: 16) {
                            // Enable Notifications Toggle
                            HStack {
                                Image(systemName: "bell.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(.teal)
                                    .frame(width: 40)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(localization.translate("settings.enableNotifications"))
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(.primary)
                                    
                                    Text(localization.translate("settings.notificationsDesc"))
                                        .font(.system(size: 13))
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                Toggle("", isOn: $notificationManager.isEnabled)
                                    .labelsHidden()
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(.systemBackground))
                                    .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.teal.opacity(0.3), lineWidth: 1.5)
                            )
                            
                            // Reminder Time Picker
                            if notificationManager.isEnabled {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Image(systemName: "clock.fill")
                                            .font(.system(size: 20))
                                            .foregroundColor(.teal)
                                            .frame(width: 40)
                                        
                                        Text(localization.translate("settings.reminderTime"))
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundColor(.primary)
                                    }
                                    
                                    Picker("", selection: $notificationManager.reminderTime) {
                                        Text(localization.translate("settings.15minutes")).tag(15)
                                        Text(localization.translate("settings.30minutes")).tag(30)
                                        Text(localization.translate("settings.1hour")).tag(60)
                                        Text(localization.translate("settings.2hours")).tag(120)
                                    }
                                    .pickerStyle(.segmented)
                                }
                                .padding(16)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(.systemBackground))
                                        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.teal.opacity(0.3), lineWidth: 1.5)
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // About Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text(localization.translate("settings.about"))
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.primary)
                            .padding(.horizontal, 20)
                        
                        VStack(spacing: 12) {
                            // Version Info
                            HStack {
                                Image(systemName: "info.circle")
                                    .font(.system(size: 20))
                                    .foregroundColor(.teal)
                                    .frame(width: 40)
                                
                                Text(localization.translate("settings.version"))
                                    .font(.system(size: 16))
                                    .foregroundColor(.secondary)
                                
                                Spacer()
                                
                                Text("1.0.0")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.primary)
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(.systemBackground))
                                    .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.teal.opacity(0.3), lineWidth: 1.5)
                            )
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Links Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text(localization.translate("settings.links"))
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.primary)
                            .padding(.horizontal, 20)
                        
                        VStack(spacing: 12) {
                            LinkButton(
                                title: localization.translate("settings.home"),
                                icon: "house.fill",
                                url: "https://dinerdapps.wixsite.com/website-5"
                            ) { url in
                                selectedURL = url
                                showWebView = true
                            }
                            
                            LinkButton(
                                title: localization.translate("settings.aboutLink"),
                                icon: "info.circle.fill",
                                url: "https://dinerdapps.wixsite.com/website-5/about"
                            ) { url in
                                selectedURL = url
                                showWebView = true
                            }
                            
                            LinkButton(
                                title: localization.translate("settings.privacyPolicy"),
                                icon: "lock.shield.fill",
                                url: "https://dinerdapps.wixsite.com/website-5/privacy-policy"
                            ) { url in
                                selectedURL = url
                                showWebView = true
                            }
                            
                            LinkButton(
                                title: localization.translate("settings.termsConditions"),
                                icon: "doc.text.fill",
                                url: "https://dinerdapps.wixsite.com/website-5/blank-page"
                            ) { url in
                                selectedURL = url
                                showWebView = true
                            }
                            
                            LinkButton(
                                title: localization.translate("settings.usage"),
                                icon: "chart.bar.fill",
                                url: "https://dinerdapps.wixsite.com/website-5/about-1"
                            ) { url in
                                selectedURL = url
                                showWebView = true
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Legal Disclaimer Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text(localization.translate("settings.disclaimer"))
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.primary)
                            .padding(.horizontal, 20)
                        
                        VStack(alignment: .leading, spacing: 16) {
                            // Disclaimer text
                            VStack(alignment: .leading, spacing: 12) {
                                HStack(alignment: .top, spacing: 12) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .font(.system(size: 18))
                                        .foregroundColor(.orange)
                                    
                                    Text(localization.translate("settings.disclaimerText"))
                                        .font(.system(size: 14))
                                        .foregroundColor(.secondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                
                                Divider()
                                
                                // Data source
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Image(systemName: "link.circle.fill")
                                            .font(.system(size: 16))
                                            .foregroundColor(.blue)
                                        Text(localization.translate("settings.dataSource"))
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(.primary)
                                    }
                                    
                                    Link("data.ny.gov/d6yy-54nr", destination: URL(string: "https://data.ny.gov/Government-Finance/Lottery-Powerball-Winning-Numbers-Beginning-2010/d6yy-54nr/about_data")!)
                                        .font(.system(size: 13))
                                        .foregroundColor(.blue)
                                        .underline()
                                }
                            }
                            .padding(20)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(.systemBackground))
                                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.orange.opacity(0.3), lineWidth: 2)
                            )
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Info text
                    Text("NY Ball Watcher\nStay updated with the latest winning numbers")
                        .font(.system(size: 14))
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                        .padding(.top, 20)
                }
                .padding(.bottom, 30)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showLanguagePicker) {
            LanguagePickerView(localization: localization, isPresented: $showLanguagePicker)
        }
        .sheet(isPresented: $showWebView) {
            if let url = selectedURL {
                SafariView(url: url)
            }
        }
    }
}

// MARK: - Link Button

struct LinkButton: View {
    let title: String
    let icon: String
    let url: String
    let onTap: (URL) -> Void
    
    var body: some View {
        Button {
            if let url = URL(string: url) {
                onTap(url)
            }
        } label: {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(.teal)
                    .frame(width: 40)
                
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemBackground))
                    .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.teal.opacity(0.3), lineWidth: 1.5)
            )
        }
    }
}

// MARK: - Safari View

struct SafariView: UIViewControllerRepresentable {
    let url: URL
    
    func makeUIViewController(context: Context) -> SFSafariViewController {
        let config = SFSafariViewController.Configuration()
        config.entersReaderIfAvailable = false
        config.barCollapsingEnabled = true
        
        let safariVC = SFSafariViewController(url: url, configuration: config)
        safariVC.preferredControlTintColor = UIColor.systemTeal
        safariVC.preferredBarTintColor = UIColor.systemBackground
        safariVC.dismissButtonStyle = .close
        
        return safariVC
    }
    
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {
        // No updates needed
    }
}

// MARK: - Drawings Display Card

struct DrawingsDisplayCard: View {
    @ObservedObject var localization: LocalizationManager
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "list.bullet")
                    .font(.system(size: 24))
                    .foregroundColor(.teal)
                    .frame(width: 40)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(localization.translate("settings.drawingsToShow"))
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 12) {
                        DisplayOptionButton(
                            display: .last3,
                            localization: localization,
                            label: localization.translate("settings.last3")
                        )
                        
                        DisplayOptionButton(
                            display: .lastMonth,
                            localization: localization,
                            label: localization.translate("settings.lastMonth")
                        )
                    }
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.teal.opacity(0.3), lineWidth: 2)
            )
        }
    }
}

struct DisplayOptionButton: View {
    let display: LocalizationManager.DrawingsDisplay
    @ObservedObject var localization: LocalizationManager
    let label: String
    
    var isSelected: Bool {
        localization.drawingsDisplay == display
    }
    
    var body: some View {
        Button {
            localization.drawingsDisplay = display
        } label: {
            HStack(spacing: 6) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 16))
                    .foregroundColor(isSelected ? .teal : .gray)
                
                Text(label)
                    .font(.system(size: 15, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(.primary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isSelected ? Color.teal.opacity(0.15) : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? Color.teal.opacity(0.5) : Color.gray.opacity(0.3), lineWidth: 1.5)
            )
        }
    }
}

struct LanguagePickerView: View {
    @ObservedObject var localization: LocalizationManager
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color(.systemBackground), Color.teal.opacity(0.03)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(LocalizationManager.Language.allCases) { language in
                            Button {
                                localization.currentLanguage = language
                                isPresented = false
                            } label: {
                                HStack {
                                    Text(language.rawValue)
                                        .font(.system(size: 20, weight: .medium))
                                        .foregroundColor(.primary)
                                    
                                    Spacer()
                                    
                                    if localization.currentLanguage == language {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 24))
                                            .foregroundColor(.teal)
                                    }
                                }
                                .padding(20)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color(.systemBackground))
                                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(
                                            localization.currentLanguage == language
                                                ? Color.teal.opacity(0.6)
                                                : Color.teal.opacity(0.2),
                                            lineWidth: 2
                                        )
                                )
                            }
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle(localization.translate("settings.selectLanguage"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isPresented = false
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.gray)
                    }
                }
            }
        }
    }
}
