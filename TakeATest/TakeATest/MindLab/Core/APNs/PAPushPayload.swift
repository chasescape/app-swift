import Foundation
import HandyJSON

class PAPushPayload: HandyJSON {

    var title: String?

    var content: String?

    var pushId: Int?

    required init() {

    }

    func mapping(mapper: HelpingMapper) {
        mapper <<< self.content <-- "content"
        mapper <<< self.title <-- "title"
        mapper <<< self.pushId <-- "pushId"
    }
}
