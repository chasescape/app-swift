import HandyJSON

class PAPushContent:HandyJSON {

    var content: String = "-"

    var title: String = "-"

    var responseParams:String?


    func mapping(mapper: HelpingMapper) {
        mapper <<< self.content <-- "content"
        mapper <<< self.title <-- "title"
        mapper <<< self.responseParams <-- "responseParams"
    }

    required init() {}
}
