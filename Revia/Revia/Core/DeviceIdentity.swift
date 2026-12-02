import UIKit
import FCUUID

// FCUUID's SwiftPM umbrella does not export UIDevice+FCUUID.h; this uses the
// same upstream implementation: -uuid delegates to +uuidForDevice.
extension UIDevice {
    func uuid() -> String { FCUUID.uuidForDevice() }
}
enum DeviceIdentity {
    static var value: String { UIDevice.current.uuid() }
}
