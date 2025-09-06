//
//  SimulatorView.swift
//  EcoTrack-Swift
//
//  Created by Arthur Cavalcanti Granja on 06/09/25.
//

import SwiftUI

struct SimulatorView: View {
    @StateObject private var viewModel = SimulatorViewModel()
    @FocusState private var focusedField: InputField?
    
    enum InputField {
        case transport, food, energy, waste
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("🧮 Simulador de Impacto")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Calcule sua pegada de carbono anual")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top)
                    
                    // Input Form
                    VStack(spacing: 20) {
                        Text("📊 Seus Hábitos")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        // Transport Section
                        InputSection(
                            title: "🚗 Transporte",
                            inputs: [
                                InputFieldData(
                                    title: "Km rodados por semana (carro)",
                                    value: $viewModel.inputs.carKmPerWeek,
                                    unit: "km",
                                    icon: "car.fill",
                                    focused: focusedField == .transport
                                )
                            ]
                        )
                        
                        // Food Section
                        InputSection(
                            title: "🍽️ Alimentação",
                            inputs: [
                                InputFieldData(
                                    title: "Refeições com carne por semana",
                                    value: $viewModel.inputs.meatMealsPerWeek,
                                    unit: "refeições",
                                    icon: "fork.knife",
                                    isInteger: true,
                                    focused: focusedField == .food
                                )
                            ]
                        )
                        
                        // Energy Section
                        InputSection(
                            title: "⚡ Energia",
                            inputs: [
                                InputFieldData(
                                    title: "Horas de ar-condicionado por dia",
                                    value: $viewModel.inputs.airConditioningHoursPerDay,
                                    unit: "horas",
                                    icon: "snowflake",
                                    focused: focusedField == .energy
                                )
                            ]
                        )
                        
                        // Calculate Button
                        Button(action: {
                            hideKeyboard()
                            viewModel.calculateImpact()
                        }) {
                            HStack {
                                if viewModel.isCalculating {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                        .foregroundColor(.white)
                                }
                                Text(viewModel.isCalculating ? "Calculando..." : "Calcular Impacto")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(viewModel.canCalculate ? Color.green : Color.gray)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                            .font(.headline)
                        }
                        .disabled(!viewModel.canCalculate || viewModel.isCalculating)
                    }
                    .padding(.horizontal)
                    
                    // Results
                    if let impact = viewModel.environmentalImpact {
                        ImpactResultsView(impact: impact)
                            .padding(.horizontal)
                            .transition(.opacity.combined(with: .scale))
                    }
                    
                    Spacer()
                }
                .padding(.bottom)
            }
            .navigationTitle("Simulador")
            .navigationBarTitleDisplayMode(.inline)
            .onTapGesture {
                hideKeyboard()
            }
        }
    }
    
    private func hideKeyboard() {
        focusedField = nil
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

struct InputSection: View {
    let title: String
    let inputs: [InputFieldData]
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
                Spacer()
            }
            
            ForEach(inputs.indices, id: \.self) { index in
                SimulatorInputField(data: inputs[index])
            }
        }
        .padding()
        .background(Color.white.opacity(0.9))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

struct InputFieldData {
    let title: String
    let value: Binding<Double>
    let unit: String
    let icon: String
    var isInteger: Bool = false
    var focused: Bool = false
}

struct SimulatorInputField: View {
    let data: InputFieldData
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: data.icon)
                    .foregroundColor(.green)
                    .frame(width: 20)
                
                Text(data.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            
            HStack {
                TextField(
                    data.isInteger ? "0" : "0.0",
                    value: data.value,
                    format: data.isInteger ? .number.precision(.fractionLength(0)) : .number.precision(.fractionLength(1))
                )
                .keyboardType(data.isInteger ? .numberPad : .decimalPad)
                .textFieldStyle(.roundedBorder)
                .multilineTextAlignment(.trailing)
                
                Text(data.unit)
                    .foregroundColor(.secondary)
                    .font(.subheadline)
                    .frame(width: 80, alignment: .leading)
            }
        }
        .padding(.vertical, 4)
    }
}

struct ImpactResultsView: View {
    let impact: EnvironmentalImpact
    
    var body: some View {
        VStack(spacing: 20) {
            // Main Result Card
            VStack(spacing: 12) {
                Text("🌍 Sua Pegada de Carbono Anual")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                
                Text("\(String(format: "%.1f", impact.totalCo2))")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(impact.impactLevel.color)
                
                Text("toneladas de CO₂")
                    .font(.title3)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                
                Text(impact.impactLevel.description)
                    .font(.subheadline)
                    .foregroundColor(impact.impactLevel.color)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding()
            .background(impact.impactLevel.color.opacity(0.1))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(impact.impactLevel.color.opacity(0.3), lineWidth: 2)
            )
            
            // Breakdown by Category
            VStack(spacing: 16) {
                Text("📊 Detalhamento por Categoria")
                    .font(.headline)
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                    CategoryImpactCard(
                        title: "Transporte",
                        value: impact.co2FromTransport,
                        icon: "car.fill",
                        color: .blue,
                        percentage: impact.transportPercentage
                    )
                    
                    CategoryImpactCard(
                        title: "Alimentação",
                        value: impact.co2FromFood,
                        icon: "fork.knife",
                        color: .orange,
                        percentage: impact.foodPercentage
                    )
                    
                    CategoryImpactCard(
                        title: "Energia",
                        value: impact.co2FromEnergy,
                        icon: "bolt.fill",
                        color: .yellow,
                        percentage: impact.energyPercentage
                    )
                    
                    CategoryImpactCard(
                        title: "Total",
                        value: impact.totalCo2,
                        icon: "globe",
                        color: .green,
                        percentage: 100
                    )
                }
            }
            
            // Comparison
            ComparisonView(impact: impact)
            
            // Suggestions
            SuggestionsView(suggestions: impact.reductionSuggestions)
        }
    }
}

struct CategoryImpactCard: View {
    let title: String
    let value: Double
    let icon: String
    let color: Color
    let percentage: Double
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
            
            Text("\(String(format: "%.1f", value)) t")
                .font(.headline)
                .fontWeight(.semibold)
            
            Text("\(String(format: "%.0f", percentage))%")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.white.opacity(0.9))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

struct ComparisonView: View {
    let impact: EnvironmentalImpact
    
    var body: some View {
        VStack(spacing: 12) {
            Text("📈 Comparação")
                .font(.headline)
            
            VStack(spacing: 8) {
                HStack {
                    Text("Média brasileira:")
                    Spacer()
                    Text("2.3 t CO₂/ano")
                        .fontWeight(.medium)
                }
                
                HStack {
                    Text("Média mundial:")
                    Spacer()
                    Text("4.8 t CO₂/ano")
                        .fontWeight(.medium)
                }
                
                Divider()
                
                HStack {
                    Text("Seu impacto:")
                    Spacer()
                    Text("\(String(format: "%.1f", impact.totalCo2)) t CO₂/ano")
                        .fontWeight(.bold)
                        .foregroundColor(impact.impactLevel.color)
                }
            }
            .font(.subheadline)
            
            Text(impact.comparisonMessage)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(Color.white.opacity(0.9))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

struct SuggestionsView: View {
    let suggestions: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("💡 Sugestões para Reduzir")
                .font(.headline)
            
            ForEach(Array(suggestions.enumerated()), id: \.offset) { index, suggestion in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(index + 1)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(width: 20, height: 20)
                        .background(Color.green)
                        .clipShape(Circle())
                    
                    Text(suggestion)
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding()
        .background(Color.green.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.green.opacity(0.3), lineWidth: 1)
        )
    }
}

#if DEBUG
struct SimulatorView_Previews: PreviewProvider {
    static var previews: some View {
        SimulatorView()
    }
}
#endif
