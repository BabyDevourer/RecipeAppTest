# Recipe Hub - DATA_SPECS

This document defines the data architecture, state management, and user interaction cycles for **Recipe Hub**, adhering to the **"Sensory Curator"** design philosophy and **Modern SwiftUI (iOS 17+)** best practices.

---

## 1. Core Data Models (`Source of Truth`)

### `Recipe` (Struct)
The central entity used throughout the app.
```swift
struct Recipe: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var author: String?
    var category: RecipeCategory
    var ingredients: [Ingredient]
    var instructions: String // Or [InstructionStep] for more granularity
    var prepTimeMinutes: Int
    var cookTimeMinutes: Int
    var calories: Int?
    var imageURL: URL?
    var isLocal: Bool // Distinguishes between Discovery and Kitchen
    var dateCreated: Date
}
```

### `Ingredient` (Struct)
```swift
struct Ingredient: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var quantity: String
    var unit: String?
}
```

### `RecipeCategory` (Enum)
```swift
enum RecipeCategory: String, Codable, CaseIterable {
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"
    case dessert = "Dessert"
    case vegan = "Vegan"
    case quick = "Quick Meals"
}
```

---

## 2. State Management Architecture

Following the **SwiftUI Expert Skill**, we use a single-container `@Observable` ViewModel to manage data flow and avoid inconsistent states.

### `RecipeManager` (ViewModel)
- **`@Observable` class**: Owns the life-cycle of the app's data.
- **`State` Indicators**:
    - `discoverRecipes: [Recipe]` — Collection from the external API.
    - `kitchenRecipes: [Recipe]` — Collection loaded from `FileManager`.
    - `isLoading: Bool` — Network activity state.
    - `searchText: String` — Bound to the `.searchable()` modifier.

---

## 3. User Interaction Cycles (Data View)

### A. The "Discovery" Cycle
1.  **Trigger**: User opens the "Discover" tab.
2.  **Action**: `RecipeManager.fetchDiscoverRecipes()` is called (Async/Await).
3.  **Flow**: Remote JSON → `JSONDecoder` → `[Recipe]` → `discoverRecipes` array update.
4.  **UI**: The Bento Grid re-renders with a **300ms Spring animation**.

### B. The "Curation" (Save) Cycle
1.  **Trigger**: User taps "Save to Kitchen" on a `RecipeDetailView`.
2.  **Action**: `RecipeManager.saveToKitchen(recipe)`.
3.  **Flow**: 
    - `recipe.isLocal` set to `true`.
    - `kitchenRecipes.append(recipe)`.
    - `PersistenceService.writeToDisk(kitchenRecipes)`.
4.  **Haptic**: `.sensoryFeedback(.success)` triggered.

### C. The "Creation" Cycle
1.  **Trigger**: User taps the `+` button in "My Kitchen".
2.  **Flow**:
    - Opens `AddRecipeSheet` with a `@State private var newRecipe = Recipe.empty()`.
    - User fills data (bound via `@Bindable`).
    - On "Save", `RecipeManager.addRecipe(newRecipe)`.
5.  **Dismissal**: The sheet dismisses; the "My Kitchen" grid updates with the new card.

---

## 4. Design-to-Data Mapping

| Design Rule | Data Requirement | implementation |
| :--- | :--- | :--- |
| **"No-Line" Rule** | `Spacing` tokens | Use `VStack(spacing: 24)` instead of `Divider()`. |
| **Bento Grid** | `Identifiable` | All models MUST have stable `UUID` for smooth grid transitions. |
| **Hero Image** | `imageURL` | Cached using `AsyncImage` with a low-res thumbnail fallback. |
| **Editorial Feel** | `Date` & `Calories` | Every recipe model includes metadata to populate the "Editorial Stats" card. |

---

## 5. Persistence Strategy
- **Location**: `Documents/kitchen_recipes.json`.
- **Strategy**: Immediate write-on-change. When `kitchenRecipes` is mutated, the JSON is rewritten to ensure data safety.
- **Error Handling**: Uses a `Result` type return for file operations to provide user-facing alerts if storage is full or corrupted.
