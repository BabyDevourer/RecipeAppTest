import Foundation
import Observation

@Observable
final class FavoritesManager {
    private let key = "favoriteRecipeIDs"
    private(set) var favoriteIDs: Set<UUID> = []
    
    init() {
        loadFavorites()
    }
    
    func isFavorite(_ recipe: Recipe) -> Bool {
        favoriteIDs.contains(recipe.id)
    }
    
    func toggleFavorite(_ recipe: Recipe) {
        if favoriteIDs.contains(recipe.id) {
            favoriteIDs.remove(recipe.id)
        } else {
            favoriteIDs.insert(recipe.id)
        }
        saveFavorites()
    }
    
    private func loadFavorites() {
        if let data = UserDefaults.standard.data(forKey: key),
           let ids = try? JSONDecoder().decode(Set<UUID>.self, from: data) {
            favoriteIDs = ids
        }
    }
    
    private func saveFavorites() {
        if let data = try? JSONEncoder().encode(favoriteIDs) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
