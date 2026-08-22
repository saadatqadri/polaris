# Spike — macOS "open document" handling for a Phase 5 bundle

> Result: **DONE 2026-08-22. Decision: forward, don't fight iced.** The proper
> Phase 5 `Polaris.app` should catch the open-file event in a thin launcher and
> forward the path to the iced binary as an argument — not try to receive it
> inside iced. This de-risks Phase 5's only real unknown.

## The question

When a `.md` is double-clicked on a signed `.app`, macOS sends the app an
`application:openURLs:` event (an Apple Event, **not** argv). Can the iced
binary receive that natively, or must we forward it?

## What the source shows

- **iced 0.14 / iced_winit 0.14:** no open-file / open-URL API at all (grep of
  both crates' `src`: nothing).
- **winit 0.30:** the *only* support is a documented pattern
  (`winit-0.30.13/src/platform/macos.rs:30–90`) that requires the app to:
  1. own the winit `EventLoop`;
  2. declare its own `NSApplicationDelegate` via `objc2` with
     `application:openURLs:`;
  3. call `NSApplication::setDelegate(...)` **after** `EventLoop::new()`.

  iced exposes none of these seams — it constructs and hides the `EventLoop`
  (`iced::application(...).run()`), and winit installs *its own* app delegate
  for lifecycle events. Setting our own delegate would **replace** winit's and
  break iced. The only "clean" routes are therefore objc2 hackery:
  swizzle/augment winit's private delegate, or register an
  `NSAppleEventManager` handler for `kAEOpenDocuments` and hope it coexists —
  then bridge the path into iced's hidden loop, handling the launch-timing case
  where the event fires before the app is ready.

  That is fragile, coupled to winit internals (breaks on version bumps), and
  buys only single-process reuse.

## The decision: forward to the binary

The interim wrapper (`macos/`) already **proves** the forward path end to end:
`open -a Polaris.app file.md` → `polaris /path/file.md` spawns and opens the
file (iced handles the plain argv path it already supports). So the proper
Phase 5 bundle takes the same approach, productionized:

- `Polaris.app` is a real, code-signed, notarized bundle (icon, Dock, Cmd+Q
  safety) whose **main executable is a tiny compiled launcher** (Swift/objc2,
  ~30 lines) rather than the AppleScript applet — no applet jank, no generic
  icon.
- The launcher implements `application(_:open:)`, and on open (or plain launch)
  **execs/forwards to the iced binary** with the path as an argument.
- The iced binary is untouched — no winit internals, no objc bridging, no
  launch-timing race. Version-independent.

**Behavioural note:** forwarding opens a **new process per document** (each
`.md` gets its own Polaris window). For a one-document-one-page editor that is
acceptable and arguably desirable; single-process reuse is a later nicety not
worth the IPC now.

## Effect on the Phase 5 estimate

Open-file was the only genuine unknown (previously "½–3 days"). Resolved to
**~½ day** (productionize the proven forwarder). The remaining Phase 5 cost is
the one-time signing / notarization / CI setup — pushing the whole effort
toward the **low end (~2 days)**, most of it reusable forever. Prerequisite
unchanged: generate a **Developer ID Application** certificate (the paid
account exists; the iOS work used development certs).
