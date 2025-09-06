//
//  EducationViewModel.swift
//  EcoTrack-Swift
//
//  Created by Arthur Cavalcanti Granja on 06/09/25.
//

import Foundation
import Combine

/// ViewModel responsible for managing educational content and tips
@MainActor
class EducationViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var tips: [EducationTip] = []
    @Published var articles: [EducationArticle] = []
    @Published var filteredTips: [EducationTip] = []
    @Published var selectedCategory: EducationCategory = .all
    @Published var isLoading = false
    @Published var searchText = ""
    
    // MARK: - Private Properties
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    init() {
        setupSearchAndFilter()
        loadEducationalContent()
    }
    
    // MARK: - Public Methods
    
    /// Load educational content from resources
    func loadEducationalContent() {
        isLoading = true
        
        // Simulate loading delay for better UX
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.loadTipsFromJSON()
            self?.loadMockArticles()
            self?.isLoading = false
        }
    }
    
    /// Filter tips by category
    func filterByCategory(_ category: EducationCategory) {
        selectedCategory = category
        applyFilters()
    }
    
    /// Search tips by text
    func searchTips(_ text: String) {
        searchText = text
        applyFilters()
    }
    
    /// Clear all filters
    func clearFilters() {
        selectedCategory = .all
        searchText = ""
        applyFilters()
    }
    
    /// Get tip by ID
    func getTip(by id: Int) -> EducationTip? {
        return tips.first { $0.id == id }
    }
    
    /// Get random tip for quick display
    func getRandomTip() -> EducationTip? {
        return tips.randomElement()
    }
    
    // MARK: - Private Methods
    
    private func setupSearchAndFilter() {
        // Combine search text and category changes to filter tips
        Publishers.CombineLatest($searchText, $selectedCategory)
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] _, _ in
                self?.applyFilters()
            }
            .store(in: &cancellables)
    }
    
    private func applyFilters() {
        var filtered = tips
        
        // Filter by category
        if selectedCategory != .all {
            filtered = filtered.filter { $0.category == selectedCategory.rawValue }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            filtered = filtered.filter { tip in
                tip.title.localizedCaseInsensitiveContains(searchText) ||
                tip.description.localizedCaseInsensitiveContains(searchText) ||
                tip.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }
            }
        }
        
        filteredTips = filtered
    }
    
    private func loadTipsFromJSON() {
        guard let url = Bundle.main.url(forResource: "sustainability_tips", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            // Fallback to mock data if JSON file is not found
            loadMockTips()
            return
        }
        
        do {
            let decoder = JSONDecoder()
            tips = try decoder.decode([EducationTip].self, from: data)
            applyFilters()
        } catch {
            print("Error decoding tips: \(error)")
            loadMockTips()
        }
    }
    
    private func loadMockTips() {
        tips = [
            EducationTip(
                id: 1,
                title: "Use lâmpadas LED",
                description: "Substitua lâmpadas incandescentes por LED. Economiza até 80% de energia e dura 25 vezes mais.",
                category: "energy",
                impact: "high",
                difficulty: "easy",
                tags: ["energia", "casa", "economia"]
            ),
            EducationTip(
                id: 2,
                title: "Reduza o uso de ar-condicionado",
                description: "Mantenha temperaturas entre 23-25°C e use ventiladores. Cada grau abaixo aumenta consumo em 10%.",
                category: "energy",
                impact: "high",
                difficulty: "medium",
                tags: ["energia", "ar-condicionado", "consumo"]
            ),
            EducationTip(
                id: 3,
                title: "Feche a torneira enquanto escova os dentes",
                description: "Economiza até 12 litros de água por minuto. Pequenas ações fazem grande diferença.",
                category: "water",
                impact: "medium",
                difficulty: "easy",
                tags: ["água", "banheiro", "hábito"]
            ),
            EducationTip(
                id: 4,
                title: "Use transporte público ou bicicleta",
                description: "Reduza emissões de CO2 optando por transporte sustentável ao invés de carro particular.",
                category: "transport",
                impact: "high",
                difficulty: "medium",
                tags: ["transporte", "co2", "mobilidade"]
            ),
            EducationTip(
                id: 5,
                title: "Separe o lixo reciclável",
                description: "Recicle papel, plástico, vidro e metal. Contribua para reduzir o volume de lixo nos aterros.",
                category: "waste",
                impact: "high",
                difficulty: "easy",
                tags: ["reciclagem", "lixo", "meio-ambiente"]
            )
        ]
        applyFilters()
    }
    
    private func loadMockArticles() {
        articles = [
            EducationArticle(
                id: "climate-change-basics",
                title: "Mudanças Climáticas: O Básico",
                subtitle: "Entenda os fundamentos das mudanças climáticas e como elas afetam nosso planeta",
                content: "As mudanças climáticas referem-se a alterações de longo prazo nos padrões climáticos globais...",
                category: "climate",
                readingTime: 5,
                imageIcon: "globe",
                tags: ["clima", "aquecimento global", "ciência"]
            ),
            EducationArticle(
                id: "renewable-energy",
                title: "Energia Renovável em Casa",
                subtitle: "Como implementar soluções de energia limpa no seu lar",
                content: "A energia renovável está se tornando cada vez mais acessível para uso doméstico...",
                category: "technology",
                readingTime: 8,
                imageIcon: "bolt.fill",
                tags: ["energia solar", "sustentabilidade", "casa"]
            ),
            EducationArticle(
                id: "sustainable-lifestyle",
                title: "Vida Sustentável: Guia Prático",
                subtitle: "Dicas práticas para adotar um estilo de vida mais sustentável",
                content: "Viver de forma sustentável não significa abrir mão do conforto...",
                category: "lifestyle",
                readingTime: 12,
                imageIcon: "house.fill",
                tags: ["estilo de vida", "dicas", "sustentabilidade"]
            )
        ]
    }
}
