import AppKit
import ConfiguratorFeature

/// Hides the Dock icon if the user turned it off, and flushes the configuration's debounced save
/// before the app quits.
@MainActor
final class ConfiguratorAppDelegate: NSObject, NSApplicationDelegate {
  func applicationDidBecomeActive(_: Notification) {
    // Not earlier: launching as a regular app is what brings the window to the front. The Dock
    // icon shows up briefly; reopening the app makes it regular again, so check every time.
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
