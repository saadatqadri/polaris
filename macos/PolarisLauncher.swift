// Polaris.app launcher — a tiny trampoline that receives the macOS "open
// document" event (which iced/winit cannot, see docs/SPIKE-macos-open-file.md)
// and hands the file to the real iced binary.
//
// For a single document (the common case) it `exec`s the iced binary in place,
// so the running process keeps this bundle's identity (Dock icon, name). For
// multiple documents it spawns one window each. On a plain launch (app icon,
// no document) it opens an empty Polaris.

import AppKit

// The bundled iced binary — a distinct name from CFBundleExecutable ("Polaris")
// so the two don't collide on a case-insensitive filesystem.
private func binaryPath() -> String {
    Bundle.main.bundlePath + "/Contents/MacOS/polaris-bin"
}

// Replace this process image with the iced binary; only returns on failure.
private func execForward(_ args: [String]) -> Never {
    let bin = binaryPath()
    var cargs: [UnsafeMutablePointer<CChar>?] = ([bin] + args).map { strdup($0) }
    cargs.append(nil)
    execv(bin, &cargs)
    perror("polaris: execv failed")
    exit(1)
}

private func spawnForward(_ path: String) {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: binaryPath())
    process.arguments = [path]
    try? process.run()
}

final class Launcher: NSObject, NSApplicationDelegate {
    private var handled = false

    func application(_ application: NSApplication, open urls: [URL]) {
        let paths = urls.filter { $0.isFileURL }.map { $0.path }
        handled = true
        if paths.count == 1 {
            execForward(paths) // clean: one process, keeps bundle identity
        } else {
            paths.forEach(spawnForward) // a window each
            NSApp.terminate(nil)
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // If no document arrives shortly, this was a plain launch — open blank.
        // (openURLs, when a doc is being opened, fires within this window and
        // exec's us away before the closure runs.)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self, !self.handled else { return }
            self.handled = true
            execForward([])
        }
    }
}

let app = NSApplication.shared
let delegate = Launcher()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
