import Foundation
import HelaGuadSDK

enum HGHealthMeasurementConfig {
    static var reportRecordPath: String {
        /*/tool-business/api/healthMeasurement/reportRecord*/"j4xxXSVpEQCiIEBj6XW+k8rryw4MbmozsjfG4yOuYLRVfOC8oN211vPWB7i3L76iuRof4tZOkKAjB+FcFraANQ==".lb_decrypt()
    }

    static var listPath: String {
        /*/tool-business/api/healthMeasurement/getHealthMeasurementList*/"j4xxXSVpEQCiIEBj6XW+k8rryw4MbmozsjfG4yOuYLTL9q5ymrU2N00nyVK1iC1kB+N65sHgmTnN9f8X+Kyn8g==".lb_decrypt()
    }

    static let defaultListPageSize = 50
    /// 文档示例为 0，但现网 `pageNum=0` 会 500，首页用 1
    static let defaultListPageNum = 1
}
