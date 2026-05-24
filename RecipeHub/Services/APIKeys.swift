import Foundation

// MARK: - API Keys & Endpoints
// All sources below are 100% free with no API key required (or use a public test key).

enum APIKeys {
    // TheMealDB — Free test key "1" (unlimited, no signup)
    static let mealDBKey = "1"
    
    // TheCocktailDB — Same free test key system as MealDB
    static let cocktailDBKey = "1"
    
    // DummyJSON — No key needed (open REST API)
    // Endpoint: https://dummyjson.com/recipes
    
    // TacoFancy — No key needed
    // Endpoint: https://taco-randomizer.herokuapp.com/random/?full-taco=true
    
    // Foodish — No key needed (random food images fallback)
    // Endpoint: https://foodish-api.com/api/
    
    // Legacy key-based sources (disabled by default)
    static let spoonacularKey = "YOUR_SPOONACULAR_API_KEY"
    static let edamamAppId = "YOUR_EDAMAM_APP_ID"
    static let edamamAppKey = "YOUR_EDAMAM_APP_KEY"
    
    static var isSpoonacularConfigured: Bool {
        spoonacularKey != "YOUR_SPOONACULAR_API_KEY"
    }
    
    static var isEdamamConfigured: Bool {
        edamamAppId != "YOUR_EDAMAM_APP_ID" && edamamAppKey != "YOUR_EDAMAM_APP_KEY"
    }
}
