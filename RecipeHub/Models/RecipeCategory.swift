import Foundation

enum RecipeCategory: String, Codable, CaseIterable, Sendable {
    case all = "All Recipes"
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"
    case dessert = "Dessert"
    case vegan = "Vegan"
    case quickMeals = "Quick Meals"
    case snacks = "Snacks"
    case italian = "Italian"
    case seafood = "Seafood"
    case pasta = "Pasta"
    case salad = "Salad"
    case soup = "Soup"
    case drinks = "Drinks"
    
    var icon: String {
        switch self {
        case .all: return "square.grid.2x2"
        case .breakfast: return "sun.horizon"
        case .lunch: return "takeoutbag.and.cup.and.straw"
        case .dinner: return "moon.stars"
        case .dessert: return "birthday.cake"
        case .vegan: return "leaf"
        case .quickMeals: return "bolt"
        case .snacks: return "popcorn"
        case .italian: return "fork.knife"
        case .seafood: return "fish"
        case .pasta: return "fork.knife"
        case .salad: return "carrot"
        case .soup: return "mug"
        case .drinks: return "wineglass"
        }
    }
}
