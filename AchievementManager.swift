//
//  AchievementManager.swift
//  NY Powerball
//
//  Created by Shanique Beckford on 3/11/26.
//

import Foundation
import Combine

class AchievementManager: ObservableObject {
    @Published var unlockedAchievements: Set<String> = []
    @Published var newAchievement: Achievement?
    @Published var viewedAchievements: Set<String> = []
    
    // Statistics
    @Published var ticketsAdded: Int = 0
    @Published var drawingsChecked: Int = 0
    @Published var daysActive: Int = 0
    
    init() {
        loadProgress()
    }
    
    func loadProgress() {
        if let data = UserDefaults.standard.data(forKey: "unlockedAchievements"),
           let decoded = try? JSONDecoder().decode(Set<String>.self, from: data) {
            unlockedAchievements = decoded
        }
        
        if let data = UserDefaults.standard.data(forKey: "viewedAchievements"),
           let decoded = try? JSONDecoder().decode(Set<String>.self, from: data) {
            viewedAchievements = decoded
        }
        
        ticketsAdded = UserDefaults.standard.integer(forKey: "ticketsAdded")
        drawingsChecked = UserDefaults.standard.integer(forKey: "drawingsChecked")
        daysActive = UserDefaults.standard.integer(forKey: "daysActive")
    }
    
    func saveProgress() {
        if let encoded = try? JSONEncoder().encode(unlockedAchievements) {
            UserDefaults.standard.set(encoded, forKey: "unlockedAchievements")
        }
        if let encoded = try? JSONEncoder().encode(viewedAchievements) {
            UserDefaults.standard.set(encoded, forKey: "viewedAchievements")
        }
        UserDefaults.standard.set(ticketsAdded, forKey: "ticketsAdded")
        UserDefaults.standard.set(drawingsChecked, forKey: "drawingsChecked")
        UserDefaults.standard.set(daysActive, forKey: "daysActive")
    }
    
    func checkAchievements() {
        for achievement in Achievement.allAchievements {
            if !unlockedAchievements.contains(achievement.id) && achievement.isUnlocked(manager: self) {
                unlockAchievement(achievement)
            }
        }
    }
    
    func unlockAchievement(_ achievement: Achievement) {
        unlockedAchievements.insert(achievement.id)
        newAchievement = achievement
        saveProgress()
    }
    
    func recordTicketAdded() {
        ticketsAdded += 1
        saveProgress()
        checkAchievements()
    }
    
    func recordDrawingChecked() {
        drawingsChecked += 1
        saveProgress()
        checkAchievements()
    }
    
    func recordDailyVisit() {
        let lastVisit = UserDefaults.standard.object(forKey: "lastVisitDate") as? Date ?? Date.distantPast
        let today = Calendar.current.startOfDay(for: Date())
        let lastVisitDay = Calendar.current.startOfDay(for: lastVisit)
        
        if today > lastVisitDay {
            daysActive += 1
            UserDefaults.standard.set(Date(), forKey: "lastVisitDate")
            saveProgress()
            checkAchievements()
        }
    }
    
    func markAchievementsAsViewed() {
        viewedAchievements = unlockedAchievements
        saveProgress()
    }
    
    func getUnviewedAchievementsCount() -> Int {
        return unlockedAchievements.subtracting(viewedAchievements).count
    }
}

struct Achievement: Identifiable, Codable {
    let id: String
    let titleKey: String
    let descriptionKey: String
    let icon: String
    let color: String
    let requirement: (AchievementManager) -> Bool
    
    enum CodingKeys: String, CodingKey {
        case id, titleKey, descriptionKey, icon, color
    }
    
    init(id: String, titleKey: String, descriptionKey: String, icon: String, color: String, requirement: @escaping (AchievementManager) -> Bool) {
        self.id = id
        self.titleKey = titleKey
        self.descriptionKey = descriptionKey
        self.icon = icon
        self.color = color
        self.requirement = requirement
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        titleKey = try container.decode(String.self, forKey: .titleKey)
        descriptionKey = try container.decode(String.self, forKey: .descriptionKey)
        icon = try container.decode(String.self, forKey: .icon)
        color = try container.decode(String.self, forKey: .color)
        requirement = { _ in false }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(titleKey, forKey: .titleKey)
        try container.encode(descriptionKey, forKey: .descriptionKey)
        try container.encode(icon, forKey: .icon)
        try container.encode(color, forKey: .color)
    }
    
    func isUnlocked(manager: AchievementManager) -> Bool {
        return requirement(manager)
    }
    
    static let allAchievements: [Achievement] = [
        Achievement(
            id: "first_ticket",
            titleKey: "achievement.firstTicket",
            descriptionKey: "achievement.firstTicketDesc",
            icon: "ticket.fill",
            color: "blue"
        ) { $0.ticketsAdded >= 1 },
        
        Achievement(
            id: "ticket_collector",
            titleKey: "achievement.ticketCollector",
            descriptionKey: "achievement.ticketCollectorDesc",
            icon: "sparkles",
            color: "purple"
        ) { $0.ticketsAdded >= 5 },
        
        Achievement(
            id: "ticket_master",
            titleKey: "achievement.ticketMaster",
            descriptionKey: "achievement.ticketMasterDesc",
            icon: "star.fill",
            color: "orange"
        ) { $0.ticketsAdded >= 10 },
        
        Achievement(
            id: "first_check",
            titleKey: "achievement.firstCheck",
            descriptionKey: "achievement.firstCheckDesc",
            icon: "eye.fill",
            color: "green"
        ) { $0.drawingsChecked >= 1 },
        
        Achievement(
            id: "regular_checker",
            titleKey: "achievement.regularChecker",
            descriptionKey: "achievement.regularCheckerDesc",
            icon: "checkmark.circle.fill",
            color: "teal"
        ) { $0.drawingsChecked >= 10 },
        
        Achievement(
            id: "dedicated",
            titleKey: "achievement.dedicated",
            descriptionKey: "achievement.dedicatedDesc",
            icon: "calendar.badge.clock",
            color: "red"
        ) { $0.daysActive >= 7 },
        
        Achievement(
            id: "loyal",
            titleKey: "achievement.loyal",
            descriptionKey: "achievement.loyalDesc",
            icon: "heart.fill",
            color: "pink"
        ) { $0.daysActive >= 30 }
    ]
}
