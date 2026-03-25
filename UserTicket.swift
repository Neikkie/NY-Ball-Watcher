//
//  UserTicket.swift
//  NY Powerball
//
//  Created by Shanique Beckford on 3/7/26.
//

import Foundation

/// Represents a user's Powerball ticket
struct UserTicket: Codable, Identifiable {
    let id: UUID
    let mainNumbers: [Int]
    let powerballNumber: Int
    let dateAdded: Date
    
    init(id: UUID = UUID(), mainNumbers: [Int], powerballNumber: Int, dateAdded: Date = Date()) {
        self.id = id
        self.mainNumbers = mainNumbers
        self.powerballNumber = powerballNumber
        self.dateAdded = dateAdded
    }
    
    /// Returns a formatted string of the ticket numbers
    var formattedNumbers: String {
        let mainNumbersString = mainNumbers.map { String(format: "%02d", $0) }.joined(separator: " ")
        let powerballString = String(format: "%02d", powerballNumber)
        return "\(mainNumbersString) | \(powerballString)"
    }
    
    /// Checks if this ticket matches a drawing
    func matches(drawing: PowerballDrawing) -> (mainMatches: Int, powerballMatch: Bool) {
        let mainMatches = mainNumbers.filter { drawing.mainNumbers.contains($0) }.count
        let powerballMatch = drawing.powerballNumber == powerballNumber
        return (mainMatches, powerballMatch)
    }
    
    /// Returns true if this ticket is a winner (any matches)
    func isWinner(drawing: PowerballDrawing) -> Bool {
        let result = matches(drawing: drawing)
        return result.mainMatches > 0 || result.powerballMatch
    }
}
