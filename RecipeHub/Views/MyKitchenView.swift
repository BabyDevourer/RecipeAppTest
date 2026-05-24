import SwiftUI

struct MyKitchenView: View {
    @Environment(RecipeManager.self) private var recipeManager
    @Environment(FavoritesManager.self) private var favoritesManager
    @State private var showingAddRecipe = false
    @State private var showingSettings = false
    @State private var selectedSegment = 0
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Segmented Control
                Picker("Section", selection: $selectedSegment) {
                    Text("Saved").tag(0)
                    Text("Favorites").tag(1)
                    Text("My Recipes").tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.top, 8)
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        switch selectedSegment {
                        case 0:
                            savedRecipesSection
                        case 1:
                            favoritesSection
                        case 2:
                            myRecipesSection
                        default:
                            EmptyView()
                        }
                    }
                    .padding(.top, 16)
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("My Kitchen")
            .background(Theme.background)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    HStack(spacing: 16) {
                        Button {
                            showingSettings = true
                        } label: {
                            Image(systemName: "gearshape.fill")
                                .foregroundColor(Theme.primary)
                                .font(.title3)
                        }
                        
                        Button {
                            showingAddRecipe = true
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(Theme.primary)
                                .font(.title2)
                        }
                    }
                }
            }
            .sheet(isPresented: $showingAddRecipe) {
                AddRecipeView()
            }
            .sheet(isPresented: $showingSettings) {
                APIKeySettingsView()
            }
        }
    }
    
    // MARK: - Saved Recipes
    
    private var savedRecipesSection: some View {
        Group {
            let saved = recipeManager.kitchenRecipes.filter { !$0.isLocal || $0.sourceAPI != nil }
            if saved.isEmpty {
                emptyState(
                    icon: "square.and.arrow.down",
                    title: "No Saved Recipes",
                    subtitle: "Discover recipes and tap 'Save to Kitchen' to build your collection."
                )
            } else {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                    ForEach(saved) { recipe in
                        NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                            KitchenCard(recipe: recipe)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    // MARK: - Favorites
    
    private var favoritesSection: some View {
        Group {
            let allRecipes = recipeManager.kitchenRecipes + recipeManager.discoverRecipes
            let favoriteRecipes = allRecipes.filter { favoritesManager.isFavorite($0) }
            
            if favoriteRecipes.isEmpty {
                emptyState(
                    icon: "heart",
                    title: "No Favorites Yet",
                    subtitle: "Tap the ♡ button on any recipe to add it to your favorites."
                )
            } else {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                    ForEach(favoriteRecipes) { recipe in
                        NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                            KitchenCard(recipe: recipe)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    // MARK: - My Recipes
    
    private var myRecipesSection: some View {
        Group {
            let userRecipes = recipeManager.kitchenRecipes.filter { $0.isLocal && $0.sourceAPI == nil }
            if userRecipes.isEmpty {
                emptyState(
                    icon: "pencil.line",
                    title: "No Custom Recipes",
                    subtitle: "Tap + to create your own recipe from scratch."
                )
            } else {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                    ForEach(userRecipes) { recipe in
                        NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                            KitchenCard(recipe: recipe)
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button(role: .destructive) {
                                recipeManager.deleteRecipe(recipe)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    // MARK: - Empty State
    
    @ViewBuilder
    private func emptyState(icon: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 44))
                .foregroundColor(Theme.primary.opacity(0.3))
            Text(title)
                .font(.playfair(size: 20))
                .foregroundColor(Theme.foreground)
            Text(subtitle)
                .font(.karla(size: 14))
                .foregroundColor(Theme.foreground.opacity(0.5))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }
}

// MARK: - Kitchen Card

struct KitchenCard: View {
    let recipe: Recipe
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .topTrailing) {
                if let url = recipe.imageURL {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            Rectangle().fill(Theme.muted).overlay(ProgressView())
                        case .success(let image):
                            image.resizable()
                                .aspectRatio(contentMode: .fill)
                                .clipped()
                        case .failure:
                            Rectangle().fill(Theme.muted)
                                .overlay(Image(systemName: "photo").foregroundColor(.secondary))
                        @unknown default:
                            Theme.muted
                        }
                    }
                    .clipped()
                } else {
                    Theme.muted
                        .overlay(
                            Image(systemName: "fork.knife")
                                .font(.title)
                                .foregroundColor(Theme.primary.opacity(0.3))
                        )
                }
                
                // Difficulty badge
                HStack(spacing: 3) {
                    Circle().fill(Color(hex: recipe.difficulty.color)).frame(width: 6, height: 6)
                    Text(recipe.difficulty.rawValue)
                        .font(.karla(size: 9, weight: .bold))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
                .padding(8)
            }
            .aspectRatio(1, contentMode: .fill)
            .frame(minWidth: 0, maxWidth: .infinity)
            .clipped()
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(recipe.title)
                    .font(.karla(size: 14, weight: .bold))
                    .lineLimit(2)
                    .foregroundColor(Theme.foreground)
                
                HStack(spacing: 8) {
                    Text(recipe.category.rawValue)
                        .font(.karla(size: 12))
                        .foregroundColor(Theme.primary)
                    
                    if let cuisine = recipe.cuisine, !cuisine.isEmpty {
                        Text("• \(cuisine)")
                            .font(.karla(size: 12))
                            .foregroundColor(Theme.foreground.opacity(0.5))
                    }
                }
            }
            .padding(.horizontal, 4)
        }
    }
}
