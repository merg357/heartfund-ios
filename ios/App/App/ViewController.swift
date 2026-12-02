import UIKit
import Capacitor

/// Bridge view controller for HeartFund. Registers the app-local
/// HeartFundBridge plugin (the iOS counterpart of the Android shell's
/// AndroidBridge) before the page loads.
class ViewController: CAPBridgeViewController {
    override func capacitorDidLoad() {
        bridge?.registerPluginInstance(HeartFundBridgePlugin())
    }
}
