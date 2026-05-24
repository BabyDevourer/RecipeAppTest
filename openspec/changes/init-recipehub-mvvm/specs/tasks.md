# Phase 1: Models & Persistence
- [x] Define `Recipe`, `Ingredient`, and `Category` structs.
- [x] Implement `PersistenceService.swift` with JSON disk wrote/read.
- [x] Verification: Test that a `Recipe` can be encoded/decoded.

# Phase 2: ViewModel & Sample Data
- [x] Create `@Observable` `RecipeManager`.
- [x] Populate `SampleData.swift` with "Harissa Shakshuka" and other designs.
- [x] Verification: Connect the `RecipeManager` to a simple List view.

# Phase 3: Layout Scaffolding
- [x] Implement `MainTabView.swift` with floating glass pill.
- [x] Create empty View shells for Discover, Kitchen, and Detail.
- [x] Verification: Test smooth tab transitions with spring easing.

# Phase 4: Discover & Bento UI
- [x] Build the `DiscoverView` with the Hero Bento Card.
- [x] Implement the `CategoryChip` scroller.
- [x] Verification: Visual parity with `specs/design/Discover.html`.

# Phase 5: Kitchen & Details
- [x] Implement `MyKitchenView` with saved recipes.
- [x] Build the `RecipeDetailView` with the Material header.
- [x] Verification: Visual parity with `specs/design/Recipe detail.html`.
