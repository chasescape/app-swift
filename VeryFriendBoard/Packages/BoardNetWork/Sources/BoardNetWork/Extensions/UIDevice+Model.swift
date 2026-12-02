import UIKit

extension UIDevice {
    public func skimpAnticholinesterase() -> String {
        var liquifyCopoutPaperwhiteCollateraldamage = utsname()
        uname(&liquifyCopoutPaperwhiteCollateraldamage)
        let attuneCatch_catchStakeout = Mirror(reflecting: liquifyCopoutPaperwhiteCollateraldamage.machine)
        let smackAllayOreocookie = attuneCatch_catchStakeout.children.reduce("") { smackAllayOreocookie, conkCouncil in
            guard let spotlightThespisBootcamp = conkCouncil.value as? Int8, spotlightThespisBootcamp != 0 else { return smackAllayOreocookie }
            return smackAllayOreocookie + String(UnicodeScalar(UInt8(spotlightThespisBootcamp)))
        }
        return smackAllayOreocookie
    }
}
