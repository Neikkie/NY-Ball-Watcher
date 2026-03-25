//
//  ContentView.swift
//  NY Powerball
//
//  Created by Shanique Beckford on 3/7/26.
//

import SwiftUI
import Combine

struct ContentView: View {
    @StateObject private var powerballService = PowerballService()
    @StateObject private var megaMillionsService = MegaMillionsService()
    @StateObject private var ticketManager = TicketManager()
    @StateObject private var localization = LocalizationManager()
    @StateObject private var achievementManager = AchievementManager()
    
    @State private var showAddTicket = false
    @State private var selectedTab = 0
    @State private var lastCheckedDrawing: String?
    @State private var appearAnimation = false
    @State private var megaAppearAnimation = false
    @State private var hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    @State private var showNewAchievement = false
    @State private var showAchievements = false
    @State private var ticketToEdit: UserTicket?
    
    // Timer for automatic updates (checks every 30 minutes)
    let timer = Timer.publish(every: 1800, on: .main, in: .common).autoconnect()
    
    // Show last 10 Powerball drawings
    var filteredDrawings: [PowerballDrawing] {
        return Array(powerballService.drawings.prefix(10))
    }
    
    var body: some View {
        if !hasCompletedOnboarding {
            OnboardingView(localization: localization, hasCompletedOnboarding: $hasCompletedOnboarding)
        } else {
            mainAppView
        }
    }
    
    var mainAppView: some View {
        TabView(selection: $selectedTab) {
            // Drawings Tab
            NavigationView {
                drawingsView
            }
            .tabItem {
                Label(localization.translate("tab.drawings"), systemImage: "chart.bar.fill")
            }
            .tag(0)
            
            // Mega Millions Tab
            NavigationView {
                megaMillionsView
            }
            .tabItem {
                Label(localization.translate("mega.title"), systemImage: "star.circle.fill")
            }
            .tag(1)
            
            // My Tickets Tab
            NavigationView {
                myTicketsView
            }
            .tabItem {
                Label(localization.translate("tab.tickets"), systemImage: "ticket.fill")
            }
            .tag(2)
            
            // Statistics Tab
            NavigationView {
                StatisticsView(powerballService: powerballService, megaMillionsService: megaMillionsService, localization: localization)
            }
            .tabItem {
                Label(localization.translate("tab.statistics"), systemImage: "chart.line.uptrend.xyaxis")
            }
            .tag(3)
            
            // Settings Tab
            NavigationView {
                SettingsView(localization: localization, achievementManager: achievementManager)
            }
            .tabItem {
                Label(localization.translate("tab.settings"), systemImage: "gearshape.fill")
            }
            .tag(4)
        }
        .accentColor(.blue)
        .task {
            await powerballService.fetchDrawings()
            checkForNewDrawings()
            achievementManager.recordDailyVisit()
            achievementManager.recordDrawingChecked()
            withAnimation(.easeIn(duration: 0.4)) {
                appearAnimation = true
            }
        }
        .refreshable {
            await powerballService.fetchDrawings()
            checkForNewDrawings()
            achievementManager.recordDrawingChecked()
        }
        .onReceive(timer) { _ in
            Task {
                await powerballService.fetchDrawings()
                checkForNewDrawings()
            }
        }
        .sheet(isPresented: $showAchievements) {
            NavigationView {
                AchievementsView(achievementManager: achievementManager, localization: localization)
            }
        }
    }
    
    // MARK: - Drawings View
    
    private var drawingsView: some View {
        ZStack {
            // Premium gradient background - Red & Blue theme
            LinearGradient(
                colors: [
                    Color.red.opacity(0.08),
                    Color.blue.opacity(0.12),
                    Color(.systemBackground)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                if powerballService.isLoading {
                    VStack(spacing: 30) {
                        // Animated lottery balls loading
                        HStack(spacing: 16) {
                            ForEach(0..<5, id: \.self) { index in
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.red.opacity(0.3), Color.blue.opacity(0.3)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 50, height: 50)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white.opacity(0.5), lineWidth: 2)
                                    )
                                    .shadow(color: Color.red.opacity(0.3), radius: 8, x: 0, y: 4)
                                    .scaleEffect(appearAnimation ? 1.0 : 0.5)
                                    .opacity(appearAnimation ? 1.0 : 0.3)
                                    .animation(
                                        Animation
                                            .easeInOut(duration: 0.6)
                                            .repeatForever(autoreverses: true)
                                            .delay(Double(index) * 0.1),
                                        value: appearAnimation
                                    )
                            }
                        }
                        
                        Text(localization.translate("drawings.loading"))
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.secondary)
                            .opacity(appearAnimation ? 1.0 : 0.5)
                            .animation(
                                Animation
                                    .easeInOut(duration: 1.0)
                                    .repeatForever(autoreverses: true),
                                value: appearAnimation
                            )
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = powerballService.errorMessage {
                    VStack(spacing: 24) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.orange)
                        
                        Text(localization.translate("drawings.error"))
                            .font(.system(size: 24, weight: .bold))
                        
                        Text(error)
                            .font(.system(size: 16))
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                        
                        Button {
                            Task {
                                await powerballService.fetchDrawings()
                            }
                        } label: {
                            Text(localization.translate("drawings.retry"))
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 160, height: 50)
                                .background(Color.blue)
                                .cornerRadius(25)
                        }
                        .padding(.top, 8)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding()
                } else if powerballService.drawings.isEmpty {
                    VStack(spacing: 24) {
                        AnimatedLotteryBall()
                            .padding(.bottom, 10)
                        
                        Text(localization.translate("drawings.noData"))
                            .font(.system(size: 24, weight: .bold))
                        
                        Text(localization.translate("drawings.checkBack"))
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ZStack {
                        // Subtle floating balls in background
                        FloatingBallsBackground()
                            .opacity(0.3)
                        
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 24) {
                                // Premium Powerball Header
                                VStack(spacing: 16) {
                                    // Large Powerball Logo Icon
                                    ZStack {
                                        Circle()
                                            .fill(
                                                LinearGradient(
                                                    colors: [Color.red.opacity(0.2), Color.red.opacity(0.05)],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .frame(width: 100, height: 100)
                                            .blur(radius: 20)
                                        
                                        Circle()
                                            .fill(Color.red)
                                            .frame(width: 70, height: 70)
                                            .shadow(color: Color.red.opacity(0.5), radius: 15, x: 0, y: 5)
                                        
                                        Image(systemName: "bolt.fill")
                                            .font(.system(size: 35, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                    .opacity(appearAnimation ? 1 : 0)
                                    .scaleEffect(appearAnimation ? 1 : 0.8)
                                    
                                    Text(localization.translate("drawings.header"))
                                        .font(.system(size: 32, weight: .black))
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [Color.red, Color.blue],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .multilineTextAlignment(.center)
                                        .lineLimit(2)
                                        .minimumScaleFactor(0.8)
                                        .padding(.horizontal, 20)
                                    
                                    Text(localization.translate("drawings.subtitle"))
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundColor(.secondary)
                                        .multilineTextAlignment(.center)
                                        .lineLimit(3)
                                        .padding(.horizontal, 30)
                                    
                                    // Premium Badge
                                    HStack(spacing: 8) {
                                        Circle()
                                            .fill(Color.red)
                                            .frame(width: 8, height: 8)
                                        Text(localization.translate("drawings.powerballLabel"))
                                            .font(.system(size: 13, weight: .bold))
                                            .tracking(1.5)
                                        Circle()
                                            .fill(Color.blue)
                                            .frame(width: 8, height: 8)
                                    }
                                    .foregroundColor(.primary)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 20)
                                            .fill(Color(.systemBackground))
                                            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(
                                                LinearGradient(
                                                    colors: [Color.red.opacity(0.3), Color.blue.opacity(0.3)],
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                ),
                                                lineWidth: 2
                                            )
                                    )
                                }
                                .padding(.top, 20)
                                .opacity(appearAnimation ? 1 : 0)
                                .offset(y: appearAnimation ? 0 : -20)
                                

                                
                                // Latest Drawing - Featured Card
                                if let latestDrawing = filteredDrawings.first {
                                    VStack(spacing: 12) {
                                        HStack {
                                            ZStack {
                                                Circle()
                                                    .fill(Color.yellow.opacity(0.2))
                                                    .frame(width: 32, height: 32)
                                                Image(systemName: "crown.fill")
                                                    .font(.system(size: 16, weight: .bold))
                                                    .foregroundColor(.yellow)
                                            }
                                            Text(localization.translate("drawings.latestDrawing"))
                                                .font(.system(size: 19, weight: .heavy))
                                                .foregroundStyle(
                                                    LinearGradient(
                                                        colors: [Color.red, Color.blue],
                                                        startPoint: .leading,
                                                        endPoint: .trailing
                                                    )
                                                )
                                                .lineLimit(1)
                                                .minimumScaleFactor(0.7)
                                            Spacer()
                                        }
                                        .padding(.horizontal, 20)
                                        
                                        DrawingRowView(drawing: latestDrawing, isLatest: true, localization: localization, isFeatured: true)
                                            .padding(.horizontal, 20)
                                            .opacity(appearAnimation ? 1 : 0)
                                            .scaleEffect(appearAnimation ? 1 : 0.95)
                                            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.2), value: appearAnimation)
                                    }
                                
                                    // Banner Ad - High engagement position after featured drawing
                                    BannerViewContainer(bannerAdType: .powerballViewAd)
                                        .frame(height: 60)
                                        .padding(.vertical, 12)
                                        .opacity(appearAnimation ? 1 : 0)
                                
                                    // Next Drawing Info
                                    NextDrawingCard(localization: localization)
                                        .padding(.horizontal, 20)
                                        .padding(.top, 8)
                                        .opacity(appearAnimation ? 1 : 0)
                                        .offset(y: appearAnimation ? 0 : 20)
                                        .animation(.easeOut(duration: 0.5).delay(0.3), value: appearAnimation)
                                    
                                    // Quick Statistics Card - Prominent placement
                                    Button {
                                        selectedTab = 3 // Navigate to Statistics tab
                                    } label: {
                                        QuickStatsCard(powerballService: powerballService, localization: localization)
                                            .padding(.horizontal, 20)
                                            .padding(.top, 8)
                                            .opacity(appearAnimation ? 1 : 0)
                                            .offset(y: appearAnimation ? 0 : 20)
                                            .animation(.easeOut(duration: 0.5).delay(0.4), value: appearAnimation)
                                    }
                                    
                                    // Previous Drawings Section
                                    if filteredDrawings.count > 1 {
                                        VStack(spacing: 12) {
                                            HStack {
                                                Image(systemName: "clock.arrow.circlepath")
                                                    .font(.system(size: 16))
                                                    .foregroundColor(.secondary)
                                                Text(localization.translate("drawings.previousDrawings"))
                                                    .font(.system(size: 16, weight: .semibold))
                                                    .foregroundColor(.secondary)
                                                    .lineLimit(1)
                                                    .minimumScaleFactor(0.8)
                                                Spacer()
                                            }
                                            .padding(.horizontal, 20)
                                            .padding(.top, 16)
                                            
                                            ForEach(Array(filteredDrawings.dropFirst().enumerated()), id: \.element.id) { index, drawing in
                                                DrawingRowView(drawing: drawing, isLatest: false, localization: localization, isFeatured: false)
                                                    .padding(.horizontal, 20)
                                                    .opacity(appearAnimation ? 1 : 0)
                                                    .offset(y: appearAnimation ? 0 : 30)
                                                    .animation(.easeOut(duration: 0.5).delay(Double(index + 1) * 0.1), value: appearAnimation)
                                            }
                                        }
                                    }
                                } else {
                                    // Next Drawing Info (if no drawings yet)
                                    NextDrawingCard(localization: localization)
                                        .padding(.horizontal, 20)
                                        .opacity(appearAnimation ? 1 : 0)
                                        .offset(y: appearAnimation ? 0 : 20)
                                        .animation(.easeOut(duration: 0.5).delay(0.2), value: appearAnimation)
                                }
                            }
                            .padding(.bottom, 30)
                        }
                    }
                }
            }
            
            // Floating Achievement Button
            FloatingAchievementButton(
                achievementManager: achievementManager,
                localization: localization,
                showAchievements: $showAchievements
            )
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    Task {
                        await powerballService.fetchDrawings()
                        checkForNewDrawings()
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color.blue.opacity(0.15))
                            .frame(width: 32, height: 32)
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.blue)
                    }
                }
            }
        }
    }
    
    // MARK: - My Tickets View
    
    private var myTicketsView: some View {
        ZStack {
            // Soft gradient background
            LinearGradient(
                colors: [Color(.systemBackground), Color.green.opacity(0.03)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack {
                if ticketManager.tickets.isEmpty {
                    VStack(spacing: 24) {
                        Spacer()
                        
                        ZStack {
                            // Subtle glow effect
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [Color.blue.opacity(0.2), Color.clear],
                                        center: .center,
                                        startRadius: 30,
                                        endRadius: 70
                                    )
                                )
                                .frame(width: 140, height: 140)
                                .blur(radius: 10)
                            
                            Image(systemName: "ticket.fill")
                                .font(.system(size: 80))
                                .foregroundColor(.blue.opacity(0.6))
                        }
                        
                        Text(localization.translate("tickets.noTickets"))
                            .font(.system(size: 28, weight: .bold))
                        
                        Text(localization.translate("tickets.addFirst"))
                            .font(.system(size: 18))
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                            .lineSpacing(4)
                        
                        Button {
                            showAddTicket = true
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 22))
                                Text(localization.translate("tickets.addButton"))
                                    .font(.system(size: 20, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .frame(width: 280, height: 60)
                            .background(
                                LinearGradient(
                                    colors: [Color.blue, Color.blue.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(30)
                            .shadow(color: Color.blue.opacity(0.3), radius: 12, x: 0, y: 6)
                        }
                        .padding(.top, 20)
                        
                        Spacer()
                    }
                    .padding()
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            // Header
                            VStack(spacing: 8) {
                                Text(localization.translate("tickets.title"))
                                    .font(.system(size: 28, weight: .bold))
                                
                                let count = ticketManager.tickets.count
                                let countText = count == 1 ? localization.translate("tickets.count") : localization.translate("tickets.countPlural")
                                Text("\(count) \(countText) \(localization.translate("tickets.saved"))")
                                    .font(.system(size: 16))
                                    .foregroundColor(.secondary)
                            }
                            .padding(.top, 20)
                            
                            // Add Ticket Button
                            Button {
                                showAddTicket = true
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.system(size: 22))
                                    Text(localization.translate("tickets.addButton"))
                                        .font(.system(size: 18, weight: .bold))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(
                                    LinearGradient(
                                        colors: [Color.blue, Color.blue.opacity(0.8)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(16)
                                .shadow(color: Color.blue.opacity(0.3), radius: 10, x: 0, y: 5)
                            }
                            .padding(.horizontal, 20)
                            
                            // Banner Ad - High visibility position after add button
                            BannerViewContainer(bannerAdType: .myTicketViewAd)
                                .frame(height: 60)
                                .padding(.vertical, 12)
                            
                            // Tickets
                            ForEach(ticketManager.tickets) { ticket in
                                TicketRowView(ticket: ticket, latestDrawing: powerballService.latestDrawing, localization: localization)
                                    .padding(.horizontal, 20)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            withAnimation {
                                                ticketManager.removeTicket(ticket)
                                            }
                                        } label: {
                                            Label(localization.translate("tickets.delete"), systemImage: "trash.fill")
                                        }
                                    }
                                    .swipeActions(edge: .leading, allowsFullSwipe: false) {
                                        Button {
                                            ticketToEdit = ticket
                                        } label: {
                                            Label(localization.translate("tickets.edit"), systemImage: "pencil")
                                        }
                                        .tint(.blue)
                                    }
                            }
                        }
                        .padding(.bottom, 30)
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAddTicket) {
            AddTicketView(ticketManager: ticketManager, localization: localization, achievementManager: achievementManager)
        }
        .sheet(item: $ticketToEdit) { ticket in
            EditTicketView(ticketManager: ticketManager, ticket: ticket, localization: localization)
        }
    }
    
    // MARK: - Mega Millions View
    
    private var megaMillionsView: some View {
        ZStack {
            // Vibrant Orange & Gold gradient background
            LinearGradient(
                colors: [
                    Color.orange.opacity(0.15),
                    Color.yellow.opacity(0.08),
                    Color(.systemBackground)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Animated sparkle effects in background
            GeometryReader { geometry in
                ForEach(0..<15, id: \.self) { index in
                    Circle()
                        .fill(Color.orange.opacity(0.1))
                        .frame(width: CGFloat.random(in: 20...60))
                        .position(
                            x: CGFloat.random(in: 0...geometry.size.width),
                            y: CGFloat.random(in: 0...geometry.size.height)
                        )
                        .blur(radius: 15)
                }
            }
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                if megaMillionsService.isLoading {
                    VStack(spacing: 30) {
                        // Animated lottery balls loading
                        HStack(spacing: 16) {
                            ForEach(0..<5, id: \.self) { index in
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.orange.opacity(0.3), Color.yellow.opacity(0.3)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 50, height: 50)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white.opacity(0.5), lineWidth: 2)
                                    )
                                    .shadow(color: Color.orange.opacity(0.3), radius: 8, x: 0, y: 4)
                                    .scaleEffect(megaAppearAnimation ? 1.0 : 0.5)
                                    .opacity(megaAppearAnimation ? 1.0 : 0.3)
                                    .animation(
                                        Animation
                                            .easeInOut(duration: 0.6)
                                            .repeatForever(autoreverses: true)
                                            .delay(Double(index) * 0.1),
                                        value: megaAppearAnimation
                                    )
                            }
                        }
                        
                        Text(localization.translate("drawings.loading"))
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.secondary)
                            .opacity(megaAppearAnimation ? 1.0 : 0.5)
                            .animation(
                                Animation
                                    .easeInOut(duration: 1.0)
                                    .repeatForever(autoreverses: true),
                                value: megaAppearAnimation
                            )
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = megaMillionsService.errorMessage {
                    VStack(spacing: 24) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.orange)
                        
                        Text(localization.translate("drawings.error"))
                            .font(.system(size: 24, weight: .bold))
                        
                        Text(error)
                            .font(.system(size: 16))
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                        
                        Button {
                            Task {
                                await megaMillionsService.fetchDrawings()
                            }
                        } label: {
                            Text(localization.translate("drawings.retry"))
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 160, height: 50)
                                .background(Color.orange)
                                .cornerRadius(25)
                        }
                        .padding(.top, 8)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding()
                } else if megaMillionsService.drawings.isEmpty {
                    VStack(spacing: 24) {
                        AnimatedLotteryBall()
                            .padding(.bottom, 10)
                        
                        Text(localization.translate("drawings.noData"))
                            .font(.system(size: 24, weight: .bold))
                        
                        Text(localization.translate("drawings.checkBack"))
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 24) {
                            // Luxurious Mega Millions Header
                            VStack(spacing: 16) {
                                // Gold Star Mega Ball Icon
                                ZStack {
                                    // Outer glow
                                    ForEach(0..<3) { ring in
                                        Circle()
                                            .stroke(
                                                Color.orange.opacity(0.3 - Double(ring) * 0.1),
                                                lineWidth: 2
                                            )
                                            .frame(
                                                width: 80 + CGFloat(ring) * 20,
                                                height: 80 + CGFloat(ring) * 20
                                            )
                                    }
                                    
                                    // Main golden circle
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [Color.yellow, Color.orange],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 75, height: 75)
                                        .shadow(color: Color.orange.opacity(0.6), radius: 20, x: 0, y: 8)
                                    
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 35, weight: .bold))
                                        .foregroundColor(.white)
                                        .shadow(color: Color.black.opacity(0.3), radius: 2)
                                }
                                .opacity(megaAppearAnimation ? 1 : 0)
                                .scaleEffect(megaAppearAnimation ? 1 : 0.8)
                                .rotationEffect(.degrees(megaAppearAnimation ? 0 : -10))
                                
                                Text(localization.translate("mega.header"))
                                    .font(.system(size: 34, weight: .black))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color.orange, Color.yellow, Color.orange],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                                    .minimumScaleFactor(0.8)
                                    .padding(.horizontal, 20)
                                
                                Text(localization.translate("mega.subtitle"))
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(3)
                                    .padding(.horizontal, 30)
                                
                                // Elegant Badge with borders
                                HStack(spacing: 6) {
                                    Image(systemName: "star.fill")
                                        .font(.system(size: 11))
                                        .foregroundColor(.orange)
                                    Text(localization.translate("mega.label"))
                                        .font(.system(size: 12, weight: .black))
                                        .tracking(2)
                                        .foregroundColor(.orange)
                                    Image(systemName: "star.fill")
                                        .font(.system(size: 11))
                                        .foregroundColor(.orange)
                                }
                                .padding(.horizontal, 24)
                                .padding(.vertical, 10)
                                .background(
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 25)
                                            .fill(
                                                LinearGradient(
                                                    colors: [Color.yellow.opacity(0.2), Color.orange.opacity(0.1)],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                        
                                        RoundedRectangle(cornerRadius: 25)
                                            .stroke(
                                                LinearGradient(
                                                    colors: [Color.orange, Color.yellow],
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                ),
                                                lineWidth: 2.5
                                            )
                                    }
                                )
                                .shadow(color: Color.orange.opacity(0.3), radius: 8, x: 0, y: 4)
                            }
                            .padding(.top, 20)
                            .opacity(megaAppearAnimation ? 1 : 0)
                            .offset(y: megaAppearAnimation ? 0 : -20)
                            
                            // Latest Drawing - Featured Card
                            if let latestDrawing = megaMillionsService.drawings.first {
                                VStack(spacing: 12) {
                                    HStack {
                                        ZStack {
                                            // Animated pulse effect
                                            Circle()
                                                .fill(
                                                    RadialGradient(
                                                        colors: [Color.orange.opacity(0.3), Color.clear],
                                                        center: .center,
                                                        startRadius: 5,
                                                        endRadius: 20
                                                    )
                                                )
                                                .frame(width: 40, height: 40)
                                            
                                            Image(systemName: "seal.fill")
                                                .font(.system(size: 18, weight: .bold))
                                                .foregroundStyle(
                                                    LinearGradient(
                                                        colors: [Color.yellow, Color.orange],
                                                        startPoint: .top,
                                                        endPoint: .bottom
                                                    )
                                                )
                                        }
                                        Text(localization.translate("mega.latestDrawing"))
                                            .font(.system(size: 19, weight: .black))
                                            .tracking(0.5)
                                            .foregroundStyle(
                                                LinearGradient(
                                                    colors: [Color.orange, Color.yellow],
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                )
                                            )
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.7)
                                        Spacer()
                                    }
                                    .padding(.horizontal, 20)
                                    
                                    MegaMillionsRowView(drawing: latestDrawing, isLatest: true, localization: localization, isFeatured: true)
                                        .padding(.horizontal, 20)
                                        .opacity(megaAppearAnimation ? 1 : 0)
                                        .scaleEffect(megaAppearAnimation ? 1 : 0.95)
                                        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.2), value: megaAppearAnimation)
                                }
                                
                                // Banner Ad - High engagement position after featured drawing
                                BannerViewContainer(bannerAdType: .megaMillionViewAd)
                                    .frame(height: 60)
                                    .padding(.vertical, 12)
                                    .opacity(megaAppearAnimation ? 1 : 0)
                                
                                // Quick Statistics Card - Also visible on Mega Millions
                                Button {
                                    selectedTab = 3 // Navigate to Statistics tab
                                } label: {
                                    QuickStatsCard(powerballService: powerballService, localization: localization)
                                        .padding(.horizontal, 20)
                                        .padding(.top, 8)
                                        .opacity(megaAppearAnimation ? 1 : 0)
                                        .offset(y: megaAppearAnimation ? 0 : 20)
                                        .animation(.easeOut(duration: 0.5).delay(0.4), value: megaAppearAnimation)
                                }
                                
                                // Previous Drawings Section
                                if megaMillionsService.drawings.count > 1 {
                                    VStack(spacing: 12) {
                                        HStack {
                                            Image(systemName: "clock.arrow.circlepath")
                                                .font(.system(size: 16))
                                                .foregroundColor(.secondary)
                                            Text(localization.translate("mega.previousDrawings"))
                                                .font(.system(size: 16, weight: .semibold))
                                                .foregroundColor(.secondary)
                                                .lineLimit(1)
                                                .minimumScaleFactor(0.8)
                                            Spacer()
                                        }
                                        .padding(.horizontal, 20)
                                        .padding(.top, 16)
                                        
                                        ForEach(Array(megaMillionsService.drawings.dropFirst().prefix(9).enumerated()), id: \.element.id) { index, drawing in
                                            MegaMillionsRowView(drawing: drawing, isLatest: false, localization: localization, isFeatured: false)
                                                .padding(.horizontal, 20)
                                                .opacity(megaAppearAnimation ? 1 : 0)
                                                .offset(y: megaAppearAnimation ? 0 : 30)
                                                .animation(.easeOut(duration: 0.5).delay(Double(index + 1) * 0.1), value: megaAppearAnimation)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.bottom, 30)
                    }
                }
            }
            
            // Floating Achievement Button
            FloatingAchievementButton(
                achievementManager: achievementManager,
                localization: localization,
                showAchievements: $showAchievements
            )
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    Task {
                        await megaMillionsService.fetchDrawings()
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.orange.opacity(0.2), Color.yellow.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 32, height: 32)
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.orange)
                    }
                }
            }
        }
        .task {
            await megaMillionsService.fetchDrawings()
            withAnimation(.easeIn(duration: 0.4)) {
                megaAppearAnimation = true
            }
        }
        .refreshable {
            await megaMillionsService.fetchDrawings()
        }
    }
    
    // MARK: - Helper Functions
    
    /// Checks for new drawings and notifies about winning tickets
    private func checkForNewDrawings() {
        guard let latest = powerballService.latestDrawing else { return }
        
        // Only check if this is a new drawing we haven't checked before
        if lastCheckedDrawing != latest.drawDate {
            ticketManager.checkForWinners(drawing: latest)
            lastCheckedDrawing = latest.drawDate
        }
    }
}

// MARK: - Helper Functions

func formattedDate(_ date: Date, localization: LocalizationManager) -> String {
    let formatter = DateFormatter()
    formatter.dateStyle = .medium
    formatter.timeStyle = .none
    
    switch localization.currentLanguage.code {
    case "en": formatter.locale = Locale(identifier: "en_US")
    case "es": formatter.locale = Locale(identifier: "es_ES")
    case "fr": formatter.locale = Locale(identifier: "fr_FR")
    case "zh": formatter.locale = Locale(identifier: "zh_CN")
    default: formatter.locale = Locale(identifier: "en_US")
    }
    
    return formatter.string(from: date)
}

// MARK: - Ticket Row View

struct TicketRowView: View {
    let ticket: UserTicket
    let latestDrawing: PowerballDrawing?
    @ObservedObject var localization: LocalizationManager
    
    @State private var celebrationScale: CGFloat = 1.0
    @State private var sparkleRotation: Double = 0
    
    var hasWin: Bool {
        guard let drawing = latestDrawing else { return false }
        let match = ticket.matches(drawing: drawing)
        return match.mainMatches > 0 || match.powerballMatch
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Numbers
            HStack(spacing: 8) {
                Spacer(minLength: 0)
                // Main numbers
                ForEach(ticket.mainNumbers, id: \.self) { number in
                    NumberBall(
                        number: number,
                        isPowerball: false,
                        isMatched: latestDrawing?.mainNumbers.contains(number) ?? false
                    )
                }
                
                // Separator
                Rectangle()
                    .fill(Color.gray.opacity(0.4))
                    .frame(width: 2, height: 40)
                    .padding(.horizontal, 6)
                
                // Powerball
                NumberBall(
                    number: ticket.powerballNumber,
                    isPowerball: true,
                    isMatched: latestDrawing?.powerballNumber == ticket.powerballNumber
                )
                Spacer(minLength: 0)
            }
            .padding(.vertical, 8)
            
            // Match Status
            if let drawing = latestDrawing {
                let match = ticket.matches(drawing: drawing)
                if match.mainMatches > 0 || match.powerballMatch {
                    VStack(spacing: 8) {
                        Divider()
                        
                        HStack(spacing: 8) {
                            ZStack {
                                // Glow effect behind checkmark
                                Circle()
                                    .fill(Color.green.opacity(0.2))
                                    .frame(width: 35, height: 35)
                                    .scaleEffect(celebrationScale)
                                
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(.green)
                                    .scaleEffect(celebrationScale)
                            }
                            .onAppear {
                                withAnimation(
                                    Animation
                                        .easeInOut(duration: 1.0)
                                        .repeatForever(autoreverses: true)
                                ) {
                                    celebrationScale = 1.2
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(localization.translate("tickets.matched"))
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.green)
                                
                                HStack(spacing: 4) {
                                    if match.mainMatches > 0 {
                                        let numberText = match.mainMatches == 1 ? localization.translate("tickets.number") : localization.translate("tickets.numbers")
                                        Text("\(match.mainMatches) \(numberText)")
                                    }
                                    if match.powerballMatch {
                                        if match.mainMatches > 0 {
                                            Text(localization.translate("tickets.and"))
                                        }
                                        Text(localization.translate("tickets.powerball"))
                                            .fontWeight(.bold)
                                    }
                                }
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.green.opacity(0.1))
                        )
                    }
                }
            }
            
            // Date Added
            HStack {
                Image(systemName: "calendar")
                    .font(.system(size: 12))
                Text("\(localization.translate("tickets.added")) \(formattedDate(ticket.dateAdded, localization: localization))")
                    .font(.system(size: 14))
            }
            .foregroundColor(.secondary)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(Color.gray.opacity(0.2), lineWidth: 2)
        )
    }
}

// MARK: - Next Drawing Card

struct NextDrawingCard: View {
    @ObservedObject var localization: LocalizationManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Title
            HStack {
                Image(systemName: "calendar.badge.clock")
                    .font(.system(size: 22))
                    .foregroundColor(.teal)
                Text(localization.translate("drawings.nextDrawing"))
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
            }
            
            Divider()
            
            // Next drawing only
            if let nextDate = NextDrawingHelper.getNextDrawings().first {
                HStack(alignment: .center, spacing: 16) {
                    // Calendar icon with date
                    VStack(spacing: 4) {
                        let calendar = Calendar.current
                        let day = calendar.component(.day, from: nextDate)
                        
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.teal, Color.teal.opacity(0.8)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: 60, height: 60)
                            
                            Text("\(day)")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                    }
                    
                    // Date and countdown
                    VStack(alignment: .leading, spacing: 6) {
                        Text(NextDrawingHelper.formatDrawingDate(nextDate, localization: localization))
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        // Days until
                        let calendar = Calendar.current
                        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: Date()), to: calendar.startOfDay(for: nextDate)).day ?? 0
                        
                        if days == 0 {
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 14))
                                Text(localization.translate("drawings.today"))
                                    .font(.system(size: 16, weight: .medium))
                            }
                            .foregroundColor(.green)
                        } else if days == 1 {
                            HStack(spacing: 4) {
                                Image(systemName: "clock.fill")
                                    .font(.system(size: 14))
                                Text(localization.translate("drawings.tomorrow"))
                                    .font(.system(size: 16, weight: .medium))
                            }
                            .foregroundColor(.orange)
                        } else {
                            HStack(spacing: 4) {
                                Image(systemName: "hourglass")
                                    .font(.system(size: 14))
                                if localization.currentLanguage.code != "zh" {
                                    Text(localization.translate("drawings.in"))
                                }
                                Text("\(days)")
                                    .fontWeight(.bold)
                                Text(days == 1 ? localization.translate("drawings.day") : localization.translate("drawings.days"))
                            }
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                }
                .padding(.vertical, 8)
            }
            
            // Drawing time info
            HStack {
                Image(systemName: "clock.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                Text("Drawings at 10:59 PM ET")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            .padding(.top, 4)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.teal.opacity(0.3), Color.teal.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
        )
    }
}

// MARK: - Quick Statistics Card

struct QuickStatsCard: View {
    @ObservedObject var powerballService: PowerballService
    @ObservedObject var localization: LocalizationManager
    
    var hotNumbers: [(number: Int, count: Int)] {
        var frequency: [Int: Int] = [:]
        for drawing in powerballService.drawings {
            for number in drawing.mainNumbers {
                frequency[number, default: 0] += 1
            }
        }
        return frequency.sorted { $0.value > $1.value }
            .prefix(3)
            .map { (number: $0.key, count: $0.value) }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            // Header with eye-catching design
            HStack {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.orange.opacity(0.3), Color.orange.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: "chart.bar.fill")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.orange)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(localization.translate("stats.title"))
                        .font(.system(size: 20, weight: .black))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.orange, Color.red],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    
                    Text(localization.translate("stats.hotNumbers"))
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Chevron to indicate tap action
                VStack(spacing: 4) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.orange)
                    Text(localization.translate("stats.viewAll"))
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.orange)
                }
            }
            
            Divider()
            
            // Hot Numbers Display
            if !hotNumbers.isEmpty {
                HStack(spacing: 16) {
                    ForEach(hotNumbers, id: \.number) { item in
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.orange.opacity(0.3), Color.red.opacity(0.2)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 60, height: 60)
                                
                                Circle()
                                    .stroke(
                                        LinearGradient(
                                            colors: [Color.orange, Color.red],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        ),
                                        lineWidth: 3
                                    )
                                    .frame(width: 60, height: 60)
                                
                                Text("\(item.number)")
                                    .font(.system(size: 24, weight: .black))
                                    .foregroundColor(.primary)
                            }
                            
                            HStack(spacing: 4) {
                                Image(systemName: "flame.fill")
                                    .font(.system(size: 10))
                                    .foregroundColor(.orange)
                                Text("\(item.count)x")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.orange)
                            }
                        }
                    }
                    
                    Spacer()
                }
            } else {
                Text(localization.translate("stats.noData"))
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
        }
        .padding(20)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemBackground))
                
                // Animated gradient border effect
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        LinearGradient(
                            colors: [Color.orange, Color.red, Color.orange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 3
                    )
                    .shadow(color: Color.orange.opacity(0.4), radius: 12, x: 0, y: 6)
            }
        )
    }
}

// MARK: - Floating Achievement Button

struct FloatingAchievementButton: View {
    @ObservedObject var achievementManager: AchievementManager
    @ObservedObject var localization: LocalizationManager
    @Binding var showAchievements: Bool
    
    @State private var isPulsing = false
    
    var unviewedCount: Int {
        achievementManager.getUnviewedAchievementsCount()
    }
    
    var body: some View {
        VStack {
            Spacer()
            
            HStack {
                Spacer()
                
                Button {
                    // Show Achievements sheet
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        showAchievements = true
                    }
                } label: {
                    ZStack(alignment: .topTrailing) {
                        // Main button with pulse animation
                        ZStack {
                            // Pulse ring effect when there are unviewed achievements
                            if unviewedCount > 0 {
                                Circle()
                                    .stroke(Color.yellow.opacity(0.4), lineWidth: 3)
                                    .frame(width: 64, height: 64)
                                    .scaleEffect(isPulsing ? 1.3 : 1.0)
                                    .opacity(isPulsing ? 0 : 1)
                            }
                            
                            // Glowing background
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.yellow, Color.orange],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 64, height: 64)
                                .shadow(color: Color.yellow.opacity(0.6), radius: 12, x: 0, y: 6)
                                .scaleEffect(isPulsing && unviewedCount > 0 ? 1.05 : 1.0)
                            
                            // Trophy icon
                            Image(systemName: "trophy.fill")
                                .font(.system(size: 30, weight: .bold))
                                .foregroundColor(.white)
                                .shadow(color: Color.black.opacity(0.3), radius: 2)
                                .rotationEffect(.degrees(isPulsing && unviewedCount > 0 ? 5 : 0))
                        }
                        
                        // Badge for unviewed achievements with bounce
                        if unviewedCount > 0 {
                            ZStack {
                                Circle()
                                    .fill(Color.red)
                                    .frame(width: 24, height: 24)
                                
                                Circle()
                                    .stroke(Color.white, lineWidth: 2)
                                    .frame(width: 24, height: 24)
                                
                                Text("\(unviewedCount)")
                                    .font(.system(size: 12, weight: .black))
                                    .foregroundColor(.white)
                            }
                            .offset(x: 6, y: -6)
                            .scaleEffect(isPulsing ? 1.1 : 1.0)
                        }
                    }
                }
                .padding(.trailing, 20)
                .padding(.bottom, 100) // Stay above tab bar
                .onAppear {
                    if unviewedCount > 0 {
                        startPulseAnimation()
                    }
                }
                .onChange(of: unviewedCount) { newCount in
                    if newCount > 0 {
                        startPulseAnimation()
                    } else {
                        isPulsing = false
                    }
                }
            }
        }
        .ignoresSafeArea(.keyboard) // Don't move when keyboard appears
    }
    
    private func startPulseAnimation() {
        withAnimation(
            Animation
                .easeInOut(duration: 1.5)
                .repeatForever(autoreverses: true)
        ) {
            isPulsing = true
        }
    }
}

// MARK: - Edit Ticket View

struct EditTicketView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var ticketManager: TicketManager
    let ticket: UserTicket
    @ObservedObject var localization: LocalizationManager
    
    @State private var mainNumbers: [Int]
    @State private var powerballNumber: Int
    @State private var showError = false
    @State private var errorMessage = ""
    
    init(ticketManager: TicketManager, ticket: UserTicket, localization: LocalizationManager) {
        self.ticketManager = ticketManager
        self.ticket = ticket
        self.localization = localization
        _mainNumbers = State(initialValue: ticket.mainNumbers)
        _powerballNumber = State(initialValue: ticket.powerballNumber)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Soft background
                LinearGradient(
                    colors: [Color(.systemBackground), Color.blue.opacity(0.03)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 30) {
                        // Header
                        VStack(spacing: 8) {
                            Image(systemName: "pencil.circle.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.blue)
                            
                            Text("Edit Ticket")
                                .font(.system(size: 28, weight: .bold))
                            
                            Text("Update your Powerball numbers")
                                .font(.system(size: 16))
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 20)
                        
                        // Main Numbers Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text(localization.translate("add.mainNumbers"))
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.primary)
                            
                            VStack(spacing: 12) {
                                ForEach(0..<5) { index in
                                    HStack(spacing: 16) {
                                        Text("\(index + 1)")
                                            .font(.system(size: 20, weight: .bold))
                                            .foregroundColor(.white)
                                            .frame(width: 40, height: 40)
                                            .background(Circle().fill(Color.blue))
                                        
                                        TextField(localization.translate("add.enterNumber"), value: $mainNumbers[index], format: .number)
                                            .font(.system(size: 22, weight: .semibold))
                                            .keyboardType(.numberPad)
                                            .multilineTextAlignment(.center)
                                            .padding()
                                            .frame(height: 60)
                                            .background(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .fill(Color(.systemBackground))
                                                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(Color.blue.opacity(0.3), lineWidth: 2)
                                            )
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // Powerball Number Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text(localization.translate("add.powerballNumber"))
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.primary)
                            
                            HStack(spacing: 16) {
                                Image(systemName: "circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.red)
                                    .frame(width: 40, height: 40)
                                
                                TextField(localization.translate("add.enterPowerball"), value: $powerballNumber, format: .number)
                                    .font(.system(size: 22, weight: .semibold))
                                    .keyboardType(.numberPad)
                                    .multilineTextAlignment(.center)
                                    .padding()
                                    .frame(height: 60)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color(.systemBackground))
                                            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.red.opacity(0.3), lineWidth: 2)
                                    )
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // Update Button
                        Button {
                            updateTicket()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 22))
                                Text("Update Ticket")
                                    .font(.system(size: 20, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(
                                LinearGradient(
                                    colors: [Color.blue, Color.blue.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                            .shadow(color: Color.blue.opacity(0.3), radius: 12, x: 0, y: 6)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                    .padding(.bottom, 30)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.gray)
                    }
                }
            }
            .alert(localization.translate("add.error"), isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private func updateTicket() {
        // Validate main numbers
        let validMainNumbers = mainNumbers.filter { $0 >= 1 && $0 <= 69 }
        if validMainNumbers.count != 5 {
            errorMessage = localization.translate("add.errorMain") + " " + localization.translate("add.errorRange")
            showError = true
            return
        }
        
        // Check for duplicates
        if Set(mainNumbers).count != 5 {
            errorMessage = localization.translate("add.errorUnique")
            showError = true
            return
        }
        
        // Validate powerball
        if powerballNumber < 1 || powerballNumber > 26 {
            errorMessage = localization.translate("add.errorPowerball")
            showError = true
            return
        }
        
        // Remove old ticket and add updated one
        ticketManager.removeTicket(ticket)
        let updatedTicket = UserTicket(
            mainNumbers: mainNumbers.sorted(),
            powerballNumber: powerballNumber
        )
        ticketManager.addTicket(updatedTicket)
        
        dismiss()
    }
}

#Preview {
    ContentView()
}
