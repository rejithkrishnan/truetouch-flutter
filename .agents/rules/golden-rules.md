---
trigger: always_on
glob: "**/*.dart"
description: Core design and interaction principles for the TrueTouch application.
---

# 🧸 TrueTouch Golden Rules

All code and UI changes must adhere to the following design philosophy to maintain a premium, sensory-friendly experience for children.

## 🌟 1. Sensory-Friendly Design
- **Color Palette**: Use only the approved "Nursery Palette" for all UI elements:
  - **Golden Sunbeam** (`0xFFFFCC4D`): Primary accents, shimmers, and success text.
  - **Soft Coral** (`0xFFFF7373`): Primary highlights and labels.
  - **Soft Mint** (`0xFF73D999`): Success states and secondary highlights.
  - **Soft Sky** (`0xFF73A6FF`): Navigation and inactive states.
  - **Soft Lavender** (`0xFFBF8CE6`): Category headers.
  - **Soft Peach** (`0xFFFF9966`): Secondary background tints.
  - **Splash Background** (`0xFFF1D7C0`): Primary page/scaffold backgrounds.
- **Calmness First**: UI should feel peaceful. Use soft gradients and rounded corners (minimum 14px, standard 24px).
- **Night-Time / Bedtime Theme**: For calming night modules (such as **Starry Sky**), pair deep midnight-indigo gradients (`0xFF070B1E`–`0xFF1B1F4A`) with soft, translucent moonlit pastel accents (avoiding harsh neons), a subtle semi-transparent illustrated horizon/nebula backdrop, and live procedural starfield/parallax layers.
- **Module Icon & Tactile Quiet-Book Aesthetic**: Every Home Hub module icon (`assets/modules/<module_id>/icon.png` or `.webp`) MUST follow the unified **hand-held knitted/ribbed cloth quiet-book** visual formula:
  - **Composition & Framing**: Top-down photograph of a gentle hand (bottom-left) holding a square, puffy, soft knitted/ribbed cloth baby quiet-book tilted slightly over a softly blurred chunky-knit pastel blue & peach nursery rug with blurred wooden blocks in the background.
  - **Typography**: Puffy, rounded stitched-felt title lettering at the top of the book cover.
  - **Color & Theme Differentiation**: Only the knitted fabric cover color (e.g., cream, sage-mint, midnight-indigo, misty sky-blue, pastel-peach), stitched felt outline color, and sewn-on tactile charms (felt, plush, wood, or glass/resin accents) change to reflect the module's theme.

## ✨ 2. Micro-Interactions & Rewards
- **Interactive Feedback**: Every user tap must provide tactile or visual feedback (confetti, scaling, or haptics).
- **Standardized Animation**: Use the **`PremiumAnimatedText`** widget for all animated text elements. It ensures consistent:
  - Per-character staggered entrance.
  - Looping Bobbing (`AnimationType.bobbing`) for titles.
  - **Dancing Drift**: Combine `AnimationType.bobbing` and `hasDrift: true` for interactive cards to create an organic, rhythmic wave.
  - Golden Sunbeam shimmer effects.
- **Animation Persistence**: All idle animations (Breathing, Drifting, Swaying) MUST be implemented using `StatefulWidgets`.
  - Random values (duration, scale, tilt) must be locked in `initState`.
  - Animations must remain seamless and uninterrupted during parent rebuilds (e.g., when a card is tapped).
- **2D Interactive Modules (Flutter Flame)**: Free-play interactive modules (e.g. **Bubble Pop**, **Starry Sky**) MUST use **Flutter Flame** (`FlameGame`, `HasCollisionDetection`, `TapCallbacks`, particles/shockwaves) for native 60fps physics and rendering, spawning floating targets from the lower playfield (`76%–98%` height) and supporting both **Random** and **In-Order** modes.

## 💎 3. Premium Simplicity (Glassmorphism)
- **Glass Containers**: Use translucent white containers (`alpha: 0.1` to `0.15`) with subtle borders for high-end organization.
- **The Card DNA**: All interactive cards MUST share the same tactical feedback:
  - **Visual**: `borderRadius: 24`, `alpha: 0.15` (Glass), and a standard shadow (`offset: Offset(0, 8)`, `blurRadius: 12`, `alpha: 0.15`).
  - **Responsive Rewards**: Visual rewards (confetti, particle effects) MUST trigger immediately on tap, even if audio is currently locked, to ensure the child feels acknowledged.
- **Typography**: Exclusively use the **Quicksand** font family. Keep labels clean and avoid cluttered interfaces.

## 🔊 4. Audio Sequencing & Sensory Association
- **Sequence Pattern**: When a child interacts with an object, always play the **Voice Name** first, followed immediately by the **Action/Animal Sound**.
- **Timing**: Use a 0ms buffer between clips to ensure tight sensory association between the word and the sound.
- **Volume Policy**: Respect the global `parentalSettingsProvider` volume levels for all sound effects.
- **Layered Soundscapes & Calming Voice**:
  - `AudioService` supports an optional looping ambient layer (`_ambientPlayer` / `_trackAmbientAssets`) that fades, pauses, and scales with the active screen's BGM track.
  - Night-time modules soften `VoiceEngine.speak(...)` per call (`volume: 0.62`, `pitch: 0.92`, `rate: 0.33`) and restore defaults afterward; announcements default to concise single-concept labels (e.g. shape name only) unless expanded in module settings.
- **Offline Multi-Language Speech**: All spoken labels and phrases MUST resolve 100% offline via `LocalizationService` (`assets/data/translations.json`) and on-device `VoiceEngine` locale switching.

## 📳 5. Tactile DNA (Haptics)
- **Standard Haptics**: 
  - Card Tap: `heavyImpact`
  - Success: `mediumImpact`
  - Parental Gate: 100ms pulse loop (`selectionClick`).
- Always respect the `isVibrationEnabled` setting before triggering haptics.

## 🛡️ 6. Child Safety & Parental Control
- **Parental Gate**: Any navigation out of the child zone MUST be protected by the 3-second hold-to-unlock gate. Pressing Settings from within a module passes `targetRoute` through `ParentalGate` to open that module's dedicated settings screen directly.
- **Screen Time**: Adhere to the `screenTimeServiceProvider` limits for all module entry points.

## 🏆 7. Documentation & Continuity
- **Memory Bank Integrity**: Always update the **`DESIGN_SYSTEM.md`** (Memory Bank) to track all architectural, design, or behavioral changes in the app. This ensures the sensory DNA and technical standards are preserved for all future development.
- **Jira Tracking**: Always keep Jira (`TT` project) updated throughout development — create/move the ticket to **In Progress** when starting work, reference the `TT-<id>` key in branch names and commit messages, post a comment summarizing the implementation plan, key design/architecture decisions, and verification results, and transition the ticket to **Done** once merged.

## 🚫 8. No Graphify Tooling
- **Strict Prohibition**: NEVER run, invoke, or configure Graphify (or the graphify skill/commands) in this repository.
- Do NOT generate any `graphify-out/` or related cache files.
- Codebase exploration must be done directly through standard file viewing and search tools (`view_file`, `grep_search`, `list_dir`).
