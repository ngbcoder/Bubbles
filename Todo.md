# Bubble Breaker (Ad-Free Flutter Edition) — Todo

> Granular milestone tracker aligned with `design.md`. Kept up to date as work progresses.

---

## Milestone 1: Project Setup & Core Game Engine

### 1.1 Dependencies & Project Structure
- [x] Add `flutter_riverpod`, `shared_preferences`, and `audioplayers` to `pubspec.yaml` and run `flutter pub get`
- [x] Set up folder structure (`lib/models/`, `lib/engine/`, `lib/state/`, `lib/services/`, `lib/ui/`)
- [x] Configure Material 3 dark theme (`#0F172A` Slate 900 background, `#1E293B` Slate 800 surfaces) in `lib/main.dart`

### 1.2 Data Models & Difficulty Configuration
- [x] Define `Difficulty` enum (`easy`: 4 colors, `medium`: 5 colors, `hard`: 6 colors) with display names and `shared_preferences` keys
- [x] Define `CellCoord` value type and bubble color palette constants (Red `#EF4444`/`#FCA5A5`, Blue `#3B82F6`/`#93C5FD`, Green `#22C55E`/`#86EFAC`, Amber `#F59E0B`/`#FDE68A`, Purple `#A855F7`/`#E9D5FF`, Cyan `#06B6D4`/`#A5F3FC`)
- [x] Define immutable `GameState` model (12×10 grid, `score`, `selectedCluster`, `previewPoints`, `difficulty`, `undoSnapshot`, `isGameOver`, `endBonus`, `highScores`, `audioEnabled`, `hapticsEnabled`)

### 1.3 Grid & BFS Cluster Detection Engine
- [x] Implement 12×10 grid generator with random color assignment `0..N-1` (`-1` for empty)
- [x] Implement orthogonal BFS `findCluster(grid, row, col)` returning matching cluster only when `length >= 2`
- [x] Write unit tests for grid generation and BFS cluster detection (corners, edges, singletons, empty cells, multi-cell clusters)

### 1.4 Quadratic Scoring & End-of-Board Bonus
- [x] Implement `calculateClusterScore(int n) => n * (n - 1)`
- [x] Implement end-of-board clearance bonus (`+500` for 0 remaining bubbles, `+250` for 1–4 remaining bubbles, `0` otherwise)
- [x] Write unit tests for quadratic scoring and clearance bonus edge cases

### 1.5 Gravity & Right-Aligned Column Shift Engine
- [x] Implement Phase 1 vertical drop (bubbles fall downward within each column to fill `-1` cells)
- [x] Implement Phase 2 horizontal column shift (empty columns cause all non-empty columns to their left to shift rightward)
- [x] Implement full-grid scan `hasValidMoves(grid)` checking for any adjacent orthogonal matching pairs
- [x] Write unit tests for vertical gravity, right-aligned column shift, and game-over detection

### 1.6 GameController (StateNotifier) & Single-Step Undo
- [x] Implement `GameController` extending `StateNotifier<GameState>` with `newGame`, `setDifficulty`, `tapCell`, `undo`
- [x] Implement two-tap interaction flow (unselected cluster -> highlight & preview; selected cluster -> snapshot, pop, gravity, score, game-over check; empty/singleton -> clear selection)
- [x] Implement single-step undo buffer (restores previous grid & score, then invalidates undo)
- [x] Write unit tests for two-tap flow, single-step undo, difficulty switching, and game-over transitions

---

## Milestone 2: Persistence, Playfield UI & Animations

### 2.1 Local Persistence Manager
- [x] Implement `PersistenceService` using `shared_preferences` for `high_score_easy`, `high_score_medium`, `high_score_hard`
- [x] Persist `audioEnabled` and `hapticsEnabled` toggles locally
- [x] Wire `PersistenceService` into `GameController` initialization and game-over high score updates
- [x] Write unit tests for `PersistenceService` with mock `SharedPreferences`

### 2.2 Single-Screen Portrait Layout & HUD
- [x] Build `AppBar` with title, `Undo` button (disabled when no snapshot), `Difficulty` selector, and `Reset` button
- [x] Build `HUD` bar displaying `SCORE`, live `(+pts)` cluster preview, and `BEST` score for current difficulty
- [x] Build `BottomBar` with `Audio: ON/OFF` and `Haptics: ON/OFF` toggles
- [x] Build `GameOverModal` showing Final Score, clearance bonus breakdown, Personal Best, and `Play Again` primary CTA

### 2.3 Playfield CustomPainter & Touch Hit-Testing
- [x] Build `GameBoardWidget` inside a `10:12` aspect ratio container (`#1E293B` Slate 800, `16dp` corners, `1dp` `#334155` stroke)
- [x] Render bubbles with radial gradients and top-left specular highlights
- [x] Render selected cluster with `1.05x` pulse scale and `2dp` `#FFFFFF` border
- [x] Map tap coordinates accurately to `(row, col)` grid cells

### 2.4 Physics-Based Drop, Shift & Pop Animations
- [x] Track bubble movement and pop transitions between pre-pop and post-gravity grid states
- [x] Implement pop contraction animation for destroyed cluster bubbles
- [x] Implement smooth `Tween` vertical drop and horizontal right-shift animations in `CustomPainter`
- [x] Write widget tests for board rendering, two-tap selection/popping, HUD updates, and game-over modal

---

## Milestone 3: Audio/Haptics Polish & Release Pipeline

### 3.1 Haptic Feedback Integration
- [ ] Trigger `HapticFeedback.selectionClick()` on cluster selection when haptics are enabled
- [ ] Trigger `HapticFeedback.mediumImpact()` on cluster pop when haptics are enabled
- [ ] Verify `Haptics` toggle cleanly enables/disables all haptic calls

### 3.2 Synthesized Pitch-Scaled Audio FX Engine
- [ ] Implement offline WAV byte synthesizer generating short pop tones with pitch scaled dynamically by cluster size
- [ ] Integrate `audioplayers` playback in `AudioService` using in-memory `BytesSource` (zero external assets, zero network)
- [ ] Verify `Audio` toggle cleanly mutes/unmutes playback and disposes player resources properly

### 3.3 Android Privacy & Release Verification
- [ ] Audit `android/app/src/main/AndroidManifest.xml` to ensure zero network/`INTERNET` or tracking permissions are requested in release builds
- [x] Add Obtainium-compatible GitHub Actions release workflow (`.github/workflows/release.yml`)
- [ ] Verify `flutter analyze` and `flutter test` pass with zero warnings or failures
- [ ] Build and verify release APK / AAB (`flutter build apk --release` and `flutter build appbundle --release`)
