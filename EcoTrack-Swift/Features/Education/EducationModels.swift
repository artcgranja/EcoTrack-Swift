//
//  EducationModels.swift
//  EcoTrack-Swift
//
//  Created by Arthur Cavalcanti Granja on 06/09/25.
//

import Foundation

// MARK: - Education Content Types
enum EducationContentType: String, CaseIterable {
    case article = "Artigo"
    case video = "Vídeo"
    case infographic = "Infográfico"
    case quiz = "Quiz"

    var icon: String {
        switch self {
        case .article:
            return "doc.text.fill"
        case .video:
            return "play.circle.fill"
        case .infographic:
            return "chart.bar.fill"
        case .quiz:
            return "questionmark.circle.fill"
        }
    }
}

// MARK: - Education Category
enum EducationCategory: String, CaseIterable {
    case energy = "Energia"
    case water = "Água"
    case waste = "Resíduos"
    case transport = "Transporte"
    case climate = "Clima"
    case biodiversity = "Biodiversidade"

    var icon: String {
        switch self {
        case .energy:
            return "bolt.fill"
        case .water:
            return "drop.fill"
        case .waste:
            return "trash.fill"
        case .transport:
            return "car.fill"
        case .climate:
            return "cloud.sun.fill"
        case .biodiversity:
            return "leaf.fill"
        }
    }

    var colorName: String {
        switch self {
        case .energy:
            return "yellow"
        case .water:
            return "blue"
        case .waste:
            return "green"
        case .transport:
            return "orange"
        case .climate:
            return "purple"
        case .biodiversity:
            return "green"
        }
    }
}

// MARK: - Education Content
struct EducationContent {
    let id: String
    let title: String
    let description: String
    let category: EducationCategory
    let type: EducationContentType
    let difficulty: ContentDifficulty
    let estimatedTime: Int // in minutes
    let isCompleted: Bool
    let lastUpdated: Date

    var formattedTime: String {
        if estimatedTime < 60 {
            return "\(estimatedTime)min"
        } else {
            let hours = estimatedTime / 60
            let minutes = estimatedTime % 60
            if minutes == 0 {
                return "\(hours)h"
            } else {
                return "\(hours)h \(minutes)min"
            }
        }
    }
}

// MARK: - Content Difficulty
enum ContentDifficulty: String {
    case beginner = "Iniciante"
    case intermediate = "Intermediário"
    case advanced = "Avançado"

    var colorName: String {
        switch self {
        case .beginner:
            return "green"
        case .intermediate:
            return "yellow"
        case .advanced:
            return "red"
        }
    }
}

// MARK: - Learning Progress
struct LearningProgress {
    let totalContents: Int
    let completedContents: Int
    let totalTimeSpent: Int // in minutes

    var completionPercentage: Double {
        guard totalContents > 0 else { return 0 }
        return Double(completedContents) / Double(totalContents) * 100
    }

    var formattedTimeSpent: String {
        if totalTimeSpent < 60 {
            return "\(totalTimeSpent)min"
        } else {
            let hours = totalTimeSpent / 60
            let minutes = totalTimeSpent % 60
            if minutes == 0 {
                return "\(hours)h"
            } else {
                return "\(hours)h \(minutes)min"
            }
        }
    }
}

// MARK: - Mock Data
extension EducationContent {
    static let mockContents: [EducationContent] = [
        EducationContent(
            id: "1",
            title: "Economia de Energia em Casa",
            description: "Aprenda práticas simples para reduzir o consumo de energia elétrica e economizar na conta de luz.",
            category: .energy,
            type: .article,
            difficulty: .beginner,
            estimatedTime: 15,
            isCompleted: false,
            lastUpdated: Date()
        ),
        EducationContent(
            id: "2",
            title: "Conservação da Água",
            description: "Dicas essenciais para economizar água no dia a dia e contribuir para a preservação dos recursos hídricos.",
            category: .water,
            type: .video,
            difficulty: .beginner,
            estimatedTime: 10,
            isCompleted: true,
            lastUpdated: Date().addingTimeInterval(-86400)
        ),
        EducationContent(
            id: "3",
            title: "Reciclagem Inteligente",
            description: "Entenda como funciona o processo de reciclagem e como separar corretamente os materiais recicláveis.",
            category: .waste,
            type: .infographic,
            difficulty: .intermediate,
            estimatedTime: 20,
            isCompleted: false,
            lastUpdated: Date().addingTimeInterval(-172800)
        ),
        EducationContent(
            id: "4",
            title: "Transporte Sustentável",
            description: "Alternativas ao carro particular: bicicleta, transporte público e mobilidade elétrica.",
            category: .transport,
            type: .article,
            difficulty: .intermediate,
            estimatedTime: 25,
            isCompleted: false,
            lastUpdated: Date().addingTimeInterval(-259200)
        ),
        EducationContent(
            id: "5",
            title: "Mudanças Climáticas",
            description: "Entenda os impactos das mudanças climáticas e como cada um pode contribuir para mitigá-las.",
            category: .climate,
            type: .video,
            difficulty: .advanced,
            estimatedTime: 30,
            isCompleted: false,
            lastUpdated: Date().addingTimeInterval(-345600)
        ),
        EducationContent(
            id: "6",
            title: "Biodiversidade e Ecossistemas",
            description: "A importância da biodiversidade para a manutenção da vida no planeta.",
            category: .biodiversity,
            type: .quiz,
            difficulty: .intermediate,
            estimatedTime: 15,
            isCompleted: true,
            lastUpdated: Date().addingTimeInterval(-432000)
        )
    ]
}
