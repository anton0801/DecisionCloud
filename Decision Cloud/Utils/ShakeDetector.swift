import SwiftUI

extension NSNotification.Name {
    static let deviceDidShake = NSNotification.Name("deviceDidShake")
}

class ShakeDetector: UIWindow {
    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake {
            NotificationCenter.default.post(name: .deviceDidShake, object: nil)
        }
        super.motionEnded(motion, with: event)
    }
}
