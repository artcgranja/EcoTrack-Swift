//
//  FeedbackViewModel.swift
//  EcoTrack-Swift
//
//  Created by Arthur Cavalcanti Granja on 06/09/25.
//

import Foundation
import Combine
#if os(iOS)
import UIKit
#endif

// MARK: - Type Definitions (should be in FeedbackModels.swift)
// Temporarily moved here to resolve compilation issues

/// Feedback type enumeration
enum FeedbackType: String, CaseIterable {
    case bug = "bug"
    case suggestion = "suggestion"
    case feature = "feature"
    case general = "general"
    case compliment = "compliment"
    
    var displayName: String {
        switch self {
        case .bug:
            return "Reportar Bug"
        case .suggestion:
            return "Sugestão"
        case .feature:
            return "Nova Funcionalidade"
        case .general:
            return "Feedback Geral"
        case .compliment:
            return "Elogio"
        }
    }
    
    var icon: String {
        switch self {
        case .bug:
            return "ant.fill"
        case .suggestion:
            return "lightbulb.fill"
        case .feature:
            return "plus.circle.fill"
        case .general:
            return "message.fill"
        case .compliment:
            return "heart.fill"
        }
    }
    
    var color: String {
        switch self {
        case .bug:
            return "red"
        case .suggestion:
            return "orange"
        case .feature:
            return "blue"
        case .general:
            return "gray"
        case .compliment:
            return "pink"
        }
    }
}

/// Feedback rating scale
enum FeedbackRating: Int, CaseIterable {
    case veryBad = 1
    case bad = 2
    case neutral = 3
    case good = 4
    case excellent = 5
    
    var displayName: String {
        switch self {
        case .veryBad:
            return "Muito Ruim"
        case .bad:
            return "Ruim"
        case .neutral:
            return "Neutro"
        case .good:
            return "Bom"
        case .excellent:
            return "Excelente"
        }
    }
    
    var emoji: String {
        switch self {
        case .veryBad:
            return "😞"
        case .bad:
            return "☹️"
        case .neutral:
            return "😐"
        case .good:
            return "😊"
        case .excellent:
            return "🤩"
        }
    }
}

/// Feedback submission state
enum FeedbackSubmissionState {
    case idle
    case submitting
    case success
    case failure(Error)
}

/// Feedback submission model
struct FeedbackSubmission {
    let id: String
    let type: FeedbackType
    let rating: FeedbackRating?
    let title: String
    let message: String
    let userEmail: String?
    let deviceInfo: DeviceInfo
    let timestamp: Date
    
    init(type: FeedbackType, rating: FeedbackRating?, title: String, message: String, userEmail: String?) {
        self.id = UUID().uuidString
        self.type = type
        self.rating = rating
        self.title = title
        self.message = message
        self.userEmail = userEmail
        self.deviceInfo = DeviceInfo.current
        self.timestamp = Date()
    }
}

/// Device information for feedback context
struct DeviceInfo {
    let deviceModel: String
    let systemVersion: String
    let appVersion: String
    let buildNumber: String
    
    static var current: DeviceInfo {
        return DeviceInfo(
            deviceModel: getDeviceModel(),
            systemVersion: getSystemVersion(),
            appVersion: getAppVersion(),
            buildNumber: getBuildNumber()
        )
    }
    
    private static func getDeviceModel() -> String {
        #if os(iOS)
        var systemInfo = utsname()
        uname(&systemInfo)
        let modelCode = withUnsafePointer(to: &systemInfo.machine) {
            $0.withMemoryRebound(to: CChar.self, capacity: 1) {
                ptr in String.init(validatingUTF8: ptr)
            }
        }
        return modelCode ?? "Unknown Device"
        #else
        return "macOS Device"
        #endif
    }
    
    private static func getSystemVersion() -> String {
        #if os(iOS)
        return UIDevice.current.systemVersion
        #else
        return ProcessInfo.processInfo.operatingSystemVersionString
        #endif
    }
    
    private static func getAppVersion() -> String {
        return Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }
    
    private static func getBuildNumber() -> String {
        return Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }
}

/// Quick feedback options for common scenarios
struct QuickFeedbackOption {
    let id: String
    let title: String
    let description: String
    let type: FeedbackType
    let icon: String
    
    static let defaultOptions: [QuickFeedbackOption] = [
        QuickFeedbackOption(
            id: "app_crash",
            title: "App travou",
            description: "O aplicativo fechou inesperadamente",
            type: .bug,
            icon: "exclamationmark.triangle.fill"
        ),
        QuickFeedbackOption(
            id: "slow_performance",
            title: "App lento",
            description: "O aplicativo está rodando devagar",
            type: .bug,
            icon: "tortoise.fill"
        ),
        QuickFeedbackOption(
            id: "new_feature",
            title: "Sugerir funcionalidade",
            description: "Tenho uma ideia para melhorar o app",
            type: .feature,
            icon: "lightbulb.fill"
        ),
        QuickFeedbackOption(
            id: "love_app",
            title: "Adorei o app!",
            description: "Quero elogiar o aplicativo",
            type: .compliment,
            icon: "heart.fill"
        ),
        QuickFeedbackOption(
            id: "general_feedback",
            title: "Outro feedback",
            description: "Feedback geral sobre o app",
            type: .general,
            icon: "message.fill"
        )
    ]
}

/// ViewModel responsible for managing feedback submission and form state
@MainActor
class FeedbackViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var selectedType: FeedbackType = .general
    @Published var selectedRating: FeedbackRating?
    @Published var feedbackTitle: String = ""
    @Published var feedbackMessage: String = ""
    @Published var userEmail: String = ""
    @Published var submissionState: FeedbackSubmissionState = .idle
    @Published var showSuccessAlert = false
    @Published var showErrorAlert = false
    @Published var errorMessage = ""
    
    // MARK: - Computed Properties
    
    /// Check if the form is valid for submission
    var isFormValid: Bool {
        return !feedbackTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
               !feedbackMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
               feedbackMessage.count >= 10
    }
    
    /// Check if currently submitting
    var isSubmitting: Bool {
        if case .submitting = submissionState {
            return true
        }
        return false
    }
    
    /// Get character count for message
    var messageCharacterCount: Int {
        return feedbackMessage.count
    }
    
    /// Get remaining characters (if there's a limit)
    var remainingCharacters: Int {
        let maxLength = 1000
        return max(0, maxLength - messageCharacterCount)
    }
    
    // MARK: - Public Methods
    
    /// Submit feedback
    func submitFeedback() {
        guard isFormValid else { return }
        
        submissionState = .submitting
        
        let feedback = FeedbackSubmission(
            type: selectedType,
            rating: selectedRating,
            title: feedbackTitle.trimmingCharacters(in: .whitespacesAndNewlines),
            message: feedbackMessage.trimmingCharacters(in: .whitespacesAndNewlines),
            userEmail: userEmail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : userEmail
        )
        
        // Simulate network request
        Task {
            do {
                try await submitFeedbackToServer(feedback)
                await handleSubmissionSuccess()
            } catch {
                await handleSubmissionError(error)
            }
        }
    }
    
    /// Reset form to initial state
    func resetForm() {
        selectedType = .general
        selectedRating = nil
        feedbackTitle = ""
        feedbackMessage = ""
        userEmail = ""
        submissionState = .idle
        showSuccessAlert = false
        showErrorAlert = false
        errorMessage = ""
    }
    
    /// Set quick feedback option
    func setQuickFeedback(_ option: QuickFeedbackOption) {
        selectedType = option.type
        feedbackTitle = option.title
        feedbackMessage = option.description
        
        // Set default rating based on type
        switch option.type {
        case .compliment:
            selectedRating = .excellent
        case .bug:
            selectedRating = .bad
        default:
            selectedRating = nil
        }
    }
    
    /// Dismiss alerts
    func dismissAlerts() {
        showSuccessAlert = false
        showErrorAlert = false
        errorMessage = ""
    }
    
    /// Get feedback type color
    func getTypeColor(_ type: FeedbackType) -> String {
        return type.color
    }
    
    // MARK: - Private Methods
    
    private func submitFeedbackToServer(_ feedback: FeedbackSubmission) async throws {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
        
        // Simulate random success/failure for demo
        if Bool.random() {
            // Success - In a real app, this would send to your backend
            print("Feedback submitted successfully:")
            print("Type: \(feedback.type.displayName)")
            print("Title: \(feedback.title)")
            print("Message: \(feedback.message)")
            print("Rating: \(feedback.rating?.displayName ?? "N/A")")
            print("Device: \(feedback.deviceInfo.deviceModel)")
            print("Email: \(feedback.userEmail ?? "Not provided")")
        } else {
            // Simulate error
            throw FeedbackError.networkError
        }
    }
    
    private func handleSubmissionSuccess() async {
        submissionState = .success
        showSuccessAlert = true
        
        // Reset form after successful submission
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.resetForm()
        }
    }
    
    private func handleSubmissionError(_ error: Error) async {
        submissionState = .failure(error)
        errorMessage = error.localizedDescription
        showErrorAlert = true
    }
}

// MARK: - Feedback Error Types
enum FeedbackError: LocalizedError {
    case networkError
    case invalidData
    case serverError
    
    var errorDescription: String? {
        switch self {
        case .networkError:
            return "Erro de conexão. Verifique sua internet e tente novamente."
        case .invalidData:
            return "Dados inválidos. Verifique os campos preenchidos."
        case .serverError:
            return "Erro no servidor. Tente novamente mais tarde."
        }
    }
}
