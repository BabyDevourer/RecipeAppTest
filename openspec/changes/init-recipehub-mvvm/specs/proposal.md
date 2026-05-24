# OpenSpec Proposal - Recipe Hub

## Project Summary
**Recipe Hub** is a premium, iOS-native culinary curation platform designed to bridge the gap between digital discovery and local kitchen management. It leverages a modern **"Sensory Curator"** design system to provide an editorial, high-tactile experience for food enthusiasts.

---

## 1. Technical Architecture (MVVM-O)

### Pattern
- **Pattern**: Model-View-ViewModel with Observable (iOS 17+).
- **Primary Source of Truth**: `@Observable` `RecipeManager` class.

### Core Technology Stack
- **SwiftUI**: Layout engines (ContainerRelativeFrame, NavigationStack).
- **Core Animation**: Spring-based transition easing (300ms).
- **Persistence**: FileSystem (JSON) via `Codable`.
- **Networking**: `async/await` with `URLSession` (TheMealDB API).

---

## 2. Data Specifications

### Schema: `Recipe`
| Field | Type | Description |
| :--- | :--- | :--- |
| `id` | `UUID` | Unique identifier for local/remote indexing. |
| `title` | `String` | Headline for the recipe. |
| `category` | `RecipeCategory` | Enum for filtering (Breakfast, Lunch, etc.). |
| `ingredients` | `[Ingredient]` | Nested objects for scaling and shopping. |
| `instructions` | `String` | Multi-line instructions string. |
| `isLocal` | `Bool` | Flag to distinguish "Saved" from "Discovered". |

---

## 3. UI System: "The Sensory Curator"

### Visual Strategy
- **Materiality**: Extensive use of `.ultraThinMaterial` for top-layer elements.
- **Surface Elevation**: Tonal layering instead of solid borders (Rule of No-Lines).
- **Bento Grid Layout**: Asymmetric card sizing to create an editorial flow.

### Color & Typography
- **Accent**: Vibrant Orange Gradient (`#FF8A00` to `#914C00`).
- **Surface**: Stone/Charcoal Neutrals (`#F0EDEF` to `#1B1B1D`).
- **Typography**: Plus Jakarta Sans (Headers) + Inter (Body).

---

## 4. Interaction Flows

### The "Aha!" Moment (Curation Flow)
1. **Discovery**: User scrolls the hero bento grid in the "Discover" tab.
2. **Detail**: Tap zooms the card into a full-screen Material detail view.
3. **Commit**: Tap "Save to Kitchen" triggers a `.success` haptic and a floating animation.
4. **Transition**: The recipe is logically moved from the `discover` state to the `local` persistence layer.

---

## 5. Development Roadmap (Phases)

1. **Phase 1: Foundation**: API & Persistence Services.
2. **Phase 2: Logic Layer**: ViewModel & State Synchronization.
3. **Phase 3: Visual Polish**: Component Library (Bento Cards, Material Headers).
4. **Phase 4: Composition**: Main Screen assembly (Discover, My Kitchen).
5. **Phase 5: Refinement**: Micro-interactions & Haptics.

---

## 6. Open Questions
- **Offline Reliability**: Do we require local image caching, or is a live URL reload sufficient for the MVP?
- **AI Integration**: Should we reserve space for a "Suggest Ingredient Substitutions" AI feature in the detail view?
