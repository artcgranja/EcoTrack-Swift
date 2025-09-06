//
//  EducationView.swift
//  EcoTrack-Swift
//
//  Created by Arthur Cavalcanti Granja on 06/09/25.
//

import SwiftUI

struct EducationView: View {
    @StateObject private var viewModel = EducationViewModel()
    @State private var showingTipDetail = false
    @State private var selectedTip: EducationTip?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("📚 Educação Ambiental")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Aprenda práticas sustentáveis para o dia a dia")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top)
                    
                    // Search Bar
                    SearchBar(text: $viewModel.searchText)
                        .padding(.horizontal)
                    
                    // Category Filter
                    CategoryFilterView(
                        selectedCategory: $viewModel.selectedCategory,
                        onCategorySelected: viewModel.filterByCategory
                    )
                    .padding(.horizontal)
                    
                    // Loading State
                    if viewModel.isLoading {
                        VStack {
                            ProgressView()
                            Text("Carregando conteúdo educacional...")
                                .foregroundColor(.secondary)
                                .padding(.top, 8)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                    } else {
                        // Tips Section
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("💡 Dicas Sustentáveis")
                                    .font(.headline)
                                Spacer()
                                if viewModel.filteredTips.count != viewModel.tips.count {
                                    Text("\(viewModel.filteredTips.count) de \(viewModel.tips.count)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding(.horizontal)
                            
                            if viewModel.filteredTips.isEmpty {
                                EmptyStateView()
                                    .padding(.horizontal)
                            } else {
                                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 1), spacing: 16) {
                                    ForEach(viewModel.filteredTips) { tip in
                                        TipEducationCard(tip: tip) {
                                            selectedTip = tip
                                            showingTipDetail = true
                                        }
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        
                        // Articles Section
                        if !viewModel.articles.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("📖 Artigos Educativos")
                                    .font(.headline)
                                    .padding(.horizontal)
                                
                                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 1), spacing: 16) {
                                    ForEach(viewModel.articles) { article in
                                        ArticleCard(article: article)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    
                    Spacer()
                }
                .padding(.bottom)
            }
            .navigationTitle("Educação")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingTipDetail) {
                if let tip = selectedTip {
                    TipDetailView(tip: tip)
                }
            }
        }
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Pesquisar dicas...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !text.isEmpty {
                Button(action: {
                    text = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.9))
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

struct CategoryFilterView: View {
    @Binding var selectedCategory: EducationCategory
    let onCategorySelected: (EducationCategory) -> Void
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(EducationCategory.allCases, id: \.self) { category in
                    CategoryChip(
                        category: category,
                        isSelected: selectedCategory == category
                    ) {
                        selectedCategory = category
                        onCategorySelected(category)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

struct CategoryChip: View {
    let category: EducationCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: category.icon)
                    .font(.caption)
                Text(category.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.green : Color.white.opacity(0.9))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TipEducationCard: View {
    let tip: EducationTip
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                // Header with icon and category
                HStack {
                    Image(systemName: tip.categoryIcon)
                        .font(.title2)
                        .foregroundColor(.green)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tip.categoryText)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(tip.title)
                            .font(.headline)
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.leading)
                    }
                    
                    Spacer()
                    
                    // Impact and difficulty badges
                    VStack(spacing: 4) {
                        ImpactBadge(impact: tip.impact)
                        DifficultyBadge(difficulty: tip.difficulty)
                    }
                }
                
                // Description
                Text(tip.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(3)
                
                // Tags
                if !tip.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(tip.tags, id: \.self) { tag in
                                Text("#\(tag)")
                                    .font(.caption2)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.green.opacity(0.1))
                                    .foregroundColor(.green)
                                    .cornerRadius(8)
                            }
                        }
                        .padding(.horizontal, 1)
                    }
                }
            }
            .padding()
            .background(Color.white.opacity(0.9))
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ImpactBadge: View {
    let impact: String
    
    private var color: Color {
        switch impact.lowercased() {
        case "high":
            return .green
        case "medium":
            return .orange
        case "low":
            return .blue
        default:
            return .gray
        }
    }
    
    private var text: String {
        switch impact.lowercased() {
        case "high":
            return "Alto"
        case "medium":
            return "Médio"
        case "low":
            return "Baixo"
        default:
            return "Variável"
        }
    }
    
    var body: some View {
        Text(text)
            .font(.caption2)
            .fontWeight(.semibold)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(color)
            .foregroundColor(.white)
            .cornerRadius(4)
    }
}

struct DifficultyBadge: View {
    let difficulty: String
    
    private var color: Color {
        switch difficulty.lowercased() {
        case "easy":
            return .green
        case "medium":
            return .orange
        case "hard":
            return .red
        default:
            return .gray
        }
    }
    
    private var text: String {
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
    
    var body: some View {
        Text(text)
            .font(.caption2)
            .fontWeight(.semibold)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(color.opacity(0.2))
            .foregroundColor(color)
            .cornerRadius(4)
    }
}

struct ArticleCard: View {
    let article: EducationArticle
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: article.categoryIcon)
                    .font(.title2)
                    .foregroundColor(.blue)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(article.title)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(article.subtitle)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                VStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("\(article.readingTime) min")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            // Tags
            if !article.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(article.tags, id: \.self) { tag in
                            Text("#\(tag)")
                                .font(.caption2)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.1))
                                .foregroundColor(.blue)
                                .cornerRadius(8)
                        }
                    }
                    .padding(.horizontal, 1)
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.9))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 50))
                .foregroundColor(.secondary)
            
            Text("Nenhuma dica encontrada")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text("Tente ajustar os filtros ou termos de busca")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 40)
        .frame(maxWidth: .infinity)
    }
}

struct TipDetailView: View {
    let tip: EducationTip
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: tip.categoryIcon)
                                .font(.title)
                                .foregroundColor(.green)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(tip.categoryText)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                Text(tip.title)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.primary)
                            }
                            
                            Spacer()
                        }
                        
                        HStack {
                            ImpactBadge(impact: tip.impact)
                            DifficultyBadge(difficulty: tip.difficulty)
                            Spacer()
                        }
                    }
                    .padding()
                    .background(Color.white.opacity(0.9))
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                    
                    // Description
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Descrição")
                            .font(.headline)
                        
                        Text(tip.description)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color.white.opacity(0.9))
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                    
                    // Tags
                    if !tip.tags.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Tags")
                                .font(.headline)
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                                ForEach(tip.tags, id: \.self) { tag in
                                    Text("#\(tag)")
                                        .font(.caption)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color.green.opacity(0.1))
                                        .foregroundColor(.green)
                                        .cornerRadius(12)
                                }
                            }
                        }
                        .padding()
                        .background(Color.white.opacity(0.9))
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Dica Sustentável")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Fechar") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
}

#if DEBUG
struct EducationView_Previews: PreviewProvider {
    static var previews: some View {
        EducationView()
    }
}
#endif
