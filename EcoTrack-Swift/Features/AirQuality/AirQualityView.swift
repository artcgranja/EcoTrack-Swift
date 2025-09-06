//
//  AirQualityView.swift
//  EcoTrack-Swift
//
//  Created by Arthur Cavalcanti Granja on 06/09/25.
//

import SwiftUI
import CoreLocation

struct AirQualityView: View {
    @StateObject private var viewModel = AirQualityViewModel()
    @State private var showingLocationPermission = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("🌬️ Qualidade do Ar")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Monitore a poluição em sua região")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top)
                    
                    // Location Section
                    VStack(spacing: 16) {
                        HStack {
                            Image(systemName: "location")
                                .foregroundColor(.green)
                            Text("Localização")
                                .font(.headline)
                            Spacer()
                        }
                        
                        if viewModel.isLoadingLocation {
                            HStack {
                                ProgressView()
                                    .scaleEffect(0.8)
                                Text("Obtendo localização...")
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        } else if let location = viewModel.currentLocation {
                            LocationCard(location: location)
                        } else {
                            LocationPermissionCard {
                                viewModel.requestLocationPermission()
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // Air Quality Data
                    if let airQuality = viewModel.airQualityData {
                        AirQualityDataView(data: airQuality)
                            .padding(.horizontal)
                    } else if viewModel.isLoadingAirQuality {
                        VStack {
                            ProgressView()
                            Text("Consultando qualidade do ar...")
                                .foregroundColor(.secondary)
                                .padding(.top, 8)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                    }
                    
                    // Refresh Button
                    if viewModel.currentLocation != nil {
                        Button(action: {
                            viewModel.refreshAirQuality()
                        }) {
                            HStack {
                                Image(systemName: "arrow.clockwise")
                                Text("Atualizar Dados")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                            .font(.headline)
                        }
                        .disabled(viewModel.isLoadingAirQuality)
                        .padding(.horizontal)
                    }
                    
                    // Info Section
                    InfoSection()
                        .padding(.horizontal)
                    
                    Spacer()
                }
                .padding(.bottom)
            }
            .navigationTitle("Qualidade do Ar")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Erro", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK") {
                    viewModel.clearError()
                }
            } message: {
                if let error = viewModel.errorMessage {
                    Text(error)
                }
            }
        }
    }
}

struct LocationCard: View {
    let location: LocationInfo
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "location.fill")
                    .foregroundColor(.green)
                Text("Localização Atual")
                    .font(.headline)
                Spacer()
            }
            
            Text(location.displayName)
                .font(.title3)
                .fontWeight(.medium)
            
            Text("Lat: \(String(format: "%.4f", location.latitude)), Lon: \(String(format: "%.4f", location.longitude))")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.white.opacity(0.9))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

struct LocationPermissionCard: View {
    let action: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "location.slash")
                .font(.system(size: 40))
                .foregroundColor(.orange)
            
            Text("Localização Necessária")
                .font(.headline)
            
            Text("Para mostrar a qualidade do ar da sua região, precisamos acessar sua localização.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Permitir Localização", action: action)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color.green)
                .foregroundColor(.white)
                .cornerRadius(8)
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.orange.opacity(0.3), lineWidth: 1)
        )
    }
}

struct AirQualityDataView: View {
    let data: AirQualityData
    
    var body: some View {
        VStack(spacing: 20) {
            // Main AQI Card
            VStack(spacing: 12) {
                Text("Índice de Qualidade do Ar")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                Text("\(data.aqi)")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(data.qualityLevel.color)
                
                Text(data.qualityLevel.description)
                    .font(.title2)
                    .fontWeight(.medium)
                    .foregroundColor(data.qualityLevel.color)
                
                Text(data.qualityLevel.healthAdvice)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding()
            .background(data.qualityLevel.color.opacity(0.1))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(data.qualityLevel.color.opacity(0.3), lineWidth: 2)
            )
            
            // Pollutants Grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                if let pm25 = data.pm25 {
                    PollutantCard(name: "PM2.5", value: pm25, unit: "μg/m³", icon: "smoke")
                }
                
                if let pm10 = data.pm10 {
                    PollutantCard(name: "PM10", value: pm10, unit: "μg/m³", icon: "smoke.fill")
                }
                
                if let no2 = data.no2 {
                    PollutantCard(name: "NO₂", value: no2, unit: "μg/m³", icon: "car")
                }
                
                if let o3 = data.o3 {
                    PollutantCard(name: "O₃", value: o3, unit: "μg/m³", icon: "sun.max")
                }
            }
            
            // Last Updated
            Text("Última atualização: \(data.lastUpdated, formatter: DateFormatter.airQualityFormatter)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

struct PollutantCard: View {
    let name: String
    let value: Double
    let unit: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.green)
            
            Text(name)
                .font(.headline)
                .fontWeight(.medium)
            
            Text("\(String(format: "%.1f", value))")
                .font(.title3)
                .fontWeight(.semibold)
            
            Text(unit)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.white.opacity(0.9))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

struct InfoSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("ℹ️ Sobre a Qualidade do Ar")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 12) {
                InfoRow(
                    level: "Boa (0-50)",
                    color: .green,
                    description: "Qualidade do ar satisfatória para a maioria das pessoas."
                )
                
                InfoRow(
                    level: "Moderada (51-100)",
                    color: .yellow,
                    description: "Aceitável para a maioria, mas sensíveis podem ter sintomas leves."
                )
                
                InfoRow(
                    level: "Ruim para Sensíveis (101-150)",
                    color: .orange,
                    description: "Grupos sensíveis podem ter problemas de saúde."
                )
                
                InfoRow(
                    level: "Ruim (151-200)",
                    color: .red,
                    description: "Todos podem começar a ter problemas de saúde."
                )
                
                InfoRow(
                    level: "Muito Ruim (201-300)",
                    color: .purple,
                    description: "Alerta de saúde: todos podem ter efeitos sérios."
                )
            }
        }
        .padding()
        .background(Color.white.opacity(0.9))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

struct InfoRow: View {
    let level: String
    let color: Color
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(color)
                .frame(width: 12, height: 12)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(level)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}

extension DateFormatter {
    static let airQualityFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter
    }()
}

#if DEBUG
struct AirQualityView_Previews: PreviewProvider {
    static var previews: some View {
        AirQualityView()
    }
}
#endif
