//
//  SimulatorViewModel.swift
//  EcoTrack-Swift
//
//  Created by Arthur Cavalcanti Granja on 06/09/25.
//

import Foundation
import Combine

@MainActor
class SimulatorViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var inputs = SimulatorInputs()
    @Published var environmentalImpact: EnvironmentalImpact?
    @Published var isCalculating = false
    
    // MARK: - Computed Properties
    var canCalculate: Bool {
        inputs.carKmPerWeek > 0 || 
        inputs.meatMealsPerWeek > 0 || 
        inputs.airConditioningHoursPerDay > 0
    }
    
    // MARK: - Public Methods
    
    /// Calculate environmental impact based on user inputs
    func calculateImpact() {
        guard canCalculate else { return }
        
        isCalculating = true
        
        // Simulate calculation delay for better UX
        Task {
            try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
            
            let impact = performCalculation()
            
            await MainActor.run {
                self.environmentalImpact = impact
                self.isCalculating = false
            }
        }
    }
    
    /// Reset all inputs and results
    func resetCalculation() {
        inputs = SimulatorInputs()
        environmentalImpact = nil
    }
    
    // MARK: - Private Methods
    
    private func performCalculation() -> EnvironmentalImpact {
        // Carbon emission factors (kg CO2 per unit)
        let carEmissionFactor = 0.21 // kg CO2 per km (average car)
        let meatEmissionFactor = 6.61 // kg CO2 per meal with meat
        let acEmissionFactor = 0.85 // kg CO2 per hour of AC usage
        
        // Calculate annual emissions (convert weekly/daily to yearly)
        let co2FromTransport = inputs.carKmPerWeek * 52 * carEmissionFactor / 1000 // Convert to tonnes
        let co2FromFood = inputs.meatMealsPerWeek * 52 * meatEmissionFactor / 1000
        let co2FromEnergy = inputs.airConditioningHoursPerDay * 365 * acEmissionFactor / 1000
        
        let totalCo2 = co2FromTransport + co2FromFood + co2FromEnergy
        
        // Calculate percentages
        let transportPercentage = totalCo2 > 0 ? (co2FromTransport / totalCo2) * 100 : 0
        let foodPercentage = totalCo2 > 0 ? (co2FromFood / totalCo2) * 100 : 0
        let energyPercentage = totalCo2 > 0 ? (co2FromEnergy / totalCo2) * 100 : 0
        
        // Determine impact level
        let impactLevel = determineImpactLevel(totalCo2)
        
        // Generate suggestions
        let suggestions = generateSuggestions()
        
        // Create comparison message
        let comparisonMessage = createComparisonMessage(totalCo2)
        
        return EnvironmentalImpact(
            totalCo2: totalCo2,
            co2FromTransport: co2FromTransport,
            co2FromFood: co2FromFood,
            co2FromEnergy: co2FromEnergy,
            transportPercentage: transportPercentage,
            foodPercentage: foodPercentage,
            energyPercentage: energyPercentage,
            impactLevel: impactLevel,
            reductionSuggestions: suggestions,
            comparisonMessage: comparisonMessage
        )
    }
    
    private func determineImpactLevel(_ totalCo2: Double) -> ImpactLevel {
        switch totalCo2 {
        case 0..<1.5:
            return .low
        case 1.5..<3.0:
            return .moderate
        case 3.0..<5.0:
            return .high
        default:
            return .veryHigh
        }
    }
    
    private func generateSuggestions() -> [String] {
        var suggestions: [String] = []
        
        // Transport suggestions
        if inputs.carKmPerWeek > 100 {
            suggestions.append("Considere usar transporte público ou bicicleta para trajetos curtos")
            suggestions.append("Pratique carona solidária ou trabalho remoto quando possível")
        } else if inputs.carKmPerWeek > 50 {
            suggestions.append("Combine várias atividades em uma única viagem para reduzir o uso do carro")
        }
        
        // Food suggestions
        if inputs.meatMealsPerWeek > 10 {
            suggestions.append("Experimente ter 1-2 dias por semana sem carne (segunda e quarta sem carne)")
            suggestions.append("Substitua carne vermelha por frango ou peixe em algumas refeições")
        } else if inputs.meatMealsPerWeek > 5 {
            suggestions.append("Considere reduzir o tamanho das porções de carne")
        }
        
        // Energy suggestions
        if inputs.airConditioningHoursPerDay > 8 {
            suggestions.append("Ajuste o ar-condicionado para 24°C e use ventiladores para circular o ar")
            suggestions.append("Melhore o isolamento térmico da sua casa com cortinas e vedação")
        } else if inputs.airConditioningHoursPerDay > 4 {
            suggestions.append("Use o ar-condicionado apenas nos horários mais quentes do dia")
        }
        
        // General suggestions if impact is high
        if environmentalImpact?.totalCo2 ?? 0 > 3.0 {
            suggestions.append("Considere investir em energia solar para sua residência")
            suggestions.append("Plante árvores ou apoie projetos de reflorestamento")
        }
        
        // Default suggestions if none specific
        if suggestions.isEmpty {
            suggestions = [
                "Continue mantendo seus bons hábitos sustentáveis!",
                "Compartilhe dicas de sustentabilidade com amigos e família",
                "Considere compensar suas emissões através de projetos ambientais"
            ]
        }
        
        return Array(suggestions.prefix(5)) // Limit to 5 suggestions
    }
    
    private func createComparisonMessage(_ totalCo2: Double) -> String {
        let brazilianAverage = 2.3
        let worldAverage = 4.8
        
        if totalCo2 < brazilianAverage {
            return "Parabéns! Sua pegada está abaixo da média brasileira."
        } else if totalCo2 < worldAverage {
            return "Sua pegada está acima da média brasileira, mas abaixo da mundial."
        } else {
            return "Sua pegada está acima das médias brasileira e mundial. Há espaço para melhorias!"
        }
    }
}

// MARK: - Supporting Types

struct SimulatorInputs {
    var carKmPerWeek: Double = 0
    var meatMealsPerWeek: Double = 0
    var airConditioningHoursPerDay: Double = 0
}
