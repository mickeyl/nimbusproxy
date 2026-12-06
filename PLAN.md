# NimbusProxy menu bar app implementation plan

## Goal

Turn the working `nimbusproxy` command-line prototype into a small, personal
macOS menu bar app for SteelSeries Nimbus and Nimbus+ controllers. The app is
intentionally narrow: it maps controller inputs to keyboard keys for games and
apps that only understand a keyboard. It is not a general mouse, macro, MIDI,
or per-app automation mapper.

The default profile remains tailored to the friend's keyboard-controlled web
game:

- D-pad and left stick: arrow keys
- A: Space/fire
- X: 1/light
- Y: 2/marker

## Product decisions

1. **Menu bar agent**: `LSUIElement`, no Dock icon. The menu shows connection,
   permission and enablement state, profile selection, the mapping window, and
   Quit.
2. **Mapping window**: a compact SwiftUI dialog opened from the menu. It shows
   a Nimbus+ product image, the active profile name and note, connection and
   permission state, and editable mappings.
3. **Editable mappings**: every mapping row has input, output key, enabled
   state, repeat behavior, display name, and note. Profiles also have a name
   and note. Add, duplicate-ish editing by changing rows, delete, create,
   rename, duplicate, and delete profiles.
4. **Default profile**: seeded on first launch only. User edits are never
   overwritten by later launches.
5. **Persistence**: durable profile data lives as JSON in
   `~/Library/Application Support/NimbusProxy/profiles.json`. UI state and the
   selected profile ID are separate preference values.
6. **Keyboard output**: key events are posted through `CGEvent` exactly like
   the verified CLI. The app checks and requests macOS event-posting
   permission and explains the Accessibility setting in the UI.
7. **Input parser**: keep the verified raw-HID implementation. The original
   Nimbus pressure-sensitive report remains supported with the strongest-D-pad
   conversion; Nimbus+ uses the verified 8-byte report layout.
8. **CLI remains**: the existing `nimbusproxy` CLI stays as a diagnostic and
   power-user interface. Shared input/output logic remains in the SwiftPM
   `NimbusProxyCore` package.
9. **License**: source code is MIT. The official Nimbus+ press image remains
   copyrighted by SteelSeries and is explicitly not relicensed; it is bundled
   only for product identification in this personal project.

## Architecture

### Existing package

Keep the current SwiftPM layout:

- `Sources/NimbusProxyCore`: input parsing, HID monitoring, keyboard emission,
  mapping primitives, profile model/store.
- `Sources/nimbusproxy`: existing CLI.
- `Tests/NimbusProxyCoreTests`: parser, mapper, persistence and migration
  tests.

Refactor the fixed `OutputKey` enum into a layout-independent `KeyboardKey`
value type so profiles can store arbitrary macOS virtual key codes. Preserve
the CLI's default behavior through compatibility construction.

Add these core types:

- `KeyboardKey`: stable identifier, Carbon virtual key code, display title,
  default repeat behavior.
- `ControllerInput`: one enum covering D-pad directions, left-stick directions,
  face buttons, shoulders, triggers, stick clicks, Select, Start and Home.
- `InputMapping`: input, key, enabled, repeat, user name, user note.
- `MappingProfile`: identity, name, note, ordered mappings.
- `ProfileLibrary`: active profile ID plus profiles; Codable JSON.
- `ProfileStore`: atomic load/save in Application Support, first-run seeding,
  corruption backup.
- `ProfileMapper`: converts a controller snapshot to target keyboard keys.

### Xcode app shell

Create `App/` as an XcodeGen project:

- `App/project.yml` is canonical; the `.xcodeproj` is generated and ignored.
- Target: `NimbusProxy`, macOS 14+, bundle ID `de.vanille.NimbusProxy`.
- Dependency: local package product `NimbusProxyCore` plus CornucopiaCore for
  logging.
- `LSUIElement: true`; no app sandbox because cross-app keyboard injection is
  the product purpose and sandboxing is not appropriate for this personal tool.
- Shark-generated `R.L`/`R.I` access, with English and German strings.
- Generated build number from the git commit count when the directory becomes
  a git repository; harmless fallback otherwise.

### App composition

Small, single-purpose files:

- `NimbusProxyApp.swift`: app entry and menu-bar scene support.
- `MenuBarController.swift`: status item, menu construction, window opening,
  permission actions and quit.
- `AppModel.swift`: observable application state, profile selection, proxy
  enablement, permission refresh, runtime ownership.
- `ProxyEngine.swift`: thin app-side adapter around `NimbusProxyCore` runtime.
- `MainWindowController.swift`: one mapping window that hides on close while
  the menu bar agent keeps running.
- `ContentView.swift`: dialog layout.
- `ProfileEditorView.swift`: profile metadata editing and profile actions.
- `MappingListView.swift` and `MappingRowView.swift`: editable rows.
- `KeyCaptureButton.swift`: AppKit-backed key capture control using physical
  key codes, not characters, so arrows/space/digits work layout-independently.
- `ControllerInput+Localization.swift`: localized display names.
- `Theme.swift` and `Metrics.swift`: semantic typography/spacing roles.
- `HIG.md`: design-system notes synchronized with those tokens.

### Visual design

- Follow the system appearance; support Light and Dark through semantic
  colors.
- Use a calm utility layout rather than a marketing surface.
- The official press render `NimbusPlus.jpg` appears in the mapping dialog and
  README. It is scaled/cropped as a wide product banner.
- Status icon: SF Symbol `gamecontroller` as a template image.
- Semantic system colors only; no custom one-off color constants in views.
- Readable dense layout: fixed-width input/key columns, flexible name/note
  text fields, visible enable/repeat controls, clear destructive actions.

## UX copy and localization

Ship English and German strings from the start. All static UI copy goes into
`en.lproj/Localizable.strings` and `de.lproj/Localizable.strings`, accessed
through Shark. Profile names and notes are user data and are rendered verbatim.

Important copy:

- permission explanation and button,
- connected/waiting/unsupported states,
- active/inactive proxy states,
- frontmost-app warning,
- original Nimbus versus Nimbus+ support note,
- image copyright attribution in README, not as prominent UI copy.

## Validation plan

1. `swift test` for core parser and mapping regressions.
2. Add tests for:
   - profile default seed,
   - JSON round-trip,
   - unknown-key decoding,
   - input-to-key mapping including stick directions,
   - disabling a mapping,
   - repeat behavior resolution.
3. `make generate` and macOS build through XcodeBuildMCP/xcodebuild.
4. Inspect Shark generation and localization keys in English and German.
5. Launch the app with logging enabled; verify:
   - menu bar item appears,
   - window opens/closes without terminating the agent,
   - profiles persist across relaunch,
   - Nimbus+ connects,
   - dry state and real key injection behave like the verified CLI,
   - keys are released when disabling the proxy or quitting.
6. Visual screenshot review of the dialog in Light and Dark appearances if
   feasible without driving the user's screen; otherwise compile plus focused
   manual inspection by the owner.
7. Keep the CLI's existing browser-verified behavior intact.

## Explicit non-goals

- Mouse movement, clicking, scrolling, macros, MIDI, Shortcut execution,
  per-app profile switching, game library integration.
- App Store release, notarization, automatic updates, analytics, accounts,
  cloud sync.
- Reimplementing a general controller mapper.
- Relicensing SteelSeries product imagery.

## Open risks

1. **Image rights**: the official image cannot be MIT-licensed. The repository
   must state that the image is excluded from the MIT grant. If the project is
   ever published broadly, replacing it with an owner-made photo or original
   illustration is the safer path.
2. **Accessibility permission**: macOS binds trust to the app bundle/path.
   Development builds and `/Applications` installs are distinct permission
   entries; the README must recommend a stable install location.
3. **Original Nimbus hardware**: still unverified here because the available
   controller is a Nimbus+. Its parser is protocol-tested but not hardware-
   verified.
4. **Key capture edge cases**: some keys are reserved by macOS or cannot be
   injected meaningfully. The app stores physical key codes and does not try
   to support modifier-only mappings in v1.
