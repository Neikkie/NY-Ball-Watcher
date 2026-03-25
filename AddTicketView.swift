//
//  AddTicketView.swift
//  NY Powerball
//
//  Created by Shanique Beckford on 3/7/26.
//

import SwiftUI

/// View for adding a new ticket
struct AddTicketView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var ticketManager: TicketManager
    @ObservedObject var localization: LocalizationManager
    @ObservedObject var achievementManager: AchievementManager
    
    @State private var mainNumbers: [Int] = [0, 0, 0, 0, 0]
    @State private var powerballNumber: Int = 0
    @State private var showError = false
    @State private var errorMessage = ""
    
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
                            Image(systemName: "ticket.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.blue)
                            
                            Text(localization.translate("add.title"))
                                .font(.system(size: 28, weight: .bold))
                            
                            Text(localization.translate("add.subtitle"))
                                .font(.system(size: 16))
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 20)
                        
                        // Quick Pick Button
                        Button(action: generateQuickPick) {
                            HStack(spacing: 12) {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 20))
                                Text(localization.translate("add.quickPick"))
                                    .font(.system(size: 18, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(
                                LinearGradient(
                                    colors: [Color.purple, Color.purple.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                            .shadow(color: Color.purple.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .padding(.horizontal, 20)
                        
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
                        
                        // Add Button
                        Button(action: saveTicket) {
                            Text(localization.translate("add.button"))
                                .font(.system(size: 20, weight: .bold))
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
                                .shadow(color: Color.blue.opacity(0.3), radius: 10, x: 0, y: 5)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 10)
                    }
                    .padding(.bottom, 30)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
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
    
    private func generateQuickPick() {
        // Generate 5 unique random numbers between 1-69
        var numbers = Set<Int>()
        while numbers.count < 5 {
            numbers.insert(Int.random(in: 1...69))
        }
        mainNumbers = Array(numbers).sorted()
        
        // Generate random powerball between 1-26
        powerballNumber = Int.random(in: 1...26)
    }
    
    private func saveTicket() {
        // Validate main numbers
        for (index, number) in mainNumbers.enumerated() {
            if number < 1 || number > 69 {
                errorMessage = "\(localization.translate("add.errorMain")) \(index + 1) \(localization.translate("add.errorRange"))"
                showError = true
                return
            }
        }
        
        // Check for duplicates in main numbers
        if Set(mainNumbers).count != mainNumbers.count {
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
        
        let ticket = UserTicket(mainNumbers: mainNumbers, powerballNumber: powerballNumber)
        ticketManager.addTicket(ticket)
        achievementManager.recordTicketAdded()
        dismiss()
    }
}
