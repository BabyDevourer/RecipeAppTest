# Progress Log

## 2026-04-13

### Implemented

- Replaced the old search-in-view-model approach with a dedicated search stack:
  - `SearchQuery`
  - `SearchPlanner`
  - `SearchCoordinator`
  - `SearchRanker`
  - `SearchLogger`
- Added source metadata and capability-based search adapters for:
  - TheMealDB
  - TheCocktailDB
  - DummyJSON
  - TacoFancy
  - Curated fallback recipes
- Added query normalization for:
  - punctuation cleanup
  - singularization
  - ingredient synonym mapping
  - cuisine/category alias detection
- Extended `Recipe` with source trust, source names, match reasons, and matched terms for ranking plus UI explanations.
- Refactored `RecipeManager` so it now:
  - builds structured search queries
  - caches query results
  - exposes search diagnostics and zero-result suggestions
  - handles include/avoid ingredient filters
- Updated Discover UI to show:
  - ingredient include/avoid chips
  - partial-result diagnostics
  - recovery suggestions when no recipes are found
- Updated the filter sheet with ingredient-aware search fields.
- Updated result presentation with:
  - source trust badges
  - result reason labels
- Added a root `README.md` that reflects the actual project and this search-first release.
- Added a Swift test target and search-focused tests.

### Validated

- `xcrun swiftc -typecheck -module-cache-path .build/clang-module-cache -module-name RecipeHubCore RecipeHub/Models/Ingredient.swift RecipeHub/Models/RecipeCategory.swift RecipeHub/Models/Cuisine.swift RecipeHub/Models/SearchModels.swift RecipeHub/Models/Recipe.swift RecipeHub/Services/APIKeys.swift RecipeHub/Services/PersistenceService.swift RecipeHub/Search/SearchNormalizer.swift RecipeHub/Search/SearchPlanner.swift RecipeHub/Search/SearchRanker.swift RecipeHub/Search/SearchLogger.swift RecipeHub/Search/SearchCoordinator.swift RecipeHub/Search/RecipeSources.swift`
  - Result: passed

### Attempted But Blocked

- `swift build`
  - Blocker: host-side package validation routes through a macOS path and reports existing platform-availability noise for the SwiftUI app target.
- `SWIFT_MODULECACHE_PATH=.build/modulecache CLANG_MODULE_CACHE_PATH=.build/clang-module-cache swift build`
  - Blocker: this gets past the sandbox cache-path issue and reaches real compilation, but it still builds against the macOS host toolchain. The iOS-only SwiftUI app target then fails with platform-availability errors like `@Environment`, `@Observable`, and `UIColor` not being available for the inferred macOS target.
- `xcodebuild -scheme RecipeHub -destination 'generic/platform=iOS Simulator' -derivedDataPath build/DerivedData build`
  - Blocker: the repo does not currently expose an Xcode project/workspace/package flow that `xcodebuild` accepted in this environment.
- Full iOS SDK typecheck of all Swift files
  - Blocker: Observation macros require a plugin server that the current sandbox could not start reliably.

### Avoid Repeating

- Use direct `swiftc -typecheck` on the Foundation-only search files for fast syntax validation before attempting full app builds.
- Do not trust plain `swift build` output here as an app-level signal until the package/build setup is aligned with the iOS app target.
- Do not treat `swift build` with local module-cache overrides as a successful app build. It only proves the manifest can load in-sandbox and still compiles the package as a host-side macOS build.
- Do not retry `xcodebuild ... -scheme RecipeHub ...` from the repo root until the project exposes an actual Xcode project, workspace, or package configuration that `xcodebuild` can discover.
- If the next pass needs full simulator validation, start by deciding whether to add a proper Xcode project/workspace or a clean package-aware iOS build path.
