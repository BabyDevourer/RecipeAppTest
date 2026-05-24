import SwiftUI

struct AddRecipeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(RecipeManager.self) private var recipeManager
    
    @State private var title: String = ""
    @State private var category: RecipeCategory = .dinner
    @State private var prepTime: Int = 15
    @State private var cookTime: Int = 30
    @State private var instructions: String = ""
    @State private var imageURLString: String = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Basic Info")) {
                    TextField("Recipe Title", text: $title)
                    
                    Picker("Category", selection: $category) {
                        ForEach(RecipeCategory.allCases.filter { $0 != .all }, id: \.self) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }
                    
                    TextField("Image URL (Optional)", text: $imageURLString)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                }
                
                Section(header: Text("Time")) {
                    Stepper("Prep Time: \(prepTime) min", value: $prepTime, in: 0...120, step: 5)
                    Stepper("Cook Time: \(cookTime) min", value: $cookTime, in: 0...240, step: 5)
                }
                
                Section(header: Text("Instructions")) {
                    TextEditor(text: $instructions)
                        .frame(minHeight: 100)
                }
            }
            .navigationTitle("Add Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveRecipe()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
    
    private func saveRecipe() {
        let newRecipe = Recipe(
            title: title.trimmingCharacters(in: .whitespaces),
            author: "Me",
            category: category,
            ingredients: [], // Add an ingredient editor later if desired
            instructions: instructions,
            prepTimeMinutes: prepTime,
            cookTimeMinutes: cookTime,
            imageURL: URL(string: imageURLString),
            isLocal: true,
            dateCreated: Date()
        )
        
        recipeManager.addRecipe(newRecipe)
        dismiss()
    }
}
