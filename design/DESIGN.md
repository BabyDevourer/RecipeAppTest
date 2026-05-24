# Design System Strategy: The Culinary Gallery

## 1. Overview & Creative North Star
**Creative North Star: "The Sensory Curator"**

This design system is not a utility; it is an editorial experience. Inspired by the tactility of high-end cookbooks and the fluid precision of iOS 17, "The Sensory Curator" moves away from the rigid, boxed-in layouts of traditional recipe apps. We aim to replace the "utility grid" with a "curated gallery" feel. 

By leveraging intentional asymmetry, overlapping high-resolution food photography, and significant white space, we create a sense of breath and luxury. We treat the screen as a physical space where elements have weight, transparency, and depth. This system prioritizes the "soul" of the ingredients over the density of data.

---

## 2. Colors & Surface Logic
The palette is rooted in earthy neutrals, punctuated by a high-energy, gourmand accent.

### The "No-Line" Rule
**Explicit Instruction:** You are prohibited from using 1px solid borders to section content. Traditional "dividers" are a sign of lazy UI. Instead, define boundaries through:
- **Tonal Shifts:** Placing a `surface_container_low` card on a `surface` background.
- **Negative Space:** Using a minimum of `1.5rem` (xl) spacing to denote a change in context.
- **Materiality:** Using background blurs to separate a floating element from the content beneath it.

### Surface Hierarchy & Nesting
Treat the UI as a series of stacked sheets of fine vellum. 
- **Base Layer:** `surface` (#fcf8fb) — The canvas.
- **Sectional Layer:** `surface_container_low` (#f6f3f5) — Used for large grouped content areas.
- **Interactive Layer:** `surface_container_highest` (#e4e2e4) — For cards and active elements that need to feel "lifted."

### The Glass & Gradient Rule
To achieve the "premium" iOS feel, use **Glassmorphism** for navigation bars, floating headers, and quick-action cards.
- **Material:** Apply `surface_container` at 70% opacity with a `backdrop-filter: blur(20px)`.
- **Signature Gradients:** For primary CTAs, do not use a flat hex. Apply a subtle linear gradient: `primary_container` (#FF8A00) to `primary` (#914c00) at a 135-degree angle. This adds "visual soul" and prevents the orange from feeling "cheap."

---

## 3. Typography: Editorial Authority
We use a dual-type system to balance personality with extreme legibility.

- **The Voice (Plus Jakarta Sans):** Used for `display` and `headline` levels. This font provides a modern, slightly geometric warmth that feels custom. Use `display-lg` (3.5rem) with tighter letter-spacing (-0.02em) for hero recipe titles to create an authoritative, magazine-style header.
- **The Engine (Inter):** Used for `title`, `body`, and `label` levels. Inter provides the "Native" feel and ensures that complex cooking instructions are legible even in low-light kitchen environments.

**Hierarchy Note:** Always maintain a high contrast between the headline and the body. If a title is `headline-lg`, the sub-text should be `body-sm` to create a sophisticated, unbalanced look that feels intentional.

---

## 4. Elevation & Depth: Tonal Layering
Traditional drop shadows are forbidden. We move toward **Ambient Occlusion**.

- **The Layering Principle:** Depth is achieved by "stacking." A `surface_container_lowest` card placed on a `surface_container_high` section creates a natural lift.
- **Ambient Shadows:** When an element must float (e.g., a "Start Cooking" FAB), use a multi-layered shadow.
    - **Color:** A 5-8% opacity version of `on_surface` (#1b1b1d) mixed with a hint of `primary`.
    - **Specs:** Blur: 40px, Y-Offset: 12px. It should look like a soft glow, not a dark smudge.
- **The "Ghost Border" Fallback:** In Dark Mode or high-glare situations where accessibility is at risk, use a "Ghost Border": `outline_variant` (#ddc1ae) at **15% opacity**. It should be felt, not seen.

---

## 5. Components

### Cards (The "Material" Card)
- **Background:** `surface_container_lowest` (Light Mode) or `surface_container` with blur (Dark Mode).
- **Radius:** `xl` (1.5rem) for main recipe cards; `lg` (1rem) for secondary info.
- **Spacing:** `1.5rem` internal padding.
- **Rule:** Never use dividers inside a card. Use `title-md` and `body-sm` typography to separate the recipe name from the prep time.

### Buttons
- **Primary:** Gradient-filled (#FF8A00 to #914c00), `full` (9999px) roundedness, `on_primary` (#ffffff) text. Use `label-md` for button labels to keep them sharp and professional.
- **Secondary:** Transparent background with a `Ghost Border`.
- **Tertiary:** Text only, using `primary` (#914c00) for high-intent actions.

### Input Fields
- **Style:** Understated. No full-box stroke. Use a `surface_container_high` background with a `DEFAULT` (0.5rem) corner radius.
- **States:** On focus, the background shifts to `surface_container_highest` and the label (using `label-sm`) moves to `primary` (#914c00).

### Chips (Ingredient & Filter)
- **Selection Chips:** Use `secondary_container` with `on_secondary_container` text for active states.
- **Shape:** `full` (pill shape).
- **Interaction:** A subtle 2% scale-down on press to mimic a physical button click.

---

## 6. Do's and Don'ts

### Do:
- **Embrace White Space:** If you think there is enough padding, add 8px more.
- **Asymmetric Imagery:** Bleed food images off the edge of the screen or overlap them slightly with glassmorphic cards.
- **Native Transitions:** Ensure all state changes use a 300ms "Spring" easing to mimic iOS system behavior.
- **Tonal Contrast:** Use `surface_dim` for background areas you want the user to "scroll past" quickly.

### Don't:
- **Don't use 100% Black:** Even in dark mode, use the `surface` and `surface_container` tokens to maintain a "deep charcoal/ink" premium feel.
- **Don't use standard Dividers:** Never use a line to separate ingredients in a list. Use vertical padding and `body-md` typography.
- **Don't use High-Contrast Shadows:** If the shadow is clearly visible as a shape, it is too heavy. It should be an "aura" of depth.
- **Don't Overcrowd:** A single screen should ideally focus on one primary action or story. If the screen feels busy, move elements to a "Thin Material" glass overlay.