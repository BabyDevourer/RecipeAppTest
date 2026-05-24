import Foundation

enum Difficulty: String, Codable, CaseIterable, Sendable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    
    var color: String {
        switch self {
        case .easy: return "4ADE80"   // Green
        case .medium: return "FBBF24" // Amber
        case .hard: return "EF4444"   // Red
        }
    }
    
    var icon: String {
        switch self {
        case .easy: return "leaf"
        case .medium: return "flame"
        case .hard: return "bolt.fill"
        }
    }
}

enum DietFilter: String, Codable, CaseIterable, Sendable {
    case none = "None"
    case vegetarian = "Vegetarian"
    case vegan = "Vegan"
    case glutenFree = "Gluten-Free"
    case keto = "Keto"
    case dairyFree = "Dairy-Free"
    
    var icon: String {
        switch self {
        case .none: return "fork.knife"
        case .vegetarian: return "leaf.circle"
        case .vegan: return "leaf"
        case .glutenFree: return "wheat.slash"
        case .keto: return "fish"
        case .dairyFree: return "cup.and.saucer"
        }
    }
}

enum SortOption: String, Codable, CaseIterable, Hashable, Sendable {
    case relevance = "Relevance"
    case timeLowToHigh = "Quickest"
    case caloriesLowToHigh = "Lowest Cal"
}

struct Recipe: Identifiable, Codable, Hashable, Sendable {
    var id: UUID = UUID()
    var title: String
    var author: String?
    var category: RecipeCategory
    var cuisine: String?
    var ingredients: [Ingredient]
    var instructions: String
    var prepTimeMinutes: Int
    var cookTimeMinutes: Int
    var calories: Int?
    var protein: Int?
    var fat: Int?
    var carbs: Int?
    var servings: Int?
    var imageURL: URL?
    var sourceURL: URL?
    var isLocal: Bool
    var dateCreated: Date
    var sourceAPI: String?
    var sourceNames: [String]
    var confidence: Int
    var sourceTrust: SearchSourceTrust
    var difficulty: Difficulty
    var tags: [String]
    var matchReasons: [SearchMatchReason]
    var matchedTerms: [String]
    var isFavorite: Bool
    
    enum CodingKeys: String, CodingKey {
        case id, title, author, category, cuisine, ingredients, instructions,
             prepTimeMinutes, cookTimeMinutes, calories, protein, fat, carbs,
             servings, imageURL, sourceURL, isLocal, dateCreated, sourceAPI,
             sourceNames, confidence, sourceTrust, difficulty, tags,
             matchReasons, matchedTerms, isFavorite
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        title = try container.decode(String.self, forKey: .title)
        author = try container.decodeIfPresent(String.self, forKey: .author)
        category = try container.decode(RecipeCategory.self, forKey: .category)
        cuisine = try container.decodeIfPresent(String.self, forKey: .cuisine)
        ingredients = try container.decode([Ingredient].self, forKey: .ingredients)
        instructions = try container.decode(String.self, forKey: .instructions)
        prepTimeMinutes = try container.decode(Int.self, forKey: .prepTimeMinutes)
        cookTimeMinutes = try container.decode(Int.self, forKey: .cookTimeMinutes)
        calories = try container.decodeIfPresent(Int.self, forKey: .calories)
        protein = try container.decodeIfPresent(Int.self, forKey: .protein)
        fat = try container.decodeIfPresent(Int.self, forKey: .fat)
        carbs = try container.decodeIfPresent(Int.self, forKey: .carbs)
        servings = try container.decodeIfPresent(Int.self, forKey: .servings)
        imageURL = try container.decodeIfPresent(URL.self, forKey: .imageURL)
        sourceURL = try container.decodeIfPresent(URL.self, forKey: .sourceURL)
        isLocal = try container.decode(Bool.self, forKey: .isLocal)
        dateCreated = try container.decode(Date.self, forKey: .dateCreated)
        sourceAPI = try container.decodeIfPresent(String.self, forKey: .sourceAPI)
        sourceNames = try container.decodeIfPresent([String].self, forKey: .sourceNames) ?? []
        confidence = try container.decodeIfPresent(Int.self, forKey: .confidence) ?? 50
        sourceTrust = try container.decodeIfPresent(SearchSourceTrust.self, forKey: .sourceTrust) ?? .fallback
        difficulty = try container.decodeIfPresent(Difficulty.self, forKey: .difficulty) ?? .medium
        tags = try container.decodeIfPresent([String].self, forKey: .tags) ?? []
        matchReasons = try container.decodeIfPresent([SearchMatchReason].self, forKey: .matchReasons) ?? []
        matchedTerms = try container.decodeIfPresent([String].self, forKey: .matchedTerms) ?? []
        isFavorite = try container.decodeIfPresent(Bool.self, forKey: .isFavorite) ?? false

        if sourceNames.isEmpty, let sourceAPI {
            sourceNames = sourceAPI
                .split(separator: "+")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
        }
    }
    
    init(id: UUID = UUID(), title: String, author: String? = nil, category: RecipeCategory, cuisine: String? = nil, ingredients: [Ingredient], instructions: String, prepTimeMinutes: Int, cookTimeMinutes: Int, calories: Int? = nil, protein: Int? = nil, fat: Int? = nil, carbs: Int? = nil, servings: Int? = nil, imageURL: URL? = nil, sourceURL: URL? = nil, isLocal: Bool, dateCreated: Date, sourceAPI: String? = nil, sourceNames: [String] = [], confidence: Int = 50, sourceTrust: SearchSourceTrust = .fallback, difficulty: Difficulty = .medium, tags: [String] = [], matchReasons: [SearchMatchReason] = [], matchedTerms: [String] = [], isFavorite: Bool = false) {
        self.id = id
        self.title = title
        self.author = author
        self.category = category
        self.cuisine = cuisine
        self.ingredients = ingredients
        self.instructions = instructions
        self.prepTimeMinutes = prepTimeMinutes
        self.cookTimeMinutes = cookTimeMinutes
        self.calories = calories
        self.protein = protein
        self.fat = fat
        self.carbs = carbs
        self.servings = servings
        self.imageURL = imageURL
        self.sourceURL = sourceURL
        self.isLocal = isLocal
        self.dateCreated = dateCreated
        self.sourceAPI = sourceAPI
        self.sourceNames = sourceNames
        self.confidence = confidence
        self.sourceTrust = sourceTrust
        self.difficulty = difficulty
        self.tags = tags
        self.matchReasons = matchReasons
        self.matchedTerms = matchedTerms
        self.isFavorite = isFavorite
    }
    
    var totalTime: Int {
        prepTimeMinutes + cookTimeMinutes
    }

    var displaySourceName: String? {
        if !sourceNames.isEmpty {
            return sourceNames.joined(separator: " + ")
        }
        return sourceAPI
    }

    var searchReasonText: String? {
        guard let reason = matchReasons.first else { return nil }

        switch reason {
        case .ingredient:
            if let matched = matchedTerms.first {
                return "\(reason.displayText): \(matched)"
            }
        case .cuisine:
            if let cuisine, !cuisine.isEmpty {
                return "\(reason.displayText): \(cuisine)"
            }
        case .category:
            return "\(reason.displayText): \(category.rawValue)"
        case .exactTitle, .discover, .curatedFallback:
            break
        }

        return reason.displayText
    }
    
    static func empty() -> Recipe {
        Recipe(
            title: "",
            category: .breakfast,
            ingredients: [],
            instructions: "",
            prepTimeMinutes: 0,
            cookTimeMinutes: 0,
            isLocal: true,
            dateCreated: Date()
        )
    }
}
