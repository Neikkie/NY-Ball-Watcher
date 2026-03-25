//
//  MegaMillionsDrawing.swift
//  NY Powerball
//
//  Created by Shanique Beckford on 3/23/26.
//

import Foundation

/// Represents a Mega Millions drawing result from the NY.gov API
struct MegaMillionsDrawing: Codable, Identifiable {
    let drawDate: String
    let winningNumbers: String
    let megaBall: String
    
    var id: String { drawDate }
    
    enum CodingKeys: String, CodingKey {
        case drawDate = "draw_date"
        case winningNumbers = "winning_numbers"
        case megaBall = "mega_ball"
    }
    
    /// Returns the drawing date as a Date object
    var date: Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS"
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.date(from: drawDate)
    }
    
    /// Returns the formatted date string for display
    var formattedDate: String {
        guard let date = date else { return drawDate }
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d, yyyy"
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter.string(from: date)
    }
    
    /// Returns an array of the winning numbers (excluding the mega ball)
    var mainNumbers: [Int] {
        let components = winningNumbers.split(separator: " ").compactMap { Int($0) }
        return components.count >= 5 ? Array(components.prefix(5)) : []
    }
    
    /// Returns the Mega Ball number
    var megaBallNumber: Int? {
        return Int(megaBall)
    }
}
