# Recipe Hub - Technical Specifications

This document outlines the detailed design, components, and data flow for the **Recipe Hub** application, built using SwiftUI and Swift.

## 📱 Application Overview
Recipe Hub is a dual-purpose culinary app that allows users to discover recipes online via a REST API and manage a personal collection of recipes stored locally.

---

## 🏗 System Architecture

The app follows the **MVVM (Model-View-ViewModel)** architectural pattern.

### 1. Model Layer
- **`Recipe` (Struct)**:
    - `id`: `UUID` (Identifiable)
    - `title`: `String`
    - `ingredients`: `[String]`
    - `instructions`: `String`
    - `imageURL`: `String?`
    - `isLocal`: `Bool` (True for user-created/saved recipes)
    - `category`: `String` (Breakfast, Lunch, Dinner, etc.)

### 2. ViewModel Layer
- **`RecipeViewModel` (ObservableObject)**:
    - `@Published var onlineRecipes: [Recipe]`
    - `@Published var localRecipes: [Recipe]`
    - `@Published var isLoading: Bool`
    - **Methods**:
        - `fetchFromAPI()`: Initiates `URLSession` data task with `async/await`.
        - `saveToStorage()`: Encodes `localRecipes` to JSON and writes to `FileManager`.
        - `loadFromStorage()`: Decodes JSON from `FileManager` back into `localRecipes`.
        - `addRecipe(Recipe)`: Appends a new recipe to the local collection.
        - `deleteRecipe(at: IndexSet)`: Removes a recipe from the local collection.

### 3. View Layer (SwiftUI)
The UI is composed of declarative views that react to changes in the ViewModel.

---

## 📺 Screens & Components

### 1. Main Navigator (`MainView`)
- **Component**: `TabView`
- **Behavior**: Manages the top-level navigation between the two core sections.
- **Tabs**:
    - **Discover**: Globe icon.
    - **My Kitchen**: Chef's hat/Knife icon.

### 2. Discover Screen (`DiscoverView`)
- **Purpose**: Search and browse online recipes.
- **Components**:
    - `NavigationStack`: For drilling into details.
    - `TextField (Search)`: Filters the `onlineRecipes` array in real-time.
    - `List`: Displays recipe summaries (Title + Thumbnail).
    - `ProgressView`: Visible when `isLoading` is true.
- **Action**: Tapping a row navigates to `RecipeDetailView`.

### 3. My Kitchen Screen (`MyKitchenView`)
- **Purpose**: Manage the user's personal cookbook.
- **Components**:
    - `List`: Displays `localRecipes`.
    - `EditButton / .onDelete`: Allows swipe-to-delete.
    - `ToolbarItem`: A "plus" button to open the recipe creator.
- **Action**: Opens `AddRecipeView` as a `.sheet()`.

### 4. Recipe Detail Screen (`RecipeDetailView`)
- **Purpose**: Show full ingredients and instructions.
- **Components**:
    - `ScrollView`: To handle long instructions.
    - `AsyncImage`: (Simulated via `Image` from Assets per `REFS.md` limits) to show the dish.
    - `VStack/HStack`: For organized layout of ingredients.
    - **Conditional Button**: "Save to Kitchen" button (only shows for online recipes that aren't already saved).

### 5. Add Recipe Screen (`AddRecipeView`)
- **Purpose**: A user-friendly form for creating new recipes.
- **Components**:
    - `Form`: Organized into `Section`s.
    - `TextField`: For Title and Instructions.
    - `DatePicker`: For "Date Created" or "Last Cooked".
    - `Picker`: For selecting Recipe Category.
- **Action**: "Save" button triggers `addRecipe()` in the ViewModel and dismisses the sheet.

---

## 🎨 Visual Design & Theming

The app leverages **Modern SwiftUI Patterns (iOS 17+)** to provide a premium, native feel.

### Color Palette
- **Primary Accent**: `Color.orange` (`#FF8A00`) - Core branding used for buttons and active states.
- **Hierarchical Styles**: Leverages `.foregroundStyle(.primary)`, `.secondary`, and `.tertiary` for automated visual depth.
- **Adaptability**: Native support for Dark Mode and Dynamic Type (Semantic fonts like `.title2`, `.body`).

### Visual Elements
- **Materials**: Use of `.thinMaterial` and `.regularMaterial` for recipe cards to create a premium "glass" effect.
- **Adaptive Layout**: Uses `.containerRelativeFrame` for dynamic image sizing and `.frame(maxWidth: .infinity)` for responsive buttons.
- **Interactive Feedback**: Native `.sensoryFeedback` triggers for tactile confirmation on "Save" actions.

---

## 🔄 Data Flow & Networking

### Networking Flow
1. `DiscoverView` calls `fetchFromAPI()` in its `.task`.
2. `RecipeViewModel` creates a `URL` and uses `URLSession.shared.data(from:)`.
3. Received `Data` is decoded via `JSONDecoder` into `[Recipe]`.
4. `@Published var onlineRecipes` updates, triggering the `List` to refresh.

### Persistence Flow
1. When a user adds or deletes a recipe, `saveToStorage()` is called.
2. The `localRecipes` array is encoded into JSON using `JSONEncoder`.
3. The JSON file is written to the `Documents` directory via `FileManager`.
4. On app launch, `loadFromStorage()` reads the file and populates the UI.

---

## ⚠️ Error Handling
- **Network Failure**: If `URLSession` fails, an `alert` is shown with a retry button.
- **Decoding Error**: If JSON doesn't match the model, a console `print` log is generated for debugging.
- **Empty State**: Views display a "No Recipes Found" message if lists are empty.

## 🧪 Verification Plan
- **UI Hierarchy**: Use Xcode's **Debug View Hierarchy** to ensure layouts are correctly nested.
- **Persistence**: Kill the app and relaunch to verify local recipes are still there.
- **Edge Cases**: Test search with no results and deleting the last item in a list.
