# RecipeHub

RecipeHub is a SwiftUI recipe discovery and kitchen-management app. This iteration focuses on a stronger federated search system: one query can now fan out across multiple public recipe sources, merge duplicates, surface better ranking signals, and support ingredient-aware discovery.

## What Changed

- Multi-source search moved out of the view model into a dedicated search stack:
  - `SearchQuery`
  - `SearchPlanner`
  - `SearchCoordinator`
  - `SearchRanker`
- Recipe sources now expose source metadata such as trust tier, supported search modes, and timeout budgets.
- Discover supports ingredient-aware search with include and avoid terms.
- Results carry match reasons and trust badges so users can see why a recipe appeared.
- Zero-result states now suggest recovery searches instead of only showing a dead end.
- Search work is logged through `OSLog` instead of ad hoc console prints.

## Search Sources

The current public-source search flow uses:

- TheMealDB
- TheCocktailDB
- DummyJSON Recipes
- TacoFancy
- Curated fallback recipes

## Project Layout

```text
RecipeHub/
├── App/                App entry point
├── Models/             Recipes, ingredients, search models
├── Search/             Search planner, coordinator, ranker, and source adapters
├── Services/           Persistence and API configuration
├── Theme/              Shared colors and typography helpers
├── ViewModels/         App-facing state containers
└── Views/              SwiftUI screens and components
```

## Validation Notes

- The new Foundation-based search core typechecks successfully with `swiftc`.
- Full package builds in this environment are noisy because the repo is packaged as an iOS app but `swift build` validates against a macOS host path.
- Direct iOS SDK typechecking is also limited here because Observation macros require a plugin server the sandbox cannot start reliably.

See [docs/PROGRESS.md](docs/PROGRESS.md) for the detailed update log and validation history.
