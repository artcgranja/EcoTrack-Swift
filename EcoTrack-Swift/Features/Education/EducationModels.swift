//
//  EducationModels.swift
//  EcoTrack-Swift
//
//  Created by Arthur Cavalcanti Granja on 06/09/25.
//

import Foundation

/// Educational tip model with detailed information
struct EducationTip: Identifiable, Codable {
    let id: Int
    let title: String
    let description: String
    let category: String
    let impact: String
    let difficulty: String
    let tags: [String]
    
    /// Get the icon for the category
    var categoryIcon: String {
        switch category.lowercased() {
        case "energy":
            return "bolt.fill"
        case "water":
            return "drop.fill"
        case "transport":
            return "car.fill"
        case "waste":
            return "trash.fill"
        case "food":
            return "fork.knife"
        default:
            return "leaf.fill"
        }
    }
    
    /// Get the color for the impact level
    var impactColor: String {
        switch impact.lowercased() {
        case "high":
            return "green"
        case "medium":
            return "orange"
        case "low":
            return "blue"
        default:
            return "gray"
        }
    }
    
    /// Get the difficulty level display text
    var difficultyText: String {
        switch difficulty.lowercased() {
        case "easy":
            return "Fácil"
        case "medium":
            return "Médio"
        case "hard":
            return "Difícil"
        default:
            return "Médio"
        }
    }
    
    /// Get the category display text
    var categoryText: String {
        switch category.lowercased() {
        case "energy":
            return "Energia"
        case "water":
            return "Água"
        case "transport":
            return "Transporte"
        case "waste":
            return "Resíduos"
        case "food":
            return "Alimentação"
        default:
            return "Geral"
        }
    }
    
    /// Get the impact level display text
    var impactText: String {
        switch impact.lowercased() {
        case "high":
            return "Alto Impacto"
        case "medium":
            return "Médio Impacto"
        case "low":
            return "Baixo Impacto"
        default:
            return "Impacto Variável"
        }
    }
}

/// Educational article model
struct EducationArticle: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let content: String
    let category: String
    let readingTime: Int // in minutes
    let imageIcon: String
    let tags: [String]
    
    /// Get the icon for the category
    var categoryIcon: String {
        switch category.lowercased() {
        case "sustainability":
            return "leaf.fill"
        case "climate":
            return "globe"
        case "technology":
            return "cpu"
        case "lifestyle":
            return "house.fill"
        default:
            return "book.fill"
        }
    }
}

/// Category filter for educational content
enum EducationCategory: String, CaseIterable {
    case all = "all"
    case energy = "energy"
    case water = "water"
    case transport = "transport"
    case waste = "waste"
    case food = "food"
    case general = "general"
    
    var displayName: String {
        switch self {
        case .all:
            return "Todas"
        case .energy:
            return "Energia"
        case .water:
            return "Água"
        case .transport:
            return "Transporte"
        case .waste:
            return "Resíduos"
        case .food:
            return "Alimentação"
        case .general:
            return "Geral"
        }
    }
    
    var icon: String {
        switch self {
        case .all:
            return "list.bullet"
        case .energy:
            return "bolt.fill"
        case .water:
            return "drop.fill"
        case .transport:
            return "car.fill"
        case .waste:
            return "trash.fill"
        case .food:
            return "fork.knife"
        case .general:
            return "leaf.fill"
        }
    }
}
