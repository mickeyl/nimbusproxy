# NimbusProxy interface notes

NimbusProxy is a calm, dense utility surface. It should feel like a small
system tool rather than a marketing or automation product.

## Structure

- The app is an `LSUIElement` menu bar agent with a template `gamecontroller`
  status item. Left-clicking the item opens the mapping window directly;
  right-clicking (or Control-clicking) opens the native status menu.
- The menu is for state and fast control: connection/permission status,
  enablement, profile selection, launch-at-login, mapping window and quit.
- The status item is a glanceable state control: a filled controller symbol
  means keyboard mapping is active, an outline means it is inactive, and a
  trailing bullet means a Nimbus controller is currently connected. The tooltip
  spells out the combined state for accessibility and discoverability.
- There is exactly one mapping window. Closing it hides the window; it does not
  quit the agent.
- The window opens automatically on first launch because Accessibility setup is
  the primary first-run task.

## Layout

- The official Nimbus+ image is a wide, cropped identification banner in both light and dark appearances. It is a
  visual anchor, not an interactive control. The asset catalog uses the bright
  close-up in Light appearance and a pre-cropped dark press photograph in Dark
  appearance so the banner does not become a large white flash at night.
- The main dialog uses a single-column hierarchy: status header, permission
  notice when needed, profile editor, mapping rows, frontmost-app warning.
- Mapping rows use fixed-width control columns for input, captured key and
  repeat state. Name and note fields are flexible because they are user prose.
- Rows remain visible and dense; destructive actions use the system red role
  and deletion of a whole profile requires confirmation.

## Typography, color and localization

- Use semantic system colors only; do not hard-code light-mode colors.
- Titles use `title3.semibold`, section headers `headline`, supporting copy
  `callout`, metadata `caption`, and numeric/state data monospaced digits.
- English and German strings are mandatory for every new user-visible string.
  Access them through Shark as `R.L.*`; never hard-code copy in SwiftUI views.
- Prefer correct typographic characters in user copy: ellipses (`…`) and the
  system-settings chevron (`›`).
- User profile names and notes are data, not localization keys.

## Controls and accessibility

- Key capture is physical-key based (`NSEvent.keyCode`), not character based,
  so keyboard layouts do not change the meaning of arrows, digits or letters.
- Every row control needs a meaningful accessibility label, even when its text
  label is hidden to avoid repeating column headers in every row.
- The menu must remain usable without opening the window: active profile and
  enablement are directly visible and changeable there.
- Permission copy must explain why Accessibility access is needed and must
  offer a direct way back to re-check permission after the user changes it.
