import SwiftUI

struct CookingModeView: View {
    let recipe: Recipe
    @Environment(\.dismiss) private var dismiss
    
    @State private var currentStepIndex = 0
    
    // Split instructions loosely by sentences or newlines
    var steps: [String] {
        let rawSteps = recipe.instructions.components(separatedBy: .newlines)
            .flatMap { $0.components(separatedBy: ". ") }
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        
        return rawSteps.isEmpty ? ["No instructions provided."] : rawSteps
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemGroupedBackground).edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 32) {
                    
                    ProgressView(value: Double(currentStepIndex + 1), total: Double(steps.count))
                        .progressViewStyle(.linear)
                        .padding(.horizontal)
                        .tint(.orange)
                    
                    Text("Step \(currentStepIndex + 1) of \(steps.count)")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(steps[currentStepIndex])
                        .font(.system(size: 36, weight: .semibold, design: .rounded))
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.5)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(.ultraThinMaterial)
                        .cornerRadius(24)
                        .padding(.horizontal, 24)
                        .shadow(color: .black.opacity(0.1), radius: 20)
                    
                    Spacer()
                    
                    HStack(spacing: 24) {
                        Button {
                            withAnimation(.spring) {
                                currentStepIndex -= 1
                            }
                        } label: {
                            Image(systemName: "chevron.left.circle.fill")
                                .font(.system(size: 64))
                                .foregroundColor(currentStepIndex > 0 ? .secondary : .secondary.opacity(0.3))
                        }
                        .disabled(currentStepIndex == 0)
                        
                        Button {
                            if currentStepIndex < steps.count - 1 {
                                withAnimation(.spring) {
                                    currentStepIndex += 1
                                }
                            } else {
                                dismiss()
                            }
                        } label: {
                            Image(systemName: currentStepIndex < steps.count - 1 ? "chevron.right.circle.fill" : "checkmark.circle.fill")
                                .font(.system(size: 64))
                                .foregroundColor(.orange)
                        }
                    }
                    .padding(.bottom, 48)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .symbolRenderingMode(.hierarchical)
                            .foregroundColor(.secondary)
                            .font(.title2)
                    }
                }
            }
        }
    }
}
