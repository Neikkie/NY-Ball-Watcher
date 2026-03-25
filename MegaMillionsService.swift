//
//  MegaMillionsService.swift
//  NY Powerball
//
//  Created by Shanique Beckford on 3/23/26.
//

import Foundation
import Combine

@MainActor
class MegaMillionsService: ObservableObject {
    @Published var drawings: [MegaMillionsDrawing] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let apiURL = "https://data.ny.gov/resource/5xaw-6ayf.json"
    
    var latestDrawing: MegaMillionsDrawing? {
        return drawings.first
    }
    
    init() {
        // Fetch drawings on initialization
        Task {
            await fetchDrawings()
        }
    }
    
    func fetchDrawings() async {
        isLoading = true
        errorMessage = nil
        
        // Fetch last 100 drawings for better statistics, sorted by date descending
        guard let url = URL(string: "\(apiURL)?$order=draw_date DESC&$limit=100") else {
            errorMessage = "Invalid URL"
            isLoading = false
            return
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoder = JSONDecoder()
            let fetchedDrawings = try decoder.decode([MegaMillionsDrawing].self, from: data)
            self.drawings = fetchedDrawings
            print("✅ Mega Millions: Fetched \(fetchedDrawings.count) drawings")
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Mega Millions Error: \(error.localizedDescription)")
        }
        
        isLoading = false
    }
}
