//
//  NextDrawingHelper.swift
//  NY Powerball
//
//  Created by Shanique Beckford on 3/10/26.
//

import Foundation

class NextDrawingHelper {
    /// Powerball drawings are held every Monday, Wednesday, and Saturday
    static let drawingDays: [Int] = [2, 4, 7] // Monday=2, Wednesday=4, Saturday=7
    
    /// Returns the next 3 upcoming Powerball drawing dates
    static func getNextDrawings() -> [Date] {
        var nextDrawings: [Date] = []
        let calendar = Calendar.current
        var currentDate = Date()
        
        while nextDrawings.count < 3 {
            let weekday = calendar.component(.weekday, from: currentDate)
            
            if drawingDays.contains(weekday) {
                // Check if it's today but after 10:59 PM ET (drawing time)
                let components = calendar.dateComponents([.hour], from: currentDate)
                if calendar.isDateInToday(currentDate) && (components.hour ?? 0) >= 23 {
                    // After drawing time today, skip to next day
                    currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
                    continue
                }
                
                if !calendar.isDateInToday(currentDate) || (components.hour ?? 0) < 23 {
                    nextDrawings.append(calendar.startOfDay(for: currentDate))
                }
            }
            
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        return nextDrawings
    }
    
    /// Formats a date for display in the selected language
    static func formatDrawingDate(_ date: Date, localization: LocalizationManager) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        
        switch localization.currentLanguage.code {
        case "en": formatter.locale = Locale(identifier: "en_US")
        case "es": formatter.locale = Locale(identifier: "es_ES")
        case "fr": formatter.locale = Locale(identifier: "fr_FR")
        case "zh": formatter.locale = Locale(identifier: "zh_CN")
        default: formatter.locale = Locale(identifier: "en_US")
        }
        
        return formatter.string(from: date)
    }
    
    /// Returns days until the next drawing
    static func daysUntilNextDrawing() -> Int {
        let nextDrawing = getNextDrawings().first ?? Date()
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: Date()), to: calendar.startOfDay(for: nextDrawing)).day ?? 0
        return days
    }
}
