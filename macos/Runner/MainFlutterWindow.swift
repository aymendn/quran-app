import Cocoa
import FlutterMacOS

/// The app draws its own title bar, which is also the toolbar of the reading
/// screen. See `lib/layout/title_bar.dart`.
class MainFlutterWindow: NSWindow {
  private static let titleBarHeight: CGFloat = 52
  private static let dragDistance: CGFloat = 4

  private var channel: FlutterMethodChannel?
  private var pressed: NSEvent?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    // Until the app draws, as in its launch animation: #0D3D32
    flutterViewController.backgroundColor = NSColor(
      srgbRed: 13 / 255, green: 61 / 255, blue: 50 / 255, alpha: 1)
    self.contentViewController = flutterViewController
    self.setFrame(Self.firstFrame ?? windowFrame, display: true)

    // The smallest window that still shows a whole page, and the size of last time
    contentMinSize = NSSize(width: 360, height: 520)
    setFrameAutosaveName("MainWindow")

    styleMask.insert(.fullSizeContentView)
    titlebarAppearsTransparent = true
    titleVisibility = .hidden
    showTitleBar(true)
    // Presses are for the app first, see `sendEvent`
    isMovable = false

    RegisterGeneratedPlugins(registry: flutterViewController)
    connect(flutterViewController)

    super.awakeFromNib()
  }

  /// Before there is a last time: room for two pages and the sidebar.
  private static var firstFrame: NSRect? {
    guard let screen = NSScreen.main?.visibleFrame else { return nil }
    let size = NSSize(
      width: min(1360, screen.width * 0.9), height: min(900, screen.height * 0.9))
    return NSRect(
      x: screen.midX - size.width / 2, y: screen.midY - size.height / 2,
      width: size.width, height: size.height)
  }

  /// An empty system toolbar centers the window buttons in the taller bar.
  private func showTitleBar(_ isShown: Bool) {
    guard isShown else {
      toolbar = nil
      return
    }
    let empty = NSToolbar(identifier: "Empty")
    empty.showsBaselineSeparator = false
    toolbar = empty
    toolbarStyle = .unified
    titlebarSeparatorStyle = .none
  }

  private func connect(_ controller: FlutterViewController) {
    let channel = FlutterMethodChannel(
      name: "quran_app/title_bar", binaryMessenger: controller.engine.binaryMessenger)
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "insets":
        result(self?.insets)
      case "zoom":
        self?.zoomFromTitleBar()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    self.channel = channel

    let center = NotificationCenter.default
    // In full screen, the toolbar would leave an empty bar
    center.addObserver(
      forName: NSWindow.willEnterFullScreenNotification, object: self, queue: .main
    ) { [weak self] _ in self?.updateTitleBar(isShown: false) }
    center.addObserver(
      forName: NSWindow.willExitFullScreenNotification, object: self, queue: .main
    ) { [weak self] _ in self?.updateTitleBar(isShown: true) }
  }

  private func updateTitleBar(isShown: Bool) {
    showTitleBar(isShown)
    channel?.invokeMethod("insets", arguments: isShown ? insets : ["top": 0])
  }

  /// The height of the bar, and the room of the window buttons. They are on the
  /// right if the system is in Arabic.
  private var insets: [String: CGFloat] {
    guard !styleMask.contains(.fullScreen) || toolbar != nil else { return ["top": 0] }
    guard let close = standardWindowButton(.closeButton),
      let zoom = standardWindowButton(.zoomButton)
    else { return ["top": Self.titleBarHeight] }
    let frames = [close, zoom].map { $0.convert($0.bounds, to: nil) }
    let start = frames.map(\.minX).min()!
    let end = frames.map(\.maxX).max()!
    let isLeft = start < frame.width / 2
    return [
      "top": Self.titleBarHeight,
      isLeft ? "left" : "right": (isLeft ? end : frame.width - start) + 8,
    ]
  }

  /// What a double click on a title bar does, from the system settings.
  private func zoomFromTitleBar() {
    switch UserDefaults.standard.string(forKey: "AppleActionOnDoubleClick") {
    case "Minimize": performMiniaturize(nil)
    case "None": break
    default: performZoom(nil)
    }
  }

  /// The system keeps the presses on a title bar for itself. Here they go to the
  /// app, and only move the window once the mouse is dragged.
  override func sendEvent(_ event: NSEvent) {
    guard let app = contentViewController, toolbar != nil else {
      return super.sendEvent(event)
    }
    switch event.type {
    case .leftMouseDown where isOnTitleBar(event):
      pressed = event
      app.mouseDown(with: event)
    case .leftMouseDragged where pressed != nil:
      guard let start = pressed else { return }
      let distance = hypot(
        event.locationInWindow.x - start.locationInWindow.x,
        event.locationInWindow.y - start.locationInWindow.y)
      guard distance >= Self.dragDistance else { return }
      pressed = nil
      release(app, after: start)
      isMovable = true
      performDrag(with: start)
      isMovable = false
    case .leftMouseUp where pressed != nil:
      pressed = nil
      app.mouseUp(with: event)
    default:
      super.sendEvent(event)
    }
  }

  private func isOnTitleBar(_ event: NSEvent) -> Bool {
    let point = event.locationInWindow
    guard point.y >= frame.height - Self.titleBarHeight, point.y < frame.height - 4 else {
      return false
    }
    // Not the edges, which resize the window, nor the window buttons
    guard point.x > 4, point.x < frame.width - 4 else { return false }
    let buttons = [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton]
    return !buttons.contains { type in
      guard let button = standardWindowButton(type) else { return false }
      return button.convert(button.bounds, to: nil).insetBy(dx: -4, dy: -4).contains(point)
    }
  }

  /// Lets go far away, so the button under the mouse is not pressed.
  private func release(_ app: NSViewController, after event: NSEvent) {
    guard
      let up = NSEvent.mouseEvent(
        with: .leftMouseUp, location: NSPoint(x: -1000, y: -1000),
        modifierFlags: event.modifierFlags, timestamp: event.timestamp,
        windowNumber: windowNumber, context: nil, eventNumber: event.eventNumber,
        clickCount: 1, pressure: 0)
    else { return }
    app.mouseUp(with: up)
  }
}
