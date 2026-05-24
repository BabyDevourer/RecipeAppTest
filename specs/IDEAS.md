# Feature Ideation & Expansions

Here is a brainstormed list of potential future features and expansions for the **Recipe Hub** app, aligning with the "Sensory Curator" vision.

## 1. AI Smart Substitutions
**Concept:** When a user lacks a specific ingredient, they can request substitutions.
- **Experience:** Tap an ingredient in the `RecipeDetailView` to reveal a bottom sheet with alternatives.
- **Implementation:** Query an LLM or use a predefined static dictionary. The substitution maintains the recipe's proportion.

## 2. Sensory Cooking Mode
**Concept:** A dedicated, distraction-free UI to use while actually cooking.
- **Experience:** Immersive full-screen view. The screen doesn't go to sleep. Large typography focused on taking one step at a time.
- **Features:** 
    - Floating action buttons to go next/prev.
    - Integrated multi-timers that parse from the step instructions (e.g., "Boil for 10 minutes" shows a 10m timer).

## 3. Pantry Synchronization (What's in my Kitchen?)
**Concept:** Users can log ingredients they currently have on hand.
- **Experience:** A new tab or section in "My Kitchen". Add items like "Eggs, Milk, Flour".
- **Features:** A "Cook with what I have" smart filter in the Discover tab that sorts recipes by how many matching ingredients are currently in the pantry.

## 4. Unified Grocery List
**Concept:** Translating recipes into actionable shopping tasks.
- **Experience:** Tap "Add to Grocery List" from any recipe.
- **Features:** The app aggregates identical ingredients across multiple recipes (e.g., "1 onion" from Recipe A + "2 onions" from Recipe B = "3 onions"). Exports natively to the Apple Reminders app.

## 5. Nutritional Macros Dashboard
**Concept:** For the health-conscious curator.
- **Experience:** Expanding the basic `calories` field.
- **Features:** Clean, glassmorphic ring charts displaying Protein, Carbs, and Fats using the new SwiftUI `Charts` framework.
