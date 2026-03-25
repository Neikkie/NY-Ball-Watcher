//
//  PowerballService.swift
//  NY Powerball
//
//  Created by Shanique Beckford on 3/7/26.
//

import Foundation
import Combine

/// Service to fetch Powerball drawing data from NY.gov API
@MainActor
class PowerballService: ObservableObject {
    @Published var drawings: [PowerballDrawing] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let apiURL = "https://data.ny.gov/resource/d6yy-54nr.json"
    
    /// Fetches the latest Powerball drawings
    func fetchDrawings() async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Fetch last 100 drawings for better statistics
            // Powerball draws 3 times per week, so this covers ~33 weeks of data
            guard let url = URL(string: "\(apiURL)?$order=draw_date DESC&$limit=100") else {
                throw URLError(.badURL)
            }
            
            let (data, _) = try await URLSession.shared.data(from: url)
            let decodedDrawings = try JSONDecoder().decode([PowerballDrawing].self, from: data)
            
            drawings = decodedDrawings
            print("✅ Powerball: Fetched \(decodedDrawings.count) drawings")
            isLoading = false
        } catch {
            errorMessage = "Failed to fetch drawings: \(error.localizedDescription)"
            print("❌ Powerball Error: \(error.localizedDescription)")
            isLoading = false
        }
    }
    
    /// Returns the most recent drawing
    var latestDrawing: PowerballDrawing? {
        drawings.first
    }
    
    /// Returns the previous drawing (second most recent)
    var previousDrawing: PowerballDrawing? {
        drawings.count > 1 ? drawings[1] : nil
    }
}
