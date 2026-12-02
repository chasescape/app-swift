import UIKit

class PAGMEventData: NSObject {
    var productID:String?
    var adPositionID:String?
    var adPositionName:String?
    var virtualPositionID:String?
    var virtualPositionName:String?
    var sessionID:String?
    var placementID:String?
    var reportedEcpm:Double?
    var actualEcpm:Double?
    var versionCode:Int?
    var versionName:String?
    var deviceID:String?
    var currentChannel:String?
    var sourceID:String?
    var networkAdType:Int?
    var networkAdTypeName:String?
    var positionType:Int?
    var resultCode:Int = 200
    var resultDescription:String = ""
    var placementRequestID:String?
    var showCallbackTime:String?
}
