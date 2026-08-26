import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private enum WindowSizeDefaultsKey {
    static let width = "com.yeknom.yeknomUiKitExample.windowWidth"
    static let height = "com.yeknom.yeknomUiKitExample.windowHeight"
  }

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = restoredWindowFrame(from: frame)
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    NotificationCenter.default.addObserver(
      self,
      selector: #selector(saveWindowSize),
      name: NSWindow.didEndLiveResizeNotification,
      object: self
    )
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(saveWindowSize),
      name: NSWindow.willCloseNotification,
      object: self
    )

    super.awakeFromNib()
  }

  deinit {
    NotificationCenter.default.removeObserver(self)
  }

  private func restoredWindowFrame(from defaultFrame: NSRect) -> NSRect {
    let defaults = UserDefaults.standard
    guard
      defaults.object(forKey: WindowSizeDefaultsKey.width) != nil,
      defaults.object(forKey: WindowSizeDefaultsKey.height) != nil
    else {
      return defaultFrame
    }
    let savedWidth = defaults.double(forKey: WindowSizeDefaultsKey.width)
    let savedHeight = defaults.double(forKey: WindowSizeDefaultsKey.height)
    guard savedWidth.isFinite, savedHeight.isFinite else {
      return defaultFrame
    }

    guard let visibleFrame = screen?.visibleFrame ?? NSScreen.main?.visibleFrame else {
      return defaultFrame
    }
    let maximumWidth = min(maxSize.width, visibleFrame.width)
    let maximumHeight = min(maxSize.height, visibleFrame.height)
    let size = NSSize(
      width: min(max(CGFloat(savedWidth), minSize.width), maximumWidth),
      height: min(max(CGFloat(savedHeight), minSize.height), maximumHeight)
    )
    let origin = NSPoint(
      x: min(max(defaultFrame.minX, visibleFrame.minX), visibleFrame.maxX - size.width),
      y: min(max(defaultFrame.minY, visibleFrame.minY), visibleFrame.maxY - size.height)
    )
    return NSRect(origin: origin, size: size)
  }

  @objc private func saveWindowSize() {
    let defaults = UserDefaults.standard
    defaults.set(frame.width, forKey: WindowSizeDefaultsKey.width)
    defaults.set(frame.height, forKey: WindowSizeDefaultsKey.height)
  }
}
