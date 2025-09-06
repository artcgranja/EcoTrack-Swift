//
//  EducationView.swift
//  EcoTrack-Swift
//
//  Created by Arthur Cavalcanti Granja on 06/09/25.
//

import SwiftUI

struct EducationView: View {
    @StateObject private var viewModel = EducationViewModel()
    @State private var showingFilters = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("📚 Educação Sustentável")
                            .font(.largeTitle)
                            .fontWeight(.bold)

                        Text("Aprenda e contribua para um futuro mais sustentável")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top)

                    // Learning Progress
                    LearningProgressCard(progress: viewModel.getLearningProgress())
                        .padding(.horizontal)

                    // Search and Filters
                    VStack(spacing: 16) {
                        // Search Bar
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.secondary)
                            TextField("Buscar conteúdo...", text: $viewModel.searchText)
                                .textFieldStyle(.plain)
                        }
                        .padding()
                        .background(Color.white.opacity(0.9))
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                        .padding(.horizontal)

                        // Quick Filters
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(EducationCategory.allCases, id: \.self) { category in
                                    CategoryFilterButton(
                                        category: category,
                                        isSelected: viewModel.selectedCategory == category,
                                        action: {
                                            if viewModel.selectedCategory == category {
                                                viewModel.setCategoryFilter(nil)
                                            } else {
                                                viewModel.setCategoryFilter(category)
                                            }
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal)
                        }
                    }

                    // Featured Content
                    if let featured = viewModel.getFeaturedContent() {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("⭐ Destaque")
                                .font(.headline)
                                .padding(.horizontal)

                            FeaturedContentCard(content: featured) {
                                // Handle content tap
                            }
                            .padding(.horizontal)
                        }
                    }

                    // Content List
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Conteúdo Educacional")
                                .font(.headline)
                            Spacer()
                            Text("\(viewModel.contents.count) itens")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal)

                        if viewModel.isLoading {
                            VStack {
                                ProgressView()
                                Text("Carregando conteúdo...")
                                    .foregroundColor(.secondary)
                                    .padding(.top, 8)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                        } else if viewModel.contents.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "book.closed")
                                    .font(.system(size: 48))
                                    .foregroundColor(.secondary)
                                Text("Nenhum conteúdo encontrado")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                Text("Tente ajustar os filtros de busca")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                        } else {
                            LazyVStack(spacing: 12) {
                                ForEach(viewModel.contents, id: \.id) { content in
                                    EducationContentCard(content: content) {
                                        // Handle content tap
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }

                    Spacer()
                }
                .padding(.bottom)
            }
            .navigationTitle("Educação")
            #if !os(macOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .background(Color(.systemGroupedBackground))
        }
    }
}

// MARK: - Supporting Views

struct LearningProgressCard: View {
    let progress: LearningProgress

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(.green)
                Text("Seu Progresso")
                    .font(.headline)
                Spacer()
                Text("\(Int(progress.completionPercentage))%")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
            }

            VStack(spacing: 8) {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.secondary.opacity(0.2))
                            .frame(height: 8)

                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.green)
                            .frame(width: geometry.size.width * (progress.completionPercentage / 100), height: 8)
                    }
                }
                .frame(height: 8)

                HStack {
                    Text("\(progress.completedContents) de \(progress.totalContents) concluídos")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(progress.formattedTimeSpent)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.9))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

struct CategoryFilterButton: View {
    let category: EducationCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: category.icon)
                    .font(.system(size: 14))
                Text(category.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.green.opacity(0.2) : Color.white.opacity(0.9))
            .foregroundColor(isSelected ? .green : .primary)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isSelected ? Color.green : Color.secondary.opacity(0.3), lineWidth: 1)
            )
        }
    }
}

struct FeaturedContentCard: View {
    let content: EducationContent
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: content.category.icon)
                        .foregroundColor(.green)
                    Text(content.category.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(content.type.rawValue)
                        .font(.caption)
                        .foregroundColor(.orange)
                }

                Text(content.title)
                    .font(.headline)
                    .lineLimit(2)

                Text(content.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)

                HStack {
                    Text(content.difficulty.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.1))
                        .foregroundColor(.blue)
                        .cornerRadius(8)

                    Spacer()

                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.caption)
                        Text(content.formattedTime)
                            .font(.caption)
                    }
                    .foregroundColor(.secondary)

                    if content.isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    }
                }
            }
            .padding()
            .background(Color.white.opacity(0.9))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct EducationContentCard: View {
    let content: EducationContent
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                // Content Type Icon
                ZStack {
                    Circle()
                        .fill(Color.green.opacity(0.1))
                        .frame(width: 40, height: 40)
                    Image(systemName: content.type.icon)
                        .foregroundColor(.green)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(content.title)
                        .font(.headline)
                        .lineLimit(1)

                    Text(content.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)

                    HStack {
                        Text(content.category.rawValue)
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Spacer()

                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                                .font(.caption2)
                            Text(content.formattedTime)
                                .font(.caption2)
                        }
                        .foregroundColor(.secondary)
                    }
                }

                Spacer()

                if content.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                } else {
                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondary)
                        .font(.system(size: 14))
                }
            }
            .padding()
            .background(Color.white.opacity(0.9))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#if DEBUG
struct EducationView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            EducationView()
        }
        .preferredColorScheme(.light)
    }
}
#endif
