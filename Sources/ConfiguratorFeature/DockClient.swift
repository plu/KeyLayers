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
  /// Hides the icon if the user turned it off; call before the app finishes launching.
  @MainActor
  public static func applyStoredPreference() {
    @Shared(.showDockIcon) var showDockIcon
    if !showDockIcon {
      NSApp.setActivationPolicy(.accessory)
    }
  }

  @MainActor
  public static func apply(visible: Bool) {
    let policy: NSApplication.ActivationPolicy = visible ? .regular : .accessory
    guard NSApp.activationPolicy() != policy else { return }
    NSApp.setActivationPolicy(policy)
    // Becoming an accessory app deactivates it; keep the window in front.
    NSApp.activate()
  }
}

public extension SharedKey where Self == AppStorageKey<Bool>.Default {
  /// Whether the configurator shows its icon in the Dock. The helper never does.
  static var showDockIcon: Self {
    Self[.appStorage("showDockIcon"), default: true]
  }
}
