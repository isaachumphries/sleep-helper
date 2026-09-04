import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController

    // The UI is a portrait phone layout, so the window opens phone-shaped
    // rather than at the 800x600 desktop default, which would stretch the
    // single-column content across a very wide window.
    self.setContentSize(NSSize(width: 420, height: 860))
    self.contentMinSize = NSSize(width: 360, height: 600)
    self.center()

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
