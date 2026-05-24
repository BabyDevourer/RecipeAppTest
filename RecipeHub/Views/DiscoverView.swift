import SwiftUI

struct DiscoverView: View {
    @Environment(RecipeManager.self) private var recipeManager
    @Environment(FavoritesManager.self) private var favoritesManager
    @State private var selectedCategory: RecipeCategory = .all
    @State private var showingFilters = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Search + Filter bar
                    searchBar
                    ingredientFiltersBar
                    
                    // Category chips
                    categoryChips
                    
                    if recipeManager.searchText.isEmpty, let rotd = recipeManager.recipeOfTheDay {
                        NavigationLink(destination: RecipeDetailView(recipe: rotd)) {
                            RecipeOfTheDayView(recipe: rotd)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    if recipeManager.isLoading {
                        loadingView
                    } else if recipeManager.hasCompletedInitialFetch && filteredByCategory.isEmpty {
                        emptyStateView
                    } else if !filteredByCategory.isEmpty {
                        // Source indicator
                        if !recipeManager.searchText.isEmpty || recipeManager.hasIngredientFilters {
                            sourceIndicator
                        }
                        
                        // Main results grid
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                            ForEach(filteredByCategory) { recipe in
                                NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                                    RecipeHeroCard(recipe: recipe)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        
                        // Similar recipes section
                        if !recipeManager.similarRecipes.isEmpty && (!recipeManager.searchText.isEmpty || recipeManager.hasIngredientFilters) {
                            similarRecipesSection
                        }
                    }
                }
                .padding(.vertical)
                .padding(.horizontal)
                .padding(.bottom, 100)
            }
            .navigationTitle("Discover")
            .background(Theme.background)
            .task {
                if recipeManager.discoverRecipes.isEmpty {
                    await recipeManager.fetchDiscoverRecipes()
                }
                if recipeManager.recipeOfTheDay == nil {
                    await recipeManager.fetchRecipeOfTheDay()
                }
            }
            .sheet(isPresented: $showingFilters) {
                FilterSheetView()
            }
        }
    }
    
    var filteredByCategory: [Recipe] {
        let searched = recipeManager.filteredDiscoverRecipes
        if selectedCategory == .all {
            return searched
        }
        return searched.filter { $0.category == selectedCategory }
    }
}

// MARK: - Subviews

extension DiscoverView {
    private var searchBar: some View {
        @Bindable var bindableManager = recipeManager
        return HStack(spacing: 12) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(Theme.primary)
                TextField("Search global recipes...", text: $bindableManager.searchText)
                    .font(.karla(size: 16))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .onChange(of: bindableManager.searchText) { _, _ in
                        recipeManager.searchTextChanged()
                    }
                
                if !recipeManager.searchText.isEmpty {
                    Button {
                        recipeManager.searchText = ""
                        recipeManager.searchTextChanged()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding()
            .background(.ultraThinMaterial)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Theme.border, lineWidth: 1)
            )
            
            // Filter button
            Button {
                showingFilters = true
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(recipeManager.activeFilterCount > 0 ? .white : Theme.primary)
                        .frame(width: 50, height: 50)
                        .background(recipeManager.activeFilterCount > 0 ? Theme.primary : Theme.muted)
                        .cornerRadius(16)
                    
                    if recipeManager.activeFilterCount > 0 {
                        Text("\(recipeManager.activeFilterCount)")
                            .font(.karla(size: 10, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 18, height: 18)
                            .background(Theme.accent)
                            .clipShape(Circle())
                            .offset(x: 4, y: -4)
                    }
                }
            }
            .buttonStyle(.plain)
        }
    }

    private var ingredientFiltersBar: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !recipeManager.includedIngredients.isEmpty {
                filterChipRow(
                    title: "Include",
                    systemImage: "plus.circle.fill",
                    color: Theme.accent,
                    values: recipeManager.includedIngredients
                )
            }

            if !recipeManager.excludedIngredients.isEmpty {
                filterChipRow(
                    title: "Avoid",
                    systemImage: "minus.circle.fill",
                    color: Theme.secondary,
                    values: recipeManager.excludedIngredients
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(RecipeCategory.allCases, id: \.self) { category in
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedCategory = category
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: category.icon)
                                .font(.system(size: 11))
                            Text(category.rawValue)
                                .font(.karla(size: 13, weight: selectedCategory == category ? .bold : .medium))
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .background(selectedCategory == category ? Theme.primary : Theme.muted)
                        .foregroundColor(selectedCategory == category ? .white : Theme.foreground.opacity(0.7))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .tint(Theme.primary)
                .scaleEffect(1.2)
            Text("Searching across many recipe sources...")
                .font(.karla(size: 14))
                .foregroundColor(Theme.foreground.opacity(0.6))
        }
        .padding(.top, 60)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 48))
                .foregroundColor(Theme.primary.opacity(0.3))
            
            Text("No recipes found")
                .font(.playfair(size: 22))
                .foregroundColor(Theme.foreground)
            
            Text("Try a broader query, change your ingredients, or follow one of the recovery suggestions below.")
                .font(.karla(size: 14))
                .foregroundColor(Theme.foreground.opacity(0.5))
            
            suggestionsView
        }
        .padding(.top, 40)
    }
    
    private var sourceIndicator: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "antenna.radiowaves.left.and.right")
                    .font(.system(size: 11))
                Text(recipeManager.searchDiagnosticsSummary)
                    .font(.karla(size: 12, weight: .medium))
                Text("•")
                Text("\(recipeManager.filteredDiscoverRecipes.count) results")
                    .font(.karla(size: 12, weight: .bold))
            }

            if !recipeManager.partialSourceNames.isEmpty {
                Label(
                    "Partial results while \(recipeManager.partialSourceNames.joined(separator: ", ")) timed out or failed",
                    systemImage: "exclamationmark.triangle.fill"
                )
                .font(.karla(size: 11, weight: .medium))
                .foregroundStyle(Theme.secondary)
            }
        }
        .foregroundColor(Theme.foreground.opacity(0.5))
    }
    
    private var similarRecipesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Similar Recipes")
                        .font(.playfair(size: 22))
                        .foregroundColor(Theme.foreground)
                    Text("You might also enjoy")
                        .font(.karla(size: 13))
                        .foregroundColor(Theme.foreground.opacity(0.5))
                }
                Spacer()
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(recipeManager.similarRecipes) { recipe in
                        NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                            SimilarRecipeCard(recipe: recipe)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(.top, 8)
    }

    @ViewBuilder
    private func filterChipRow(title: String, systemImage: String, color: Color, values: [String]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: systemImage)
                .font(.karla(size: 11, weight: .bold))
                .foregroundStyle(color)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(values, id: \.self) { value in
                        Text(value.capitalized)
                            .font(.karla(size: 12, weight: .medium))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(color.opacity(0.12))
                            .foregroundStyle(color)
                            .clipShape(Capsule())
                    }
                }
            }
        }
    }

    private var suggestionsView: some View {
        let suggestions = recipeManager.zeroResultSuggestions.isEmpty
            ? [
                SearchSuggestion(text: "Pasta", reason: "Broader category"),
                SearchSuggestion(text: "Korean", reason: "Cuisine pivot"),
                SearchSuggestion(text: "Chicken", reason: "Single ingredient"),
                SearchSuggestion(text: "Tacos", reason: "Broaden the dish")
            ]
            : recipeManager.zeroResultSuggestions

        return VStack(spacing: 10) {
            Text("TRY SEARCHING FOR")
                .font(.karla(size: 10, weight: .bold))
                .foregroundColor(Theme.foreground.opacity(0.3))
                .tracking(1.2)

            VStack(spacing: 8) {
                ForEach(suggestions) { suggestion in
                    Button {
                        recipeManager.searchText = suggestion.text
                        recipeManager.searchTextChanged()
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(suggestion.text)
                                    .font(.karla(size: 13, weight: .bold))
                                    .foregroundStyle(Theme.primary)
                                Text(suggestion.reason)
                                    .font(.karla(size: 11))
                                    .foregroundStyle(Theme.foreground.opacity(0.45))
                            }
                            Spacer()
                            Image(systemName: "arrow.up.right.circle.fill")
                                .foregroundStyle(Theme.accent)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(Theme.muted)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Similar Recipe Card

struct SimilarRecipeCard: View {
    let recipe: Recipe
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .bottomLeading) {
                if let url = recipe.imageURL {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            Rectangle().fill(Theme.muted).overlay(ProgressView())
                        case .success(let image):
                            image.resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 160, height: 120)
                                .clipped()
                        case .failure:
                            Rectangle().fill(Theme.muted)
                                .overlay(Image(systemName: "photo").foregroundColor(.secondary))
                        @unknown default:
                            Theme.muted
                        }
                    }
                    .frame(width: 160, height: 120)
                    .clipped()
                } else {
                    Theme.muted
                        .frame(width: 160, height: 120)
                }
                
                LinearGradient(colors: [.clear, .black.opacity(0.6)], startPoint: .center, endPoint: .bottom)
                    .frame(width: 160, height: 120)
                
                Label("\(recipe.totalTime)m", systemImage: "clock")
                    .font(.karla(size: 11, weight: .medium))
                    .foregroundColor(.white)
                    .padding(8)
            }
            .frame(width: 160, height: 120)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            
            Text(recipe.title)
                .font(.karla(size: 13, weight: .bold))
                .foregroundColor(Theme.foreground)
                .lineLimit(2)
                .frame(width: 160, alignment: .leading)
            
            if let cuisine = recipe.cuisine, !cuisine.isEmpty {
                Text(cuisine)
                    .font(.karla(size: 11))
                    .foregroundColor(Theme.foreground.opacity(0.5))
            }
        }
    }
}
