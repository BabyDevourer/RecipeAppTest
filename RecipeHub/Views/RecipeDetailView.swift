import SwiftUI

struct RecipeDetailView: View {
    let recipe: Recipe
    @Environment(RecipeManager.self) private var recipeManager
    @Environment(FavoritesManager.self) private var favoritesManager
    @State private var isCookingModeActive = false
    @State private var showShareSheet = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Hero Image
                ZStack(alignment: .bottomLeading) {
                    if let url = recipe.imageURL {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .empty:
                                Color(UIColor.secondarySystemGroupedBackground)
                                    .overlay(ProgressView())
                            case .success(let image):
                                image.resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(height: 350)
                                    .clipped()
                            case .failure:
                                Color(UIColor.secondarySystemGroupedBackground)
                                    .overlay(Image(systemName: "photo").foregroundColor(.secondary))
                            @unknown default:
                                Color(UIColor.secondarySystemGroupedBackground)
                            }
                        }
                        .frame(height: 350)
                        .clipped()
                    } else {
                        Color(UIColor.secondarySystemGroupedBackground)
                            .frame(height: 350)
                    }
                    
                    LinearGradient(
                        colors: [.clear, Theme.background],
                        startPoint: .center,
                        endPoint: .bottom
                    )
                    .frame(height: 350)
                    
                    // Category + Difficulty badges
                    HStack(spacing: 8) {
                        Text(recipe.category.rawValue.uppercased())
                            .font(.karla(size: 11, weight: .bold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())
                        
                        HStack(spacing: 4) {
                            Circle().fill(Color(hex: recipe.difficulty.color)).frame(width: 6, height: 6)
                            Text(recipe.difficulty.rawValue)
                                .font(.karla(size: 11, weight: .bold))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                    }
                    .padding()
                }
                .frame(height: 350)
                .clipped()
                
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 12) {
                        Text(recipe.title)
                            .font(.playfair(size: 32))
                            .foregroundColor(Theme.foreground)
                        
                        // Source info
                        if let source = recipe.displaySourceName {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(spacing: 6) {
                                    if recipe.confidence >= 70 {
                                        Image(systemName: "checkmark.seal.fill")
                                            .foregroundColor(Theme.accent)
                                            .font(.system(size: 12))
                                    }
                                    Text("Source: \(source)")
                                        .font(.karla(size: 13))
                                        .foregroundColor(Theme.foreground.opacity(0.5))

                                    Text(recipe.sourceTrust.badgeText)
                                        .font(.karla(size: 11, weight: .bold))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Theme.muted)
                                        .foregroundStyle(Theme.primary)
                                        .clipShape(Capsule())
                                }

                                if let reason = recipe.searchReasonText {
                                    Text(reason)
                                        .font(.karla(size: 12, weight: .medium))
                                        .foregroundColor(Theme.foreground.opacity(0.45))
                                }
                            }
                        }
                        
                        // Quick stats row
                        HStack(spacing: 16) {
                            quickStat(icon: "clock", value: "\(recipe.totalTime)m", label: "Total")
                            if let cal = recipe.calories {
                                quickStat(icon: "flame", value: "\(cal)", label: "kcal")
                            }
                            if let servings = recipe.servings {
                                quickStat(icon: "person.2", value: "\(servings)", label: "Servings")
                            }
                            if let cuisine = recipe.cuisine, !cuisine.isEmpty {
                                if let c = Cuisine.from(area: cuisine) {
                                    quickStat(icon: "", value: c.emoji, label: cuisine)
                                } else {
                                    quickStat(icon: "globe", value: "", label: cuisine)
                                }
                            }
                        }
                        
                        // Nutrition bar
                        if recipe.calories != nil || recipe.protein != nil {
                            nutritionBar
                        }
                    }
                    .padding(.horizontal)
                    
                    // Action buttons
                    HStack(spacing: 12) {
                        // Start Cooking
                        Button {
                            isCookingModeActive = true
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "play.circle.fill")
                                    .font(.title2)
                                Text("Start Cooking")
                                    .font(.karla(size: 16, weight: .bold))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Theme.primary)
                            .foregroundColor(.white)
                            .cornerRadius(18)
                            .shadow(color: Theme.primary.opacity(0.3), radius: 8, y: 4)
                        }
                        
                        // Favorite button
                        Button {
                            favoritesManager.toggleFavorite(recipe)
                        } label: {
                            Image(systemName: favoritesManager.isFavorite(recipe) ? "heart.fill" : "heart")
                                .font(.title2)
                                .foregroundColor(favoritesManager.isFavorite(recipe) ? .red : Theme.foreground.opacity(0.6))
                                .frame(width: 52, height: 52)
                                .background(Theme.muted)
                                .cornerRadius(16)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Tags
                    if !recipe.tags.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(recipe.tags.prefix(8), id: \.self) { tag in
                                    Text(tag)
                                        .font(.karla(size: 12, weight: .medium))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Theme.muted)
                                        .foregroundColor(Theme.foreground.opacity(0.6))
                                        .clipShape(Capsule())
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // Ingredients
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Ingredients")
                            .font(.playfair(size: 24))
                            .foregroundColor(Theme.foreground)
                        
                        VStack(spacing: 10) {
                            ForEach(recipe.ingredients) { ingredient in
                                HStack {
                                    Circle()
                                        .fill(Theme.primary.opacity(0.2))
                                        .frame(width: 8, height: 8)
                                    Text(ingredient.name)
                                        .font(.karla(size: 15))
                                    Spacer()
                                    if !ingredient.quantity.isEmpty {
                                        Text("\(ingredient.quantity) \(ingredient.unit ?? "")")
                                            .font(.karla(size: 14, weight: .bold))
                                            .foregroundColor(Theme.primary)
                                    }
                                }
                                .padding(.vertical, 10)
                                .padding(.horizontal, 14)
                                .background(Theme.muted)
                                .cornerRadius(14)
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // Instructions
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Method")
                            .font(.playfair(size: 24))
                            .foregroundColor(Theme.foreground)
                        
                        Text(recipe.instructions)
                            .font(.karla(size: 15))
                            .lineSpacing(8)
                            .foregroundColor(Theme.foreground.opacity(0.8))
                    }
                    .padding(.horizontal)
                    
                    // View Original link
                    if let sourceURL = recipe.sourceURL {
                        Link(destination: sourceURL) {
                            HStack {
                                Image(systemName: "safari")
                                Text("View Original Recipe")
                                    .font(.karla(size: 14, weight: .bold))
                                Spacer()
                                Image(systemName: "arrow.up.right")
                            }
                            .foregroundColor(Theme.primary)
                            .padding()
                            .background(Theme.muted)
                            .cornerRadius(16)
                        }
                        .padding(.horizontal)
                    }
                    
                    // Similar Recipes
                    if !recipeManager.similarRecipes.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("You Might Also Like")
                                .font(.playfair(size: 22))
                                .foregroundColor(Theme.foreground)
                                .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 14) {
                                    ForEach(recipeManager.similarRecipes.prefix(6)) { similar in
                                        NavigationLink(destination: RecipeDetailView(recipe: similar)) {
                                            SimilarRecipeCard(recipe: similar)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    
                    Spacer().frame(height: 80)
                }
                .padding(.top, 16)
                .background(Theme.background)
            }
        }
        .edgesIgnoringSafeArea(.top)
        .background(Theme.background)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                HStack(spacing: 12) {
                    if !recipe.isLocal {
                        Button {
                            recipeManager.saveToKitchen(recipe)
                        } label: {
                            Image(systemName: "square.and.arrow.down")
                                .foregroundColor(Theme.primary)
                        }
                    }
                }
            }
        }
        .fullScreenCover(isPresented: $isCookingModeActive) {
            CookingModeView(recipe: recipe)
        }
    }
    
    // MARK: - Quick Stat
    
    @ViewBuilder
    private func quickStat(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            if !icon.isEmpty {
                HStack(spacing: 4) {
                    Image(systemName: icon)
                        .font(.system(size: 12))
                    if !value.isEmpty {
                        Text(value)
                            .font(.karla(size: 16, weight: .bold))
                    }
                }
            } else {
                Text(value)
                    .font(.system(size: 20))
            }
            Text(label)
                .font(.karla(size: 11))
                .foregroundColor(Theme.foreground.opacity(0.5))
        }
        .foregroundColor(Theme.primary)
    }
    
    // MARK: - Nutrition Bar
    
    private var nutritionBar: some View {
        HStack(spacing: 0) {
            if let cal = recipe.calories {
                nutritionItem(value: "\(cal)", label: "Calories", color: Theme.primary)
            }
            if let protein = recipe.protein {
                nutritionItem(value: "\(protein)g", label: "Protein", color: Theme.accent)
            }
            if let fat = recipe.fat {
                nutritionItem(value: "\(fat)g", label: "Fat", color: Color(hex: "FBBF24"))
            }
            if let carbs = recipe.carbs {
                nutritionItem(value: "\(carbs)g", label: "Carbs", color: Color(hex: "8B5CF6"))
            }
        }
        .padding(.vertical, 14)
        .background(Theme.muted)
        .cornerRadius(16)
    }
    
    @ViewBuilder
    private func nutritionItem(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.karla(size: 16, weight: .bold))
                .foregroundColor(color)
            Text(label)
                .font(.karla(size: 11))
                .foregroundColor(Theme.foreground.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
    }
}
