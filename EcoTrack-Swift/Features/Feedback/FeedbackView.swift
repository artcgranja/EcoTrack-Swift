//
//  FeedbackView.swift
//  EcoTrack-Swift
//
//  Created by Arthur Cavalcanti Granja on 06/09/25.
//

import SwiftUI

struct FeedbackView: View {
    @StateObject private var viewModel = FeedbackViewModel()
    @FocusState private var focusedField: FeedbackField?

    enum FeedbackField {
        case title, message, email
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("💬 Feedback")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Compartilhe sua opinião e nos ajude a melhorar")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top)
                    
                    // Quick Feedback Options
                    QuickFeedbackSection(viewModel: viewModel)
                        .padding(.horizontal)
                    
                    // Feedback Type Selection
                    FeedbackTypeSection(viewModel: viewModel)
                        .padding(.horizontal)
                    
                    // Rating Section (opcional)
                    if viewModel.selectedType != .feature {
                        RatingSection(viewModel: viewModel)
                            .padding(.horizontal)
                    }
                    
                    // Form Fields (passa o binding do FocusState diretamente)
                    FeedbackFormSection(
                        viewModel: viewModel,
                        focusedField: $focusedField
                    )
                    .padding(.horizontal)
                    
                    // Submit Button
                    SubmitButton(viewModel: viewModel)
                        .padding(.horizontal)
                    
                    Spacer()
                }
                .padding(.bottom)
            }
            .navigationTitle("Feedback")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .onTapGesture {
                focusedField = nil
            }
            .alert("Sucesso!", isPresented: $viewModel.showSuccessAlert) {
                Button("OK") {
                    viewModel.dismissAlerts()
                }
            } message: {
                Text("Seu feedback foi enviado com sucesso! Obrigado por nos ajudar a melhorar.")
            }
            .alert("Erro", isPresented: $viewModel.showErrorAlert) {
                Button("Tentar Novamente") {
                    viewModel.submitFeedback()
                }
                Button("Cancelar", role: .cancel) {
                    viewModel.dismissAlerts()
                }
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }
}

struct QuickFeedbackSection: View {
    @ObservedObject var viewModel: FeedbackViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("⚡ Feedback Rápido")
                .font(.headline)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                ForEach(QuickFeedbackOption.defaultOptions, id: \.id) { option in
                    QuickFeedbackCard(option: option) {
                        viewModel.setQuickFeedback(option)
                    }
                }
            }
        }
    }
}

struct QuickFeedbackCard: View {
    let option: QuickFeedbackOption
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: option.icon)
                    .font(.title2)
                    .foregroundColor(.green)
                
                Text(option.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                
                Text(option.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 100)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.9))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct FeedbackTypeSection: View {
    @ObservedObject var viewModel: FeedbackViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("📋 Tipo de Feedback")
                .font(.headline)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(FeedbackType.allCases, id: \.self) { type in
                        FeedbackTypeChip(
                            type: type,
                            isSelected: viewModel.selectedType == type
                        ) {
                            viewModel.selectedType = type
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

struct FeedbackTypeChip: View {
    let type: FeedbackType
    let isSelected: Bool
    let action: () -> Void
    
    private var chipColor: Color {
        switch type.color {
        case "red": return .red
        case "orange": return .orange
        case "blue": return .blue
        case "pink": return .pink
        default: return .gray
        }
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: type.icon)
                    .font(.caption)
                Text(type.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? chipColor : Color.white.opacity(0.9))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct RatingSection: View {
    @ObservedObject var viewModel: FeedbackViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("⭐ Como você avalia? (Opcional)")
                .font(.headline)
            
            HStack(spacing: 16) {
                ForEach(FeedbackRating.allCases, id: \.self) { rating in
                    RatingButton(
                        rating: rating,
                        isSelected: viewModel.selectedRating == rating
                    ) {
                        viewModel.selectedRating = viewModel.selectedRating == rating ? nil : rating
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.white.opacity(0.9))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
    }
}

struct RatingButton: View {
    let rating: FeedbackRating
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(rating.emoji)
                    .font(.title2)
                
                Text("\(rating.rawValue)")
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundColor(isSelected ? .green : .secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(isSelected ? Color.green.opacity(0.1) : Color.clear)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.green : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct FeedbackFormSection: View {
    @ObservedObject var viewModel: FeedbackViewModel
    // Recebe o FocusState.Binding diretamente do pai
    var focusedField: FocusState<FeedbackView.FeedbackField?>.Binding

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("✍️ Detalhes")
                .font(.headline)
            
            VStack(spacing: 16) {
                // Title Field
                VStack(alignment: .leading, spacing: 8) {
                    Text("Título *")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    TextField("Resumo do seu feedback", text: $viewModel.feedbackTitle)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .focused(focusedField, equals: .title)
                }
                
                // Message Field
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Mensagem *")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        
                        Spacer()
                        
                        Text("\(viewModel.messageCharacterCount)/1000")
                            .font(.caption)
                            .foregroundColor(viewModel.messageCharacterCount > 1000 ? .red : .secondary)
                    }
                    
                    ZStack(alignment: .topLeading) {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
                            .background(Color.white.opacity(0.9))
                            .cornerRadius(8)
                            .frame(minHeight: 120)
                        
                        if viewModel.feedbackMessage.isEmpty {
                            Text("Descreva seu feedback em detalhes (mínimo 10 caracteres)")
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                        }
                        
                        TextEditor(text: $viewModel.feedbackMessage)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .focused(focusedField, equals: .message)
                            .frame(minHeight: 120)
                    }
                }
                
                // Email Field
                VStack(alignment: .leading, spacing: 8) {
                    Text("Email (Opcional)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    TextField("seu@email.com", text: $viewModel.userEmail)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        #if os(iOS)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never) // iOS 15+
                        .autocorrectionDisabled(true)
                        #endif
                        .focused(focusedField, equals: .email)
                    
                    Text("Deixe seu email se quiser receber uma resposta")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color.white.opacity(0.9))
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
    }
}

struct SubmitButton: View {
    @ObservedObject var viewModel: FeedbackViewModel
    
    var body: some View {
        Button(action: {
            viewModel.submitFeedback()
        }) {
            HStack {
                if viewModel.isSubmitting {
                    ProgressView()
                        .scaleEffect(0.8)
                        .foregroundColor(.white)
                    Text("Enviando...")
                } else {
                    Image(systemName: "paperplane.fill")
                    Text("Enviar Feedback")
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(viewModel.isFormValid && !viewModel.isSubmitting ? Color.green : Color.gray)
            .foregroundColor(.white)
            .cornerRadius(12)
            .font(.headline)
        }
        .disabled(!viewModel.isFormValid || viewModel.isSubmitting)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

#if DEBUG
struct FeedbackView_Previews: PreviewProvider {
    static var previews: some View {
        FeedbackView()
    }
}
#endif
