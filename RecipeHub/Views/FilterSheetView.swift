import SwiftUI

struct FilterSheetView: View {
    @Environment(RecipeManager.self) private var recipeManager
    @Environment(\.dismiss) private var dismiss
    @State private var includeIngredientsText = ""
    @State private var excludeIngredientsText = ""
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    filterSection("Ingredient Search") {
                        VStack(spacing: 14) {
                            ingredientField(
                                title: "Include ingredients",
                                prompt: "shrimp, basil, rice",
                                text: $includeIngredientsText
                            )

                            ingredientField(
                                title: "Avoid ingredients",
                                prompt: "peanut, dairy, shellfish",
                                text: $excludeIngredientsText
                            )
                        }
                    }
                    
                    // MARK: - Cuisine Section
                    filterSection("Cuisine") {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                // "Any" pill
                                FilterPill(
                                    label: "🌍 Any",
                                    isSelected: recipeManager.selectedCuisine == nil
                                ) {
                                    recipeManager.selectedCuisine = nil
                                }
                                
                                ForEach(Cuisine.allCases, id: \.self) { cuisine in
                                    FilterPill(
                                        label: "\(cuisine.emoji) \(cuisine.rawValue)",
                                        isSelected: recipeManager.selectedCuisine == cuisine
                                    ) {
                                        recipeManager.selectedCuisine = cuisine
                                    }
                                }
                            }
                        }
                    }
                    
                    // MARK: - Max Time Section
                    filterSection("Max Cooking Time") {
                        VStack(spacing: 12) {
                            HStack {
                                Text(recipeManager.maxCookTime == nil ? "Any" : "\(recipeManager.maxCookTime!) min")
                                    .font(.karla(size: 24, weight: .bold))
                                    .foregroundColor(Theme.primary)
                                Spacer()
                                if recipeManager.maxCookTime != nil {
                                    Button("Clear") {
                                        recipeManager.maxCookTime = nil
                                    }
                                    .font(.karla(size: 14, weight: .medium))
                                    .foregroundColor(Theme.accent)
                                }
                            }
                            
                            HStack(spacing: 10) {
                                ForEach([15, 30, 45, 60, 90, 120], id: \.self) { time in
                                    FilterPill(
                                        label: "\(time)m",
                                        isSelected: recipeManager.maxCookTime == time
                                    ) {
                                        recipeManager.maxCookTime = (recipeManager.maxCookTime == time) ? nil : time
                                    }
                                }
                            }
                        }
                    }
                    
                    // MARK: - Difficulty Section
                    filterSection("Difficulty") {
                        HStack(spacing: 12) {
                            ForEach(Difficulty.allCases, id: \.self) { diff in
                                Button {
                                    withAnimation(.spring(response: 0.3)) {
                                        recipeManager.selectedDifficulty = (recipeManager.selectedDifficulty == diff) ? nil : diff
                                    }
                                } label: {
                                    VStack(spacing: 8) {
                                        Image(systemName: diff.icon)
                                            .font(.title2)
                                        Text(diff.rawValue)
                                            .font(.karla(size: 13, weight: .medium))
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(
                                        recipeManager.selectedDifficulty == diff
                                        ? Color(hex: diff.color).opacity(0.2)
                                        : Theme.muted
                                    )
                                    .foregroundColor(
                                        recipeManager.selectedDifficulty == diff
                                        ? Color(hex: diff.color)
                                        : Theme.foreground.opacity(0.7)
                                    )
                                    .cornerRadius(16)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(
                                                recipeManager.selectedDifficulty == diff
                                                ? Color(hex: diff.color)
                                                : Color.clear,
                                                lineWidth: 2
                                            )
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    
                    // MARK: - Diet Section
                    filterSection("Dietary Preference") {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            ForEach(DietFilter.allCases.filter { $0 != .none }, id: \.self) { diet in
                                FilterPill(
                                    label: diet.rawValue,
                                    icon: diet.icon,
                                    isSelected: recipeManager.selectedDiet == diet
                                ) {
                                    recipeManager.selectedDiet = (recipeManager.selectedDiet == diet) ? .none : diet
                                }
                            }
                        }
                    }
                    
                    // MARK: - Sort Section
                    filterSection("Sort By") {
                        HStack(spacing: 10) {
                            ForEach(SortOption.allCases, id: \.self) { option in
                                FilterPill(
                                    label: option.rawValue,
                                    isSelected: recipeManager.sortBy == option
                                ) {
                                    recipeManager.sortBy = option
                                }
                            }
                        }
                    }
                }
                .padding()
                .padding(.bottom, 100)
            }
            .background(Theme.background)
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .task {
                includeIngredientsText = recipeManager.includedIngredientsDisplayText
                excludeIngredientsText = recipeManager.excludedIngredientsDisplayText
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Reset") {
                        withAnimation {
                            recipeManager.resetFilters()
                            includeIngredientsText = ""
                            excludeIngredientsText = ""
                        }
                    }
                    .font(.karla(size: 14, weight: .medium))
                    .foregroundColor(Theme.accent)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        recipeManager.setIncludedIngredients(from: includeIngredientsText)
                        recipeManager.setExcludedIngredients(from: excludeIngredientsText)
                        recipeManager.searchTextChanged()
                        dismiss()
                    }
                    .font(.karla(size: 16, weight: .bold))
                    .foregroundColor(Theme.primary)
                }
            }
        }
    }
    
    @ViewBuilder
    private func filterSection(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title.uppercased())
                .font(.karla(size: 12, weight: .bold))
                .foregroundColor(Theme.foreground.opacity(0.4))
                .tracking(1.2)
            content()
        }
    }

    @ViewBuilder
    private func ingredientField(title: String, prompt: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.karla(size: 13, weight: .bold))
                .foregroundColor(Theme.foreground.opacity(0.7))

            TextField(prompt, text: text, axis: .vertical)
                .font(.karla(size: 15))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(14)
                .background(Theme.muted)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            Text("Separate ingredients with commas.")
                .font(.karla(size: 11))
                .foregroundColor(Theme.foreground.opacity(0.45))
        }
    }
}

// MARK: - Filter Pill Component

struct FilterPill: View {
    let label: String
    var icon: String? = nil
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 12))
                }
                Text(label)
                    .font(.karla(size: 13, weight: isSelected ? .bold : .medium))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(isSelected ? Theme.primary : Theme.muted)
            .foregroundColor(isSelected ? .white : Theme.foreground.opacity(0.7))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
