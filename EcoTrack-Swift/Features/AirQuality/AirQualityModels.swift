//
//  AirQualityModels.swift
//  EcoTrack-Swift
//
//  Created by Arthur Cavalcanti Granja on 06/09/25.
//

import Foundation
import SwiftUI

// MARK: - Location Info
struct LocationInfo {
    let latitude: Double
    let longitude: Double
    let displayName: String
}

// MARK: - Air Quality Data
struct AirQualityData {
    let aqi: Int
    let pm25: Double?
    let pm10: Double?
    let no2: Double?
    let o3: Double?
    let lastUpdated: Date
    
    var qualityLevel: AirQualityLevel {
        switch aqi {
        case 0...50:
            return .good
        case 51...100:
            return .moderate
        case 101...150:
            return .unhealthyForSensitive
        case 151...200:
            return .unhealthy
        case 201...300:
            return .veryUnhealthy
        default:
            return .hazardous
        }
    }
}

// MARK: - Air Quality Level
enum AirQualityLevel: String, CaseIterable {
    case good = "Boa"
    case moderate = "Moderada"
    case unhealthyForSensitive = "Ruim para Sensíveis"
    case unhealthy = "Ruim"
    case veryUnhealthy = "Muito Ruim"
    case hazardous = "Perigosa"
    
    var color: Color {
        switch self {
        case .good:
            return .green
        case .moderate:
            return .yellow
        case .unhealthyForSensitive:
            return .orange
        case .unhealthy:
            return .red
        case .veryUnhealthy:
            return .purple
        case .hazardous:
            return .black
        }
    }
    
    var description: String {
        return self.rawValue
    }
    
    var healthAdvice: String {
        switch self {
        case .good:
            return "Qualidade do ar ideal para atividades ao ar livre."
        case .moderate:
            return "Qualidade do ar aceitável para a maioria das pessoas."
        case .unhealthyForSensitive:
            return "Pessoas sensíveis devem considerar reduzir atividades prolongadas ao ar livre."
        case .unhealthy:
            return "Todos devem evitar atividades prolongadas ao ar livre."
        case .veryUnhealthy:
            return "Todos devem evitar atividades ao ar livre."
        case .hazardous:
            return "Emergência de saúde! Permaneça em ambientes fechados."
        }
    }
}

// MARK: - Air Quality Service
class AirQualityService {
    private let baseURL = "https://api.openaq.org/v2"
    
    /// Fetch air quality data for given coordinates
    func fetchAirQuality(latitude: Double, longitude: Double) async throws -> AirQualityData {
        // For demonstration, we'll create mock data
        // In a real app, you would make an actual API call here
        
        let urlString = "\(baseURL)/latest?coordinates=\(latitude),\(longitude)&radius=25000&limit=1"
        
        guard let url = URL(string: urlString) else {
            throw AirQualityError.invalidURL
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            return try parseAirQualityResponse(data)
        } catch {
            // Return mock data if API fails
            throw error
        }
    }
    
    private func parseAirQualityResponse(_ data: Data) throws -> AirQualityData {
        // Parse the API response here
        // For now, returning mock data
        let aqi = Int.random(in: 25...150)
        
        return AirQualityData(
            aqi: aqi,
            pm25: Double.random(in: 10...80),
            pm10: Double.random(in: 15...120),
            no2: Double.random(in: 20...60),
            o3: Double.random(in: 50...120),
            lastUpdated: Date()
        )
    }
}

// MARK: - Air Quality Error
enum AirQualityError: LocalizedError {
    case invalidURL
    case noData
    case parseError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "URL inválida"
        case .noData:
            return "Nenhum dado encontrado"
        case .parseError:
            return "Erro ao processar dados"
        }
    }
}
