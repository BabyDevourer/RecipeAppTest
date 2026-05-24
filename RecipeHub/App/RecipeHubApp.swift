import SwiftUI

@main
struct RecipeHubApp: App {
    @State private var recipeManager = RecipeManager()
    @State private var favoritesManager = FavoritesManager()
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(recipeManager)
                .environment(favoritesManager)
        }
    }
}
