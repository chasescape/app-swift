//
//  ExtraRequestPath.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/4/26.
//

import Foundation

extension String{
    static func requestPath(_ type: ExtraRequestPath) -> String{
        return type.rawValue
    }
}

enum ExtraRequestPath: String{
    case tdtSearchFromServer
    case tdtFetchCanUseMapKey
    case tdtUploadNoCanUseMapKey
    case getAltitudeData
    case getWeatherData
    case fetchTouristAttraction
    case searchTouristAttraction
    case getAreaData
    case fetchRate
    case fetchZkLimitInfo
    case fetchAltitude
    case fetchZkLimitCountInfo
    
    var rawValue: String{
        switch self {
        case .tdtSearchFromServer:
            return /*/tool-business/api/map/search/surroundingSearchByTdt*/"ZzGEsR4IDV1Q2gJ85P/5c08CQAaE2FUwsy06SOptgX4itPT9sOyP29t/WqMVumex0eLYE6LoiyRksEHkV9tadA==".dm_decrypt()
        case .tdtFetchCanUseMapKey:
            return /*/tool-business/api/map/search/getGdInfo*/"ZzGEsR4IDV1Q2gJ85P/5c3IZusk/VLJdophrN1rSAlgNeImOU8hLxjKZMvmAJ6e3".dm_decrypt()
        case .tdtUploadNoCanUseMapKey:
            return /*/tool-business/api/map/search/uploadGdInfo*/"ZzGEsR4IDV1Q2gJ85P/5c0rJSFZP7iYfm+/6vNvBaG7+MvcTWn6p/tt0jk0aX5u9".dm_decrypt()
        case .getAltitudeData:
            return /*/tool-business/api/gps/v2/listCommonArea*/"ZzGEsR4IDV1Q2gJ85P/5c+smSPNxG/Du2r69n0n4FYtgpebT9n+/akzXt55WQyGv".dm_decrypt()
        case .getWeatherData:
            return /*/tool-weather-service/api/weather/v2/getCustomizeWeatherEn*/"UuFjVuvlHdab1i1Rm9INkU9jPqbrvcOKlaHUhpMq7EuwBnQbe5dK8xNoagAmL86v9McCu9eX+IaV/nONsze5Aw==".dm_decrypt()
        case .fetchTouristAttraction:
            return /*/tool-business/api/map/v2/northStar/touristAttractioninfo*/"ZzGEsR4IDV1Q2gJ85P/5c33tExZ5KN78mTI8gZAy/HBZzR8ZoDqtY4yZm331XsYzNuw1NTcpOfKlAVQOPdH0eQ==".dm_decrypt()
        case .searchTouristAttraction:
            return /*/tool-business/api/discountedtickets/v2/touristSearch*/"ZzGEsR4IDV1Q2gJ85P/5c28pUj5jOtY3Ew5O750OsFnjkGtE5DgrXW6xx2FzVgSTlHRetCIFNlgrbksQYKHijg==".dm_decrypt()
        case .getAreaData:
            return /*/tool-business/api/gps/v2/listCommonArea*/"ZzGEsR4IDV1Q2gJ85P/5c+smSPNxG/Du2r69n0n4FYtgpebT9n+/akzXt55WQyGv".dm_decrypt()
        case .fetchRate:
            return /*/tool-appbase-service/api/action/config/get/v2*/"TOxiFlkdKVHGttAUwP7MELQoehj8WeuYqLUEnsz8GWC/sTgmFUMGQ6udfc13sGeI".dm_decrypt()
        case .fetchZkLimitInfo:
            return /*/tool-business/api/starmapCloud/v2/check*/"WU0+qKGWK60HWJ6RzFcsK3jYLupz6lQ2CH4rYGX2sdNRydzeH50gOhKkg/u+fHTz".zf_decrypt()
        case .fetchAltitude:
            return /*/tool-business/api/map/search/getHeightByLongAndLat*/"WU0+qKGWK60HWJ6RzFcsKyHm+1yepCLttBQMy3rAzSrlUZZFDwZcvs9eXqS4hXR9HV01CVN/4iYZuOwq8qp/6Q==".zf_decrypt()
        case .fetchZkLimitCountInfo:
            return /*/tool-appbase-service/api/action/config/get/v2*/"TOxiFlkdKVHGttAUwP7MELQoehj8WeuYqLUEnsz8GWC/sTgmFUMGQ6udfc13sGeI".dm_decrypt()
        }
    }
}
