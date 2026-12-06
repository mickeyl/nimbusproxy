# NimbusProxy

NimbusProxy is a small macOS menu bar utility that turns a SteelSeries Nimbus
or Nimbus+ game controller into keyboard input. It exists for games and apps
that only understand a keyboard — especially keyboard-controlled browser games.

![SteelSeries Nimbus+](App/NimbusProxy/Resources/Assets.xcassets/NimbusPlus.imageset/NimbusPlus.jpg)

The default profile is tailored to a friend's web game:

| Controller input | Keyboard output |
| --- | --- |
| D-pad or left stick | Arrow keys |
| A | Space/fire |
| X | `1`/light |
| Y | `2`/marker |

Left-clicking the menu bar icon opens the mapping window. Right-clicking opens
the native menu, which can enable or disable the proxy, select profiles, toggle
launch at login and quit the agent. In the menu bar, a filled controller symbol means
mapping is active, an outline means it is inactive, and a trailing bullet means
a Nimbus controller is connected. Profiles and individual mappings can be renamed,
annotated, edited, duplicated, disabled and deleted in the mapping window.
Output keys are captured as physical macOS key codes, so arrows, Space, digits, letters and
function keys are independent of the active keyboard layout. Modifier-only
mappings are intentionally not supported.

## Scope

This is deliberately a narrow personal utility, not a general controller
mapper. It does not implement mouse movement, clicking, macros, MIDI,
per-application profile switching, Shortcuts integration or game-library
management.

The original first-generation Nimbus is supported through its unusual
pressure-sensitive HID report. The Nimbus+ uses its simpler digital report.
Only the Nimbus+ path has been verified on real hardware here; the original
Nimbus parser follows the documented protocol and is unit-tested, but remains
hardware-unverified in this project.

## Requirements

- macOS 14 or newer
- SteelSeries Nimbus or Nimbus+, paired through Bluetooth
- Accessibility/event-posting permission for the installed app

Nimbus+ gameplay input is Bluetooth HID. Its Lightning connector is for
charging and is not the data path used by this app.

## Build and install

The repository contains two products:

- `NimbusProxy.app`, the menu bar app
- `nimbusproxy`, a diagnostic/power-user CLI sharing the same core package

Useful commands:

```bash
make help          # list targets
make test          # run core unit tests
make release       # build the CLI
make app-build     # generate and build the debug app
make app-install   # build the release app and install it in /Applications
make app-restart   # install, quit old instances and launch the app
```

XcodeGen creates `App/NimbusProxy.xcodeproj`; do not edit that generated
project by hand. Signing team overrides belong in the ignored file
`App/Config/Local.xcconfig`.

Install the app at a stable location such as `/Applications/NimbusProxy.app`.
macOS treats differently located or differently signed builds as different
applications for Accessibility trust. If you run a development build first,
you may have to approve that build separately from the installed app.

## First run

1. Pair the controller in macOS Bluetooth settings.
2. Launch `NimbusProxy.app`.
3. Open the mapping window from the game-controller menu bar item.
4. If keyboard permission is missing, use the permission button in the window
   or menu and enable NimbusProxy under
   **System Settings › Privacy & Security › Accessibility**.
5. Select or edit a profile.
6. Focus the browser or game window. Keyboard events always go to the
   frontmost app.

The default profile is seeded only once. Later launches never overwrite user
edits. Profile data is stored in:

```text
~/Library/Application Support/NimbusProxy/profiles.json
```

The selected profile and enabled state are machine-local user defaults rather
than part of the portable profile JSON. Removing both that JSON file and the
app's defaults resets the app to a first-run state.

## CLI

The CLI remains useful for protocol diagnostics:

```bash
swift run nimbusproxy list
swift run nimbusproxy run --dry-run --debug --verbose
```

For normal keyboard injection:

```bash
swift run nimbusproxy run
```

When run from a terminal, macOS may attribute the Accessibility permission to
the terminal application rather than to `nimbusproxy` itself.

## License and image rights

Source code is MIT-licensed; see [LICENSE](LICENSE).

The bundled Nimbus+ product imagery is copyrighted SteelSeries press material,
not MIT-licensed, and is included only for product identification in this
personal project. See [NOTICE](NOTICE) before redistributing the repository.
