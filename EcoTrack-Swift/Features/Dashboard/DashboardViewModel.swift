//
//  DashboardViewModel.swift
//  EcoTrack-Swift
//
//  Created by Arthur Cavalcanti Granja on 06/09/25.
//

import Foundation

/// ViewModel responsible for managing dashboard data and daily tips
class DashboardViewModel: ObservableObject {
    @Published var dailyTip: SimpleTip?
    @Published var isLoading = false

    init() {
        loadDailyTip()
    }

    /// Load a random daily tip
    private func loadDailyTip() {
        isLoading = true

        // Simulate async loading with mock data
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else { return }

            // Create a simple tip for the dashboard
            self.dailyTip = SimpleTip(
                title: "Use lâmpadas LED",
                description: "Substitua lâmpadas incandescentes por LED para economizar até 80% de energia elétrica e reduzir sua pegada de carbono.",
                category: "Energia",
                icon: "bolt.fill"
            )
            self.isLoading = false
        }
    }

    /// Refresh the daily tip
    func refreshTip() {
        loadDailyTip()
    }
    
    /// Get a random tip from available tips
    private func getRandomTip() -> SimpleTip? {
        let mockTips = [
            SimpleTip(
                title: "Use lâmpadas LED",
                description: "Substitua lâmpadas incandescentes por LED para economizar energia.",
                category: "Energia",
                icon: "bolt.fill"
            ),
            SimpleTip(
                title: "Reduza o uso de plástico",
                description: "Prefira produtos reutilizáveis e evite embalagens plásticas.",
                category: "Resíduos",
                icon: "trash.fill"
            ),
            SimpleTip(
                title: "Economize água",
                description: "Feche a torneira ao escovar os dentes e tome banhos mais curtos.",
                category: "Água",
                icon: "drop.fill"
            )
        ]
        
        return mockTips.randomElement()
    }
}
