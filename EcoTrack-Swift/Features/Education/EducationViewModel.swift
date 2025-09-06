//
//  EducationViewModel.swift
//  EcoTrack-Swift
//
//  Created by Arthur Cavalcanti Granja on 06/09/25.
//

import Foundation

/// ViewModel responsible for managing education content and user progress
class EducationViewModel: ObservableObject {
    @Published var contents: [EducationContent] = []
    @Published var selectedCategory: EducationCategory?
    @Published var selectedType: EducationContentType?
    @Published var isLoading = false
    @Published var searchText = ""

    private var allContents: [EducationContent] = []

    init() {
        loadContents()
    }

    /// Load all education contents
    private func loadContents() {
        isLoading = true

        // Simulate async loading
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else { return }
            self.allContents = EducationContent.mockContents
            self.contents = self.allContents
            self.isLoading = false
        }
    }

    /// Filter contents based on search and filters
    private func filterContents() {
        var filtered = allContents

        // Filter by category
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }

        // Filter by type
        if let type = selectedType {
            filtered = filtered.filter { $0.type == type }
        }

        // Filter by search text
        if !searchText.isEmpty {
            filtered = filtered.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText) ||
                $0.category.rawValue.localizedCaseInsensitiveContains(searchText)
            }
        }

        contents = filtered
    }

    /// Set category filter
    func setCategoryFilter(_ category: EducationCategory?) {
        selectedCategory = category
        filterContents()
    }

    /// Set type filter
    func setTypeFilter(_ type: EducationContentType?) {
        selectedType = type
        filterContents()
    }

    /// Update search text
    func updateSearchText(_ text: String) {
        searchText = text
        filterContents()
    }

    /// Get learning progress
    func getLearningProgress() -> LearningProgress {
        let totalContents = allContents.count
        let completedContents = allContents.filter { $0.isCompleted }.count
        let totalTimeSpent = allContents.filter { $0.isCompleted }.reduce(0) { $0 + $1.estimatedTime }

        return LearningProgress(
            totalContents: totalContents,
            completedContents: completedContents,
            totalTimeSpent: totalTimeSpent
        )
    }

    /// Get contents by category
    func getContentsByCategory(_ category: EducationCategory) -> [EducationContent] {
        return allContents.filter { $0.category == category }
    }

    /// Get featured content (recent or recommended)
    func getFeaturedContent() -> EducationContent? {
        return allContents.sorted { $0.lastUpdated > $1.lastUpdated }.first
    }

    /// Mark content as completed
    func markContentAsCompleted(_ contentId: String) {
        if let index = allContents.firstIndex(where: { $0.id == contentId }) {
            allContents[index] = EducationContent(
                id: allContents[index].id,
                title: allContents[index].title,
                description: allContents[index].description,
                category: allContents[index].category,
                type: allContents[index].type,
                difficulty: allContents[index].difficulty,
                estimatedTime: allContents[index].estimatedTime,
                isCompleted: true,
                lastUpdated: Date()
            )
            filterContents()
        }
    }

    /// Clear all filters
    func clearFilters() {
        selectedCategory = nil
        selectedType = nil
        searchText = ""
        contents = allContents
    }

    /// Get categories with content count
    func getCategoriesWithCount() -> [(category: EducationCategory, count: Int)] {
        return EducationCategory.allCases.map { category in
            let count = allContents.filter { $0.category == category }.count
            return (category, count)
        }
    }

    /// Get content types with count
    func getTypesWithCount() -> [(type: EducationContentType, count: Int)] {
        return EducationContentType.allCases.map { type in
            let count = allContents.filter { $0.type == type }.count
            return (type, count)
        }
    }
}
