# 🧸 TrueTouch Design System & Memory Bank

Welcome to the **TrueTouch Memory Bank**. This document is the single source of truth for the entire application. It documents our architecture, design language, sensory philosophy, and technical standards.

---

## 🚀 1. Project Core & Tech Stack

TrueTouch is built as a high-end, sensory-friendly educational platform for children.

-   **Framework**: Flutter (Targeting iOS/Android/Tablet).
-   **State Management**: `flutter_riverpod` (AsyncNotifier, Provider patterns).
-   **Navigation**: `go_router` (Declarative routing).
-   **Audio Engine**: `just_audio` (Low-latency playback).
-   **Animation Engine**: `flutter_animate` (Centralized via `PremiumAnimatedText`).
-   **Persistence**: `shared_preferences` (Settings & Progress).

### Directory Structure
We follow a **Feature-Sliced** organization:
-   `lib/core/`: Application-wide services, routing, and themes.
-   `lib/data/`: Models, repositories, and mock data.
-   `lib/features/`: Independent modules (Home, Board Book, Sound Match).
-   `lib/shared/`: Reusable widgets used across multiple features.

---

## 🏗️ 2. Architectural Patterns

### Global Services
Located in `lib/core/services/`, these are accessed via Riverpod providers in `lib/core/providers.dart`:
-   **`AudioService`**: Manages VO/SFX buffers and volumes.
-   **`VoiceEngine`**: On-device `flutter_tts` wrapper supporting dynamic runtime language switching (`setLanguage`).
-   **`LocalizationService`**: Offline curated translation lookup (`assets/data/translations.json`) for 16 languages (English, Hindi, Bengali, Telugu, Marathi, Tamil, Malayalam, Chinese, Spanish, Arabic, French, Portuguese, Russian, Indonesian, German, Japanese) covering all 265 items, 14 categories, and spoken phrases.
-   **`ProgressService`**: Persists star ratings and engagement stats.
-   **`HapticService`**: Centralized tactile feedback engine.
-   **`ScreenTimeService`**: Monitors session duration and triggers lockout.

### Persistence Strategy
-   **Settings**: Persistent flags (vibration, voice enabled, max screen time).
-   **Board Book Progress**: Keyed by `moduleId_itemId` to track tap engagement and star ratings.
-   **Sound Match Scoring**: Keyed by `sm_stars_<categoryId>` (1–3 stars based on accuracy).

### Audio Lifecycle Pattern (CRITICAL)
When a `ConsumerStatefulWidget` hosts a game screen:
1.  **Cache service refs in `initState()`**: `_audio = ref.read(audioServiceProvider)` — `ref` is invalid by `dispose()` time.
2.  **Stop audio in `dispose()`**: Call `_voice.stop()` and `_audio.cancelSequence()` using the cached refs.
3.  **Use `_disposed` flag in providers**: Set `_disposed = true` in `ref.onDispose()`. Guard **every** `speak()`, `playSound()`, and `Future.delayed` callback with `if (_disposed) return;`.
4.  **Call stop in `ref.onDispose()`**: The provider's `ref.onDispose()` also calls `voiceEngine.stop()` and `audioService.cancelSequence()` to cut currently-playing audio immediately.
5.  **App Background Lifecycle (`TrueTouchApp`)**: `TrueTouchApp` observes `WidgetsBindingObserver` and calls `audioService.pauseForBackground()` on `paused` / `hidden` / `detached` (pausing BGM and stopping active SFX/TTS) and `audioService.resumeFromBackground()` on `resumed` (fading BGM back in if music is enabled).

### `autoDispose` for Game Providers
All game providers (Sound Match, future modules) MUST use `AsyncNotifierProvider.autoDispose`. This ensures timers and state are destroyed the instant the child leaves the screen.

---

## 🌟 3. Sensory Philosophy
-   **Calmness First**: Use soft, nursery-inspired colors. Avoid harsh primary colors or high-contrast vibrations.
-   **Micro-Rewards**: Every intentional tap provides immediate sensory feedback (confetti, scale, or haptics).
-   **Premium Simplicity**: Use clean, modern typography (Quicksand) and translucent "glassmorphism" to professionalize the experience.

---

## 🎨 4. Branding & Tokens

### The Nursery Palette
| Color Name | Hex Code | Purpose |
| :--- | :--- | :--- |
| **Splash / Background** | `#F1D7C0` | Primary Scaffolds. |
| **Golden Sunbeam** | `#FFCC4D` | **Premium Accents**, Shimmers, Success. |
| **Soft Coral** | `#FF7373` | UI Highlights, Card Labels. |
| **Soft Mint** | `#73D999` | Success states. |
| **Soft Sky** | `#73A6FF` | Navigation & Inactive states. |
| **Soft Lavender** | `#BF8CE6` | Category headers. |
| **Translucent White** | `0.1 - 0.15 Alpha` | Glass containers & Panels. |

### Typography & Corners
-   **Font**: Google Fonts: **Quicksand** (Weights: 500 to 900).
-   **Standard Radius**: `24px` for cards, `14px` for settings tiles.
-   **Secondary Radius**: `32px` for large home sections.

### Module Icon Theme Standard (Tactile Quiet-Book Series)
All Home Hub module icons (`assets/modules/<module_id>/icon.{png,webp}`) MUST share a cohesive **hand-held knitted cloth quiet-book** aesthetic:
-   **Fixed Structure & Framing**: Top-down photo of a hand on the bottom-left holding a puffy, slightly tilted square ribbed/knitted fabric baby book over a blurred chunky-knit pastel blue and peach nursery rug with soft wooden blocks in the background.
-   **Cover Title**: Puffy, rounded stitched-felt lettering across the top of the cover.
-   **Allowed Variations**: Each module customizes its **knitted cover color** (`Board Book`/`Sound Match`: warm cream; `Bubble Burst`: sage mint; `Starry Sky`: twilight indigo; `Musical Raindrops`: misty sky-blue; `Baby Piano`: pastel peach) and **sewn-on tactile charms** (plush, felt, wood, or glass/resin).

---

## ✨ 5. Standardized Interactive Atoms

### 1. Premium Animations (`PremiumAnimatedText`)
Mandatory for all text. Located in `lib/shared/widgets/premium_animated_text.dart`.
-   **`bobbing`**: Rhythmic vertical wave for titles.
-   **`drifting`**: Organic wandering for scene objects.
-   **`Dancing Drift`**: Combined `bobbing` + `hasDrift` for maximum engagement.

### 2. Tactile DNA (Haptics)
-   **Card Tap (`ContentCard`)**: `vibrate()` (`HapticFeedback.vibrate()`) on `onTapDown`, plus `heavyImpact` for general card taps.
-   **Success**: `mediumImpact`.
-   **Parental Gate**: 100ms `selectionClick` pulse.

### 3. Unified Card DNA
All interactive items (Content Cards, Activity Cards, Game Tiles) must adhere to:
-   **Background**: `Colors.white.withValues(alpha: 0.15)` (Glassmorphism).
-   **Border**: `1px` white border at `0.2` alpha.
-   **Rounding**: `radius: 24px`.
## 🍭 Sensory Reward System

-   **Confetti Sprays**: Used exclusively for success states and interactive "Showers."
-   **Hold-to-Shower**: Confetti now supports sustained interaction. Holding a card "showering" the screen, while a quick tap provides a guaranteed **250ms burst**.
-   **Visual Response Priority**: Confetti triggers MUST happen on `onTapDown` and are **un-gated** by audio sequences. This ensures the child always feels the app is responsive, even if they tap while a word is being spoken.
-   **No More Bounce**: The 0.9 scale "button press" has been removed to maintain the "Glass Sheet" aesthetic and reduce visual clutter during rapid interactions.

## 🔡 Typography (100% Offline)

-   **Primary Font**: **Quicksand** (Google Fonts family).
-   **Bundled Strategy**: All font weights (Regular, Medium, Bold) are bundled locally in `assets/fonts/` and registered in `pubspec.yaml`.
-   **No Network Dependency**: The app theme uses native `fontFamily` registration. This ensures the sensory look is preserved in airplane mode and prevents "fallback font flickering."

## 🎬 Animation Atoms & Persistence

-   **Idle Animations**: Breathing, Swaying, and Floating must be implemented using `StatefulWidgets`.
-   **State Locking**: Randomized parameters (duration, scale, variance) must be locked in `initState`. This prevents visual "jumps" when a parent widget rebuilds (e.g., during a tap).
-   **Persistent Drifting**: All labels use `PremiumAnimatedText` with `hasDrift: true` for organic, asynchronous movement.
-   **Dynamic Achievement Colors**: Trophies and success overlays use themed colors:
    -   **Individual Mastery**: Trophy color matches the mastered card's nursery background.
    -   **Category Completion**: Trophies cycle through the nursery palette based on category index.
    -   **Sound Match**: Uses `Soft Mint` for victory states to reinforce success.

## 🛠️ Engineering & Production

-   **Splash Immersive**: Assets must use "Safe Margin" designs to accommodate diverse screen aspect ratios without cropping text.
-   **Android Manifest**: Release manifest declares only `VIBRATE` (no `INTERNET` permission) to keep the app strictly offline for Google Play Families compliance; debug builds retain `INTERNET` via `src/debug/AndroidManifest.xml`.
-   **Kotlin Stack**: Project uses Kotlin DSL (`.kts`) and targeting Java 17 for modern standard compatibility.

---

*Updated: May 1, 2026 - Audio Lifecycle, Swipe Threshold & Sound Match Polish Pass.**

---

## 🔊 6. Audio Sensory Association
We follow a strict sequence to build sensory understanding:
1.  **Voice (Name)**: Speak the word clearly.
2.  **Sound (Action)**: Play the corresponding action/animal sound.
-   **Buffer**: **0ms** delay between clips for tight neural association.
-   **Context**: VO always respects the `parentalSettingsProvider` level.

---

## 💾 7. Data Layer Schemas

### Models (`lib/data/models/`)
-   **`Module`**: Top-level entry (Name, Icon, Route).
-   **`Category`**: Group of items (Name, Image).
-   **`ContentItem`**: The atomic learning unit.
    -   `voicePath`: Recording of the word.
    -   `soundPath`: Recording of the action/effect.

---

## 🛡️ 8. Child Safety, Auto-Lock & Parental Controls
-   **Auto Kiosk Lock on Launch**: App automatically requests OS-level screen pinning / kiosk mode (`startKioskMode()`) on Home startup to prevent toddlers from escaping to the home screen or status bar.
-   **Back Gesture Suppression (`PopScope`)**: Home screen is guarded with `PopScope(canPop: false)` so hardware back button or edge swipes cannot exit the app.
-   **Hold-to-Exit (`HoldToExitButton`)**: Located in the bottom-left corner of the Home screen. Requires a 3-second continuous hold. Displays an **expand-and-fade heartbeat ripple animation** radiating from 52px to 125px (well beyond the user's thumb) accompanied by an unobstructed outer progress halo (76px diameter) and 450ms rhythmic haptic pulses. When completed, it unpins the screen (`stopKioskMode()`) and cleanly terminates the app (`SystemNavigator.pop()`).
-   **Parental Gate**: 3-second hold required on the settings gear icon to access the Parent Menu.
-   **Screen Time**: Automatically redirects to the Parental Menu when the daily limit (set by `ScreenTimeService`) is reached.

---

## 📦 9. Shared Widget Inventory
-   **`BreathingWidget`**: Subtle scale-loop for interactive elements.
-   **`PremiumAnimatedText`**: Standardized text motion.
-   **`CategoryCelebrationOverlay`**: Full-screen confetti and star reward logic.
-   **`VolumeSliderTile`**: Premium settings slider.

---

## 🎮 10. Feature Modules

### **HomeScreen (Home Hub)**
-   Displays the "Module Grill" (Board Book, Sound Match, etc.).
-   Features the Premium Greeting (`PremiumAnimatedText` with Shimmer).
-   Displays a Golden Sunbeam (`#FFCC4D`) badge on the Board Book `ActivityCard` showing the total Board Book image count.

### **Board Book**
-   Interactive "Flashcard" style learning.
-   Supports category-based swiping, per-item star progress, and a `Total Images` `StatChip` in `BoardBookSettingsScreen`.
-   **Curated White-Background Catalog (14 Categories, 265 Total Items)**:
    -   `farm_animals` (15), `wild_animals` (20), `vehicles` (20), `everyday_objects` (20), `nature` (20), `sea_creatures` (20), `fruits` (20), `vegetables` (20), `food_snacks` (20), `musical_instruments` (20), `clothes_wearables` (20), `around_the_house` (20), `toys_play` (15), `bugs_insects` (15).
    -   *Asset Standard*: Every object is isolated on a pure white studio background, centered within 4% tolerance, filling ≥75% of the frame, encoded as WebP.
-   **Toddler Swipe Guard**: Uses `_HeavyPageScrollPhysics` (custom `PageScrollPhysics`) with `dragStartDistanceMotionThreshold: 150.0` to prevent accidental page turns when the child taps a card. Default Flutter threshold is ~18px — we use **150px**.

### **Age-Adaptive Content Architecture**
-   **Granular Age Tagging & Cognitive Archetype Calibration**:
    Every item in `content.json` is tagged with a developmental `min_age` metadata field (Ages 1 to 4/5+).
    -   *Toddler Simplification Principle (Age 1 & 2)*: For toddlers (Age 2), concepts must represent visually distinct archetypes with zero synonym/silhouette collisions:
        -   **Food & Treats**: Only distinct archetypes are shown at Age 1 & 2 (`bread`, `cheese`, `egg`, `milk`, `cookie`, `cake`, `ice_cream`). Confusing visual duplicates such as `sandwich`, `bagel`, `toast`, `waffle`, `croissant`, `pancake`, and `burger` are strictly excluded from Age 2 and deferred to Age 3+.
        -   **Fruits & Vegetables**: Age 2 only displays distinct color/shape silhouettes (e.g. `red_apple`, `banana`, `orange`, `strawberry`, `grapes`, `watermelon` — excluding `green_apple`, `peach`, `plum`). Vegetables strictly feature 4 iconic staples: `carrot` (orange cone), `corn` (yellow cob), `tomato` (red sphere), `potato` (brown oval).
        -   **Sea & Ocean**: Only 5 unmistakable forms are introduced at Age 2 (`whale`, `sea turtle`, `clownfish`, `starfish`, `crab`), deferring complex or overlapping species (`dolphin`, `seal`, `squid`, `octopus`, `stingray`) to Age 3+.
        -   **Music & Instruments**: Limited to 5 distinct shapes/sounds (`drum`, `bell`, `piano`, `guitar`, `whistle`), deferring lookalikes (`violin`, `recorder`, `horn`) to Age 3+.
    -   *Calibrated Distribution*:
        -   *Age 1 (33 items)*: Foundational first words, core animals, basic food & toys.
        -   *Age 2 (80 cumulative items)*: Distinct, non-overlapping sensory archetypes.
        -   *Age 3 (147 cumulative items)*: Meal items, preschool animals, garden bugs, and instruments.
        -   *Age 4+ (312 cumulative items)*: Full vocabulary, specialized objects, varieties, and advanced nature.
-   **First-Time Onboarding (`ChildOnboardingDialog`)**:
    -   Triggers on first app launch via post-frame callback if `hasCompletedOnboarding` is false.
    -   Presents nursery-themed interactive age cards (1, 2, 3, 4, 5+) and optional child nickname input.
    -   Defaults child age to **2 Years** if skipped or unmodified.
-   **Parental Configuration & Content Moderation (`ContentManagerScreen`)**:
    -   Parents can adjust the learning age anytime in `ParentMenuScreen` under "Child Profile".
    -   Exposes `childAgeProvider` (Riverpod `StateProvider<int>`) backed by `SettingsService`.
    -   Both `boardBookCategoriesProvider` and `soundMatchProvider` automatically filter all active pools by `item.minAge <= childAge`, ensuring the child is never shown content beyond their cognitive stage.
    -   **Parent Content Moderation Hub (`ContentManagerScreen`)**:
        -   Accessible from both `ParentMenuScreen` and `BoardBookSettingsScreen` via "Object & Image Manager".
        -   **Approve / Reject Action**: Parents can toggle individual items on or off with instant visual feedback (Approved green check vs Rejected red block). Rejected items are excluded from both Board Book and Sound Match.
        -   **Granular Age Customization**: Parents can override the `min_age` (1, 2, 3, 4+) for any individual item with instant re-categorization and an "Edited" badge indicator. Tapping again reverts to default.
        -   **Multi-Filter & Search**: Allows real-time search by object or category name, along with category dropdown, approval filter, and age filter chips.
        -   **Audio Preview**: Parents can test item TTS speech directly from the manager row.
        -   **Persistence**: Backed by `SettingsService.rejectedItemIds` and `SettingsService.itemAgeOverrides`, with a "Reset All" confirmation dialog to restore nursery defaults.
    -   **Board Book Object Randomization (`boardBookShuffleObjectsProvider`)**:
        -   Toggle available under `BoardBookSettingsScreen` ("Randomize Objects").
        -   When enabled, flips cards across all enabled categories randomly (e.g. Dog -> Apple -> Drum -> Moon) rather than grouping cards category-by-category.
        -   When disabled, preserves traditional categorical progression.

### **Starry Sky (Shapes & Colors)**
-   **Continuous-Tap Flame Module (`lib/features/starry_sky/`)**: Endless scrolling 3-layer parallax fantasy farmland horizon (with silhouette barn, spinning windmill, glowing farmhouse windows, and rising Golden Sunbeam fireflies) beneath a deep twilight sky with a glowing Crescent Moon, twinkling starfield, and shooting stars.
-   **2D Flame Physics**: Elastic shape-to-shape `CircleHitbox` collisions, radial tap shockwave ripples pushing nearby shapes, organic breeze/buoyancy/damping, dual-layer constellation starburst particles, and empty-sky stardust ripples.
-   **Audio & 16-Language TTS**: 5 C-major pentatonic music-box chimes (`assets/audio/starry_sky/chime1.wav`–`chime5.wav`) paired with localized **Color + Shape** speech (`LocalizationService.shapeLabel`).
-   **Settings (`StarrySkySettingsScreen`)**: Speak Color + Shape toggle, Spawn in Order vs Random toggle, Max Shapes (`3/5/8`), and Drift Speed (`0.5×–1.5×`).

### **Musical Raindrops (Pentatonic Rhythm) — TT-13**
-   **Continuous-Tap Flame Module (`lib/features/musical_raindrops/`)**: Soothing rainy-day nursery window / pastel pond scene with 2-layer parallax clouds, gentle diagonal rain streaks, and a **1D Spring-Mass Wave Pond** (`SpringPondComponent`) with floating lily pads that tilt with local wave slopes.
-   **2D Flame Physics & PBR Optics**: `HasCollisionDetection` with elastic drop-to-drop collisions, sinusoidal breeze sway, velocity squash-and-stretch, PBR-inspired Bezier teardrop rendering (radial subsurface gradient, Fresnel specular crescent, internal caustic glow), crown splash particles, and zero-failure pond plops.
-   **Audio (`PolyphonicAudioPool`)**: 8-voice `just_audio` ring-buffer pool (`polyphonicAudioPoolProvider`) playing C-major pentatonic notes (`C4, D4, E4, G4, A4, C5`) mapped to Nursery Palette colors, plus optional `soft_rain_ambience.wav` BGM (`_trackScale: 0.25`) and debounced Color / Count TTS.
-   **Settings (`MusicalRaindropsSettingsScreen`)**: Voice Feedback Mode (`Music Only` | `Speak Colors` | `Count 1–10`), Raindrop Density (`4 / 6 / 8`), Fall Speed (`0.5×–1.5×`), and Ambient Rain Sound toggle.

### **Baby Piano / Sound Board — TT-7**
-   **Multi-Touch Flame Module (`lib/features/baby_piano/`)**: Warm sunlit Splash Cream (`#F1D7C0`) stage with floating dust motes, an upper 2D physics performance stage (`BouncingCharacterComponent`), and an 8-key chunky Nursery Palette keyboard (`PianoKeyboardComponent`).
-   **Spring-Damper Keys & PBR Shading**: Critically-damped spring press physics (`PianoKeyComponent`), 24px rounded corners, top beveled rim highlight, satin sheen (plus wood-grain & vibrating brass pins in Xylophone mode), compressing AO shadow, and additive emissive bloom (`BlendMode.plus`).
-   **Multi-Touch & Glissando**: Per-pointer tracking (`Map<int, int>`) for simultaneous chords and finger-slide glissando across **Piano**, **Xylophone**, and **Animal Orchestra** modes (reusing Board Book animal sounds).
-   **Settings (`BabyPianoSettingsScreen`)**: Scale Mode (`Pentatonic (Recommended)` vs `Full C-Major`), Show Note Labels toggle, Speak Animal Names toggle, and Default Instrument Mode.

### **Sound Match**
-   **Core Gameplay**: A grid matching game where children identify objects based on their sounds.
-   **Difficulty Scaling**:
    -   **Beginner**: 2 choices.
    -   **Expert**: 4 choices (default).
-   **Category Label**: A `PremiumAnimatedText` (bobbing) at the bottom of the game screen shows the active category name, or "✨ Random Category" in Random mode.
-   **Parental Customization (Settings Screen)**:
    -   **Random Mode toggle** (SwitchListTile): Draws from all categories combined.
    -   **Multi-select category checkboxes**: Rotates through selected categories on each new level. At least one category is always enforced (last checkbox is disabled).
    -   **`_suppressNextPrompt` flag**: Settings changes reload the level silently — no voice plays from the settings screen.
-   **Scoring (Accuracy Stars)**:
    -   **3 Stars**: Perfect match (0 mistakes).
    -   **2 Stars**: 1 mistake.
    -   **1 Star**: 2+ mistakes.
    -   Best score is persisted per category via `ProgressService.recordSoundMatchResult()`.
    -   Stars are always visible in settings (hollow if unplayed), even in Random Mode.
    -   Scores are recorded even in Random Mode — the target's category is identified automatically.
-   **Call to Action (CTA)**: Automated 12-second idle timer replays the prompt. Timer resets on every tap.
-   **Audio Lifecycle**: Uses `_disposed` flag pattern. All audio stops immediately on back/home navigation.
-   **Audio Sequencing**: "Identify this sound" (once per level) → [Target Sound] → [Correct Tap] → [Name TTS] → [Object Sound] → "Great job!"

---

*Updated: December 17, 2026 - Curated 265-item Board Book catalog, image count UI, tactile vibration on tap, and offline release manifest.*

