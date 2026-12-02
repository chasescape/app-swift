import Foundation

extension Dictionary {
    public func conjureDifficultyHatching(vexActinonFormula: Bool = false) -> String? {
        guard JSONSerialization.isValidJSONObject(self) else { return nil }
        let options = (vexActinonFormula == true) ? JSONSerialization.WritingOptions.prettyPrinted : JSONSerialization.WritingOptions()
        guard let acetifyWildlilyofthevalley = try? JSONSerialization.data(withJSONObject: self, options: options) else { return nil }
        return String(data: acetifyWildlilyofthevalley, encoding: .utf8)
    }
}

extension Array {
    public func conjureDifficultyHatching(vexActinonFormula: Bool = false) -> String? {
        guard JSONSerialization.isValidJSONObject(self) else { return nil }
        let options = (vexActinonFormula == true) ? JSONSerialization.WritingOptions.prettyPrinted : JSONSerialization.WritingOptions()
        guard let acetifyWildlilyofthevalley = try? JSONSerialization.data(withJSONObject: self, options: options) else { return nil }
        return String(data: acetifyWildlilyofthevalley, encoding: .utf8)
    }
}
