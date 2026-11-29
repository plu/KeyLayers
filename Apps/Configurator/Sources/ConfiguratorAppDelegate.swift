import AppKit
import ConfiguratorFeature

/// Hides the Dock icon if the user turned it off, and flushes the configuration's debounced save
/// before the app quits.
@MainActor
final class ConfiguratorAppDelegate: NSObject, NSApplicationDelegate {
  func applicationWillFinishLaunching(_: Notification) {
    // Before the window appears, so a hidden Dock icon never flashes up.
    DockIcon.applyStoredPreference()
  }

  func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
    Task {
      await ConfigurationFlusher().flush()
      sender.reply(toApplicationShouldTerminate: true)
    }
    return .terminateLater
  }
}
