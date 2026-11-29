import AppKit
import Dependencies
import DependenciesMacros
import Sharing

/// Shows or hides the configurator's Dock icon.
///
/// Without it the app is an accessory app: it also has no menu bar of its own while it's active.
@DependencyClient
public struct DockClient: Sendable {
  public var setIconVisible: @Sendable (Bool) async -> Void
}

extension DockClient: DependencyKey {
  public static let liveValue = DockClient(setIconVisible: { visible in
    await MainActor.run { DockIcon.apply(visible: visible) }
  })

  public static let testValue = DockClient()

  public static let previewValue = DockClient(setIconVisible: { _ in })
}

public extension DependencyValues {
  var dock: DockClient {
    get { self[DockClient.self] }
    set { self[DockClient.self] = newValue }
  }
}

/// Switches the app's activation policy.
public enum DockIcon {
  /// Hides or shows the icon as the user chose; call whenever the app becomes active.
  ///
  /// Not before launch: an accessory app that launches isn't activated, so its window would open
  /// behind the frontmost app. And opening it again (the helper's "Open KeyLayers…", Finder) turns
  /// it back into a regular app, Dock icon included.
  @MainActor
  public static func applyStoredPreference() {
    @Shared(.showDockIcon) var showDockIcon
    apply(visible: showDockIcon)
  }

  @MainActor
  public static func apply(visible: Bool) {
    let policy: NSApplication.ActivationPolicy = visible ? .regular : .accessory
    guard NSApp.activationPolicy() != policy else { return }
    NSApp.setActivationPolicy(policy)
    // Switching deactivates the app, after this call returns: win the activation back on the next
    // turn. A plain activate() only asks and loses to the app now in front.
    DispatchQueue.main.async {
      (NSApp as any ForcedActivation).activate(ignoringOtherApps: true)
    }
  }
}

/// `NSApplication.activate(ignoringOtherApps:)` without its deprecation warning (warnings are
/// errors): its replacement, `activate()`, doesn't win the activation back.
@MainActor
private protocol ForcedActivation {
  func activate(ignoringOtherApps: Bool)
}

extension NSApplication: ForcedActivation {}

public extension SharedKey where Self == AppStorageKey<Bool>.Default {
  /// Whether the configurator shows its icon in the Dock. The helper never does.
  static var showDockIcon: Self {
    Self[.appStorage("showDockIcon"), default: true]
  }
}
