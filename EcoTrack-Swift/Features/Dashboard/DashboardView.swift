//
//  DashboardView.swift
//  EcoTrack-Swift
//
//  Created by Arthur Cavalcanti Granja on 06/09/25.
//

import SwiftUI

// Import other views and models
// Note: In a SwiftUI app, these would typically be imported via module imports
// For this demo, we'll assume they are available in the same target

// Temporary type declarations for demo purposes
struct SimpleTip {
    let title: String
    let description: String
    let category: String
    let icon: String
}

class DashboardViewModel: ObservableObject {
    @Published var dailyTip: SimpleTip?

    init() {
        loadDailyTip()
    }

    private func loadDailyTip() {
        dailyTip = SimpleTip(
            title: "Use lâmpadas LED",
            description: "Substitua lâmpadas incandescentes por LED para economizar energia.",
            category: "Energia",
            icon: "bolt.fill"
        )
    }
}

struct EducationView: View {
    var body: some View {
        Text("Página de Educação - Implementada!")
            .font(.largeTitle)
            .padding()
    }
}

struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 8) {
                    Text("🌱 EcoTrack")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text("Seu companheiro para um futuro sustentável")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top)

                    // Cards de funcionalidades
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 2), spacing: 16) {
                        NavigationLink(destination: Text("Qualidade do Ar - Em desenvolvimento")) {
                            DashboardCard(
                                icon: "wind",
                                title: "Qualidade do Ar",
                                subtitle: "Verificar poluição local",
                                isComingSoon: false
                            )
                        }
                        .buttonStyle(PlainButtonStyle())

                        NavigationLink(destination: Text("Simulador - Em desenvolvimento")) {
                            DashboardCard(
                                icon: "chart.bar.fill",
                                title: "Simulador",
                                subtitle: "Calcular impacto ambiental",
                                isComingSoon: false
                            )
                        }
                        .buttonStyle(PlainButtonStyle())

                        NavigationLink(destination: EducationView()) {
                            DashboardCard(
                                icon: "book.fill",
                                title: "Educação",
                                subtitle: "Aprenda sobre sustentabilidade",
                                isComingSoon: false
                            )
                        }
                        .buttonStyle(PlainButtonStyle())

                    DashboardCard(
                        icon: "message.fill",
                        title: "Feedback",
                        subtitle: "Em breve",
                        isComingSoon: true
                    )
                }
                .padding(.horizontal)

                // Dicas rápidas
                VStack(alignment: .leading, spacing: 12) {
                    Text("💡 Dica do Dia")
                        .font(.headline)
                        .padding(.horizontal)

                    if let tip = viewModel.dailyTip {
                        TipCard(tip: tip)
                            .padding(.horizontal)
                    } else {
                        HStack {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("Carregando dica...")
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal)
                    }
                }

                // Estatísticas rápidas
                VStack(alignment: .leading, spacing: 12) {
                    Text("📊 Seu Progresso")
                        .font(.headline)
                        .padding(.horizontal)

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 2), spacing: 16) {
                        StatCard(
                            value: "0",
                            label: "Dias sustentável",
                            icon: "calendar"
                        )

                        StatCard(
                            value: "0kg",
                            label: "CO₂ economizado",
                            icon: "leaf.fill"
                        )
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.bottom)
        }
        .navigationTitle("EcoTrack")
        #if !os(macOS)
        .navigationBarTitleDisplayMode(.large)
        #endif
    }
}

struct DashboardCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let isComingSoon: Bool
    
    init(icon: String, title: String, subtitle: String, isComingSoon: Bool = false) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.isComingSoon = isComingSoon
    }

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(isComingSoon ? .secondary : .green)

            Text(title)
                .font(.headline)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .foregroundColor(isComingSoon ? .secondary : .primary)

            Text(subtitle)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(3)
        }
        .frame(minHeight: 120)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color.white.opacity(isComingSoon ? 0.5 : 0.9))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.secondary.opacity(0.3), lineWidth: isComingSoon ? 1 : 0)
        )
    }
}

struct TipCard: View {
    let tip: SimpleTip

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: tip.icon)
                    .foregroundColor(.green)
                Text(tip.category)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text("Dica Sustentável")
                    .font(.caption)
                    .foregroundColor(.orange)
            }

            Text(tip.title)
                .font(.headline)

            Text(tip.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(3)
        }
        .padding()
        .background(Color.white.opacity(0.9))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

struct StatCard: View {
    let value: String
    let label: String
    let icon: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.green)

            Text(value)
                .font(.title2)
                .fontWeight(.bold)

            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white.opacity(0.9))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

#if DEBUG
struct DashboardView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            DashboardView()
        }
        .preferredColorScheme(.light)
    }
}

struct DashboardCard_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            DashboardCard(
                icon: "wind",
                title: "Qualidade do Ar",
                subtitle: "Verificar poluição local"
            )
            
            DashboardCard(
                icon: "chart.bar.fill",
                title: "Simulador",
                subtitle: "Em breve",
                isComingSoon: true
            )
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
#endif