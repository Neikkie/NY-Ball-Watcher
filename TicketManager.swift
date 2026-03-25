//
//  TicketManager.swift
//  NY Powerball
//
//  Created by Shanique Beckford on 3/7/26.
//

import Foundation
import Combine
import UserNotifications

/// Manages user tickets and checks for winners
@MainActor
class TicketManager: ObservableObject {
    @Published var tickets: [UserTicket] = []
    
    private let ticketsKey = "saved_tickets"
    
    init() {
        loadTickets()
        requestNotificationPermission()
    }
    
    /// Loads saved tickets from UserDefaults
    func loadTickets() {
        guard let data = UserDefaults.standard.data(forKey: ticketsKey),
              let decoded = try? JSONDecoder().decode([UserTicket].self, from: data) else {
            return
        }
        tickets = decoded
    }
    
    /// Saves tickets to UserDefaults
    func saveTickets() {
        guard let encoded = try? JSONEncoder().encode(tickets) else { return }
        UserDefaults.standard.set(encoded, forKey: ticketsKey)
    }
    
    /// Adds a new ticket
    func addTicket(_ ticket: UserTicket) {
        tickets.append(ticket)
        saveTickets()
    }
    
    /// Removes a ticket
    func removeTicket(_ ticket: UserTicket) {
        tickets.removeAll { $0.id == ticket.id }
        saveTickets()
    }
    
    /// Updates an existing ticket
    func updateTicket(_ updatedTicket: UserTicket) {
        if let index = tickets.firstIndex(where: { $0.id == updatedTicket.id }) {
            tickets[index] = updatedTicket
            saveTickets()
        }
    }
    
    /// Checks all tickets against the latest drawing and sends notifications for winners
    func checkForWinners(drawing: PowerballDrawing) {
        for ticket in tickets {
            if ticket.isWinner(drawing: drawing) {
                let match = ticket.matches(drawing: drawing)
                sendWinningNotification(ticket: ticket, drawing: drawing, matches: match)
            }
        }
    }
    
    /// Requests notification permission
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error)")
            }
        }
    }
    
    /// Sends a notification for a winning ticket
    private func sendWinningNotification(ticket: UserTicket, drawing: PowerballDrawing, matches: (mainMatches: Int, powerballMatch: Bool)) {
        let content = UNMutableNotificationContent()
        content.title = "🎉 Winner!"
        
        var message = "Your ticket matched "
        if matches.mainMatches > 0 {
            message += "\(matches.mainMatches) number\(matches.mainMatches > 1 ? "s" : "")"
        }
        if matches.powerballMatch {
            if matches.mainMatches > 0 {
                message += " and the Powerball"
            } else {
                message += "the Powerball"
            }
        }
        message += "!\nDrawing: \(drawing.formattedDate)\nYour numbers: \(ticket.formattedNumbers)"
        
        content.body = message
        content.sound = .default
        
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
