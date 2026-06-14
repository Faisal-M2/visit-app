# Visit Sharqia — AI Coding Rules

Flutter app (MVVM + Provider, Supabase backend). These rules exist because the
codebase once accumulated 1,000+ line view files and ~12 copy-pasted widgets,
which took a 6-phase refactor (docs/02-architecture/REFACTORING_PLAN.md) to undo. Do not let
that happen again.

## File size & structure (hard rules)

- **One logical unit per file** — one widget (plus its tightly-coupled private
  helpers), one model class, one service. File name matches the main class:
  `EventCard` → `event_card.dart`.
- **No file over ~300 lines.** A view/orchestrator may reach ~400 if the excess
  is genuinely state-owned wiring. If a file grows past the cap, split it
  BEFORE adding more code — never bolt a new widget onto an oversized file.
- **Never define a new widget inside an existing view file** unless it is a
  private helper under ~80 lines used only by that view. Anything bigger or
  shared goes in the feature's `widgets/` folder.
- Every feature mirrors the home layout:
  ```
  features/<name>/
  ├── view/          ← screens (orchestrator + State only)
  ├── viewmodel/
  └── widgets/       ← extracted UI; sections/ and shared/ subfolders if large
  ```

## Reuse before you write (this is where the duplication came from)

Before creating ANY new widget, check whether one of these already fits —
extend it with a param rather than copy it:

- `core/widgets/visit_text_field.dart` — `VisitTextField`: every labeled form
  input (auth, business forms). Has `fillColor`, `maxLines`, `obscureText`,
  `suffixIcon`, `validator`.
- `core/widgets/empty_state.dart` — `EmptyState`: every empty/placeholder
  state (icon/title/subtitle, all styling overridable).
- `core/widgets/section_label.dart` — `SectionLabel`: every heading above a
  section (optional leading icon, style override).
- `core/widgets/visit_chip.dart` — `VisitChip` (selectable pill),
  `VisitMiniChip` (tiny icon+label tag), `VisitFilterChip` (toggleable filter,
  optional icon + accent color).
- `core/widgets/section_title.dart` — `SectionTitle`: themed title row with an
  optional trailing action.
- `features/auth/widgets/social_auth_widgets.dart` — `SocialButtons`,
  `SocialDivider` for any social sign-in UI.
- Also existing: `NetworkImageFill`, `ShimmerLoading`, `NoiseOverlay`,
  `EmptyState`, `RegionPickerSheet`, `AppBarLocationButton/ProfileButton`.

**Never copy-paste a widget between features.** If two features need the same
widget, move it to `core/widgets/` (app-wide) or the feature's
`widgets/shared/` (feature-wide) and parameterize the differences. The unified
widget must be a superset — never drop a variant's param, validation, or style.

## MVVM boundaries (most important architectural rule)

- Widgets are **View-layer only**: they receive data + callbacks via the
  constructor, or read a ViewModel via `context.read/watch<XViewModel>()` for
  display and event delegation.
- Widgets must **never** contain business logic, data fetching,
  service/Supabase calls, or navigation *rules*. Those live in the
  View/ViewModel. (Simple link-outs like `url_launcher` calls owned by a
  widget are acceptable.)
- Payment code (`features/payments/`) is highest-risk: never restructure it
  casually; behavior must stay byte-identical in any refactor.

## Naming

- Don't shadow Material names (`Badge`, `Chip`, `Card`, `Tab`...). Prefix with
  the feature or `Visit`: `HomeBadge`, `VisitChip`, `MapPlaceRow`,
  `TripStopCard`, `AiChatInput`, `AppBarLocationButton`.
- Newly-public widgets always get `super.key` and a one-line `///` doc comment
  saying what it is and where it's used.

## Barrels

- At most **one shallow barrel per feature** (e.g. home's
  `home_content_sections.dart`, models' `data/models/home/home_content.dart`).
- A barrel must never export another barrel. No global `index.dart`. Only
  export what screens actually compose.

## Data layer

- Models: one class per file under `data/models/` (see `data/models/home/`).
- Repositories: interface and implementation in separate files
  (`home_content_repository.dart` vs `mock_home_content_repository.dart`).

## Comments

- Comment the **why**, not the obvious. No `// build the column` noise.
- If a file holds 2+ units, add a banner above each:
  ```dart
  // ─────────────────────────────────────────────────────────────
  // WidgetName — one-line description
  // ─────────────────────────────────────────────────────────────
  ```

## Verification gate (run after every change)

1. `flutter analyze lib/` → must report **0 new issues**.
2. `dart format <only the files you touched>` — never format whole
   directories (it churns unrelated files into your diff).
3. Refactors are pure moves: identical widget trees, styling, params,
   behavior. Commit per file or per logical unit so regressions revert
   trivially.

## Known pre-existing lint debt (don't "fix" in unrelated commits)

- 3 `curly_braces_in_flow_control_structures` infos in
  `features/auth/widgets/auth_form_sheet.dart` (single-line validators).
