//
//  SimulatorModels.swift
//  EcoTrack-Swift
//
//  Created by Arthur Cavalcanti Granja on 06/09/25.
//

import Foundation
import SwiftUI

// MARK: - Environmental Impact
struct EnvironmentalImpact {
    let totalCo2: Double
    let co2FromTransport: Double
    let co2FromFood: Double
    let co2FromEnergy: Double
    let transportPercentage: Double
    let foodPercentage: Double
    let energyPercentage: Double
    let impactLevel: ImpactLevel
    let reductionSuggestions: [String]
    let comparisonMessage: String
    
    /// Equivalent in terms of tree planting needed to offset emissions
    var treesNeededToOffset: Int {
        // Average tree absorbs about 22kg of CO2 per year
        return Int(ceil(totalCo2 * 1000 / 22))
    }
    
    /// Equivalent in terms of car-free days needed to offset transport emissions
    var carFreeDaysEquivalent: Int {
        // Average car emits about 4.6 tonnes CO2 per year (365 days)
        return Int(ceil(co2FromTransport * 365 / 4.6))
    }
    
    /// Equivalent in terms of vegetarian meals to offset food emissions
    var vegetarianMealsEquivalent: Int {
        // Each meat meal avoided saves about 6.61 kg CO2
        return Int(ceil(co2FromFood * 1000 / 6.61))
    }
}

// MARK: - Impact Level
enum ImpactLevel: String, CaseIterable {
    case low = "Baixo Impacto"
    case moderate = "Impacto Moderado"
    case high = "Alto Impacto"
    case veryHigh = "Impacto Muito Alto"
    
    var color: Color {
        switch self {
        case .low:
            return .green
        case .moderate:
            return .yellow
        case .high:
            return .orange
        case .veryHigh:
            return .red
        }
    }
    
    var description: String {
        switch self {
        case .low:
            return "Excelente! Você está no caminho certo para um futuro sustentável."
        case .moderate:
            return "Bom trabalho! Algumas pequenas mudanças podem fazer grande diferença."
        case .high:
            return "Há oportunidades significativas para reduzir seu impacto ambiental."
        case .veryHigh:
            return "Considere fazer mudanças importantes em seus hábitos diários."
        }
    }
    
    var icon: String {
        switch self {
        case .low:
            return "leaf.fill"
        case .moderate:
            return "exclamationmark.triangle.fill"
        case .high:
            return "exclamationmark.circle.fill"
        case .veryHigh:
            return "xmark.circle.fill"
        }
    }
}

// MARK: - Carbon Footprint Categories
enum CarbonCategory: String, CaseIterable {
    case transport = "Transporte"
    case food = "Alimentação"
    case energy = "Energia"
    case waste = "Resíduos"
    case consumption = "Consumo"
    
    var icon: String {
        switch self {
        case .transport:
            return "car.fill"
        case .food:
            return "fork.knife"
        case .energy:
            return "bolt.fill"
        case .waste:
            return "trash.fill"
        case .consumption:
            return "bag.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .transport:
            return .blue
        case .food:
            return .orange
        case .energy:
            return .yellow
        case .waste:
            return .purple
        case .consumption:
            return .pink
        }
    }
    
    var description: String {
        switch self {
        case .transport:
            return "Emissões de veículos, transporte público e viagens"
        case .food:
            return "Produção, transporte e consumo de alimentos"
        case .energy:
            return "Eletricidade, aquecimento e refrigeração"
        case .waste:
            return "Produção de lixo e reciclagem"
        case .consumption:
            return "Compras, produtos e serviços"
        }
    }
}

// MARK: - Emission Factors
struct EmissionFactors {
    // Transport (kg CO2 per km)
    static let carGasoline = 0.21
    static let carEthanol = 0.15
    static let motorcycle = 0.11
    static let bus = 0.08
    static let train = 0.04
    static let airplane = 0.25 // per km per passenger
    
    // Food (kg CO2 per serving/kg)
    static let beef = 27.0 // per kg
    static let pork = 12.1
    static let chicken = 6.9
    static let fish = 6.1
    static let dairy = 3.2
    static let vegetables = 2.0
    static let grains = 1.4
    
    // Energy (kg CO2 per kWh or unit)
    static let electricityBrazil = 0.074 // kg CO2 per kWh (Brazil grid average)
    static let naturalGas = 0.18 // kg CO2 per kWh
    static let airConditioning = 0.85 // kg CO2 per hour of usage
    
    // Waste (kg CO2 per kg of waste)
    static let organicWaste = 0.3
    static let recyclableWaste = 0.1
    static let generalWaste = 0.5
}

// MARK: - Sustainability Tips
struct SustainabilityAction {
    let title: String
    let description: String
    let category: CarbonCategory
    let potentialSaving: Double // kg CO2 per year
    let difficulty: ActionDifficulty
    let icon: String
}

enum ActionDifficulty: String, CaseIterable {
    case easy = "Fácil"
    case medium = "Médio"
    case hard = "Difícil"
    
    var color: Color {
        switch self {
        case .easy:
            return .green
        case .medium:
            return .orange
        case .hard:
            return .red
        }
    }
    
    var icon: String {
        switch self {
        case .easy:
            return "circle.fill"
        case .medium:
            return "triangle.fill"
        case .hard:
            return "square.fill"
        }
    }
}

// MARK: - Sample Sustainability Actions
extension SustainabilityAction {
    static let sampleActions: [SustainabilityAction] = [
        SustainabilityAction(
            title: "Usar transporte público",
            description: "Substitua o carro por transporte público 2x por semana",
            category: .transport,
            potentialSaving: 500,
            difficulty: .easy,
            icon: "bus.fill"
        ),
        SustainabilityAction(
            title: "Segunda sem carne",
            description: "Evite carne vermelha às segundas-feiras",
            category: .food,
            potentialSaving: 300,
            difficulty: .easy,
            icon: "leaf.fill"
        ),
        SustainabilityAction(
            title: "Energia solar residencial",
            description: "Instale painéis solares em sua casa",
            category: .energy,
            potentialSaving: 2000,
            difficulty: .hard,
            icon: "sun.max.fill"
        ),
        SustainabilityAction(
            title: "Compostagem doméstica",
            description: "Composte restos orgânicos em casa",
            category: .waste,
            potentialSaving: 150,
            difficulty: .medium,
            icon: "leaf.arrow.circlepath"
        ),
        SustainabilityAction(
            title: "Compras conscientes",
            description: "Reduza compras desnecessárias em 30%",
            category: .consumption,
            potentialSaving: 400,
            difficulty: .medium,
            icon: "bag.badge.minus"
        )
    ]
}
