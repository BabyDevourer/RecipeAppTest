# Design Strategy - The Sensory Curator

## Emotional Goal
The Recipe Hub is not a utility; it is a **Gallery**. Every interaction should feel like browsing a high-end culinary magazine—tactile, immersive, and visually focused.

---

## 1. The Rule of No-Lines
Standard SwiftUI `Divider()` or 1px solid borders are strictly prohibited.
- **Tonal Separation**: Use `background(Color.surfaceContainerLow)` against `Color.surface` for logic division.
- **Ambient Occlusion**: Use subtle, multi-layered shadows to define edges.
- **Negative Space**: Rely on generous padding (XL: 24pt) to group related content.

---

## 2. Materiality & Glassmorphism
- **Headers**: Fixed headers must use `.ultraThinMaterial` with a 70% opacity white backdrop.
- **Floating Navigation**: The bottom TabBar is a "Liquid Glass" pill floating over a blurred gradient.

---

## 3. The Bento Grid Engine
- **Asymmetric Balance**: Use a 3-column system where Featured Cards span 2 columns and 2 rows.
- **Corner Radius**: Consistent `3XL` (24pt) for all container cards.

---

## 4. Interaction Principles
- **Spring Easing**: All transitions use `.spring(duration: 0.3, bounce: 0.2)`.
- **Haptic Feedback**: 
    - `selection` on chip filter taps.
    - `success` on "Save to Kitchen" confirmation.
