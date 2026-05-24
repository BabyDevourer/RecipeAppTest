<div align="center">
  <img src="assets/logo.png" alt="Recipe Hub Logo" width="200"/>
  <h1>Recipe Hub</h1>
  <p><strong>A modern, cross-functional cooking companion built with SwiftUI and Swift.</strong></p>

  [![Swift Version](https://img.shields.io/badge/Swift-5.10+-orange.svg)](https://developer.apple.com/swift/)
  [![Platform](https://img.shields.io/badge/Platform-iOS%20|%20macOS-blue.svg)](https://developer.apple.com/swiftui/)
  [![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
</div>

---

Recipe Hub is a dual-purpose mobile application that bridges the gap between online culinary discovery and personal kitchen management. Whether you're searching for your next favorite meal from global APIs or documenting your own secret family recipes, Recipe Hub provides a seamless, high-performance experience.

> [!IMPORTANT]
> This project follows the **MVVM (Model-View-ViewModel)** architectural pattern to ensure clean separation of concerns and scalable code management.

## 🌟 Key Features

### 🔍 Discover (Networking)
Browse a vast collection of recipes fetched in real-time from professional REST APIs. 
- **Async/Await**: High-performance networking using `URLSession`.
- **Search & Filter**: Real-time filtering using SwiftUI `TextField` and `@State`.
- **Global Content**: Integrated support for JSON-based meal databases.

### 🍳 My Kitchen (Persistence)
A dedicated space to manage your personal cookbook.
- **Recipe Creator**: Intuitive `Form` design for adding ingredients and instructions.
- **Local Persistence**: All personal recipes are stored permanently using `Codable` and `FileManager`.
- **Offline Access**: Your kitchen is always open, even without an internet connection.

### 📱 Premium Interface
Built entirely with **SwiftUI**, featuring:
- **NavigationStack**: Deep linking and smooth transitions.
- **Dynamic Lists**: Swipe-to-delete functionality and list-based layouts.
- **State Management**: Reactive UI powered by `@State`, `@Binding`, and `@Published`.

## 🏗 Architecture & Tech Stack

Following the curriculum in `REFS.md`, the app is structured as follows:

| Component | Technology / Concept |
| :--- | :--- |
| **Language** | Swift (Statics, Optionals, Enums) |
| **UI Framework** | SwiftUI (Declarative UI) |
| **Networking** | `URLSession` + `JSONDecoder` |
| **State Management** | `@StateObject`, `@ObservedObject`, `@Published` |
| **Storage** | `FileManager` + `JSONEncoder` |
| **Layout** | `HStack`, `VStack`, `ZStack`, `Spacer` |

## 🚀 Getting Started

### Prerequisites
- **Xcode 15.0+**
- **iOS 17.0+** or **macOS Sonoma**

### Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/tonyphan/recipe-hub.git
   ```
2. Open `RecipeHub.xcodeproj` in Xcode.
3. Build and run on your preferred simulator or device.

## 🛠 Project Structure

```text
RecipeHub/
├── Models/           # Data structures (Recipe, Ingredients)
├── Views/            # SwiftUI Declarations (HomeView, DetailView, FormView)
├── ViewModels/       # Logic & Networking (RecipeViewModel)
├── Services/         # Persistence & API Helpers
└── Assets/           # Local images and icons
```

---

*This project is built as part of the Swift & SwiftUI Masterclass (Học phần 1-7).*
