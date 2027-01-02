---
name: blood-macos-app
description: >-
  User's preferred macOS desktop UX direction and Blood (v0.0.30+) implementation
  playbook for building native, Apple-polished macOS apps with Blood UI, Metal,
  and AppKit FFI. Use when creating, styling, or packaging a macOS desktop app in Blood.
---

# Blood macOS Desktop App Playbook

Follow these UX preferences and Blood implementation patterns from the start whenever building or polishing a native macOS desktop app in Blood.

## 1. Preferred macOS UX & Visual Direction

- **Frameless Inset Chrome:** Use an Arc/Antigravity-style inset layout with behind-window frosted glass chrome and no bulky top toolbar. Place workspace/context selectors and key actions as compact blocks in the sidebar; keep a single crisp content card inset inside the glass frame.
- **System Appearance & Vibrancy:** Respect macOS Dark/Light appearance live. Keep frosted glass balanced (not overly bright/washed out). Use a stock Apple muted neutral pill for sidebar selection with crisp, high-contrast text.
- **Collapsible Sidebar (`⌘S`):** Animate width smoothly without changing the content view's height. Fade out the macOS traffic-light buttons when the sidebar collapses.
- **Typography & Content:**
  - Use bundled **Mona Sans** for prose/titles/descriptions and **JetBrains Mono** for code, diffs, IDs, and inline code pills.
  - Render rich descriptions as Markdown using Blood's built-in `md` package. Collapse long descriptions by default to a ~2-line preview with a fast, smooth height animation (no text flashing) toggled via keyboard (`e`).
  - Keep detail views focused on content (do not repeat navigation lists inside detail panes), keep active headers sticky when scrolling (e.g. file path over diffs), and use clear, slightly darker dividers between panes.
- **Resizable Panes & Persistence:** Make sidebar and middle columns resizable by dragging their borders with sensible min/max widths. Truncate list rows with ellipsis on narrow widths instead of wrapping, keeping right-aligned badges/metadata fixed. Persist window frame (size + origin), sidebar width/collapsed state, and column widths in `~/.config/<app>/prefs.json`.
- **Keyboard-First Interaction:** Use lazygit-style unmodified single-key navigation and actions (`j`/`k`, `h`/`l`, `1`/`2`/`3`, `Space`, `e`, etc.) that automatically yield while any text field is focused. Reserve `⌘`-chords for global/window actions (`⌘S`, `⌘K`, `⌘O`, `⌘R`, `⌘⇧L`, `⌘↵`).
- **Live Reactivity:** Automatically pick up external/local changes in the background without requiring manual reload.
- **Native macOS Citizen:** Ship a full native `NSMenu` bar, an Apple-stock-style continuous-corner squircle `.icns` icon (824×824 inside 1024×1024 transparent canvas with subtle Dock shadow), and a direct local `/Applications/<App>.app` installer.

## 2. Blood Implementation Patterns & Gotchas

### Window, Frosted Glass & Live Appearance
- Open the window via `r.sh.window_with(...)` + `r.reconcile_windows()` and call `sh.set_glass(...)` **before** the `while r.next(...)` loop, using `Toolbar.Unified { sidebar_w: 0.0 }`.
- Subscribe to live Dark/Light system appearance via `sh.on_change(|...| ...)` (1-arg closure).

### Smooth Animations Without Flashing
- `v.spring_size()` only animates explicit `.Fixed` dimensions, not `.Hug`. Compute/measure target `.Fixed(h)` and keep the same text node mounted while animating with `motion.SNAP` so text never flashes during expand/collapse.

### Draggable Splitters
- `v.on_input(...)` and `v.cursor(.ResizeEW)` bind to the **preceding** node (`mark_input_last`), so place them immediately after `v.rect("..._splitter", ...)`.
- `InputEvent.x` is local to `e.rect`; compute window X as `e.rect.x + e.x`.

### Background Timers & Idle Redraws
- `sh.every(...)` callbacks are windowless (`slot: .None`) and do **not** auto-invalidate idle windows. Set `state.needs_redraw = true` in the reducer and call `r.invalidate(ui.app.MAIN)` inside `main()`.

### TextField & Dependencies
- Construct `ui.TextField {}` (struct literal), read text via `.value`, and borrow in `apply_change(c)` (no `move`).
- Declare `Dep { name: "ui.tokens", source: .Blood }` and `Dep { name: "md", source: .Blood }` in `package.blood` when using theme tokens or Markdown, then run `blood pkg lock`.

### Native AppKit Chrome via Objective-C FFI (`src/mac_chrome.m`)
- Wire in `package.blood`:
  ```blood
  ffi: Ffi {
      symbols: ["..."]
      macos: Link {
          c_sources: ["src/mac_chrome.m"]
          c_flags: ["-fobjc-arc", "-Wall", "-Wextra"]
          frameworks: ["AppKit", "QuartzCore"]
      }
  }
  ```
- **App Menu Name Outside `.app` (`blood run`):** Embed `__attribute__((used, section("__TEXT,__info_plist")))` containing `CFBundleName` / `CFBundleDisplayName` directly in `src/mac_chrome.m` so macOS shows the app name instead of Blood's content-addressed binary hash, and load `<App>.icns` into `NSApplication.applicationIconImage` as a Dock fallback.
- **Menu Bar Shortcuts:** Leave `keyEquivalent:@""` on single-key lazygit menu items so AppKit does not intercept typing in text fields; only set `keyEquivalent` on `⌘`-chorded shortcuts.
- **Traffic Light Fade:** Animate `NSWindowCloseButton` / `Miniaturize` / `Zoom` `animator.alphaValue` inside `NSAnimationContext` (`0.22s`) when toggling sidebar visibility.

## 3. Verification & Production Packaging

- **Visual Verification:** Never claim a UI fix works without checking it — render headless Metal Retina screenshots via `./build/<app> --headless-render out.png --frames 3` and inspect them.
- **Local Production Install (`scripts/install.sh`):**
  1. `blood build --release -o build/<App>.app/Contents/MacOS/<app>`
  2. Copy `packaging/Info.plist`, `assets/<App>.icns`, and `assets/fonts/*.ttf` into `build/<App>.app/Contents/`
  3. Ad-hoc sign: `codesign --force --deep --sign - build/<App>.app`
  4. Copy directly to `/Applications/<App>.app` (avoids Homebrew Cask `com.apple.quarantine` Gatekeeper prompts on local builds) and symlink `/opt/homebrew/bin/<app>`.
