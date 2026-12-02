//
//  RateHelper.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/12/26.
//

import Foundation
import Alamofire

struct RateConfigModel: Codable{
    var valueString: String?
    
    enum CodingKeys: CodingKey {
        case valueString
        
        var stringValue: String{
            switch self {
            case .valueString:
                return /*configs*/"yYLO+/ILcpIcklmDp1jdow==".dm_decrypt()
            }
        }
    }
    
    var isShouldShow: Bool{
        guard let data = valueString?.data(using: .utf8) else { return false}
        let ob = try? JSONSerialization.jsonObject(with: data, options: [])
        guard let dic = ob as? [String: Any] else { return false}
        return (dic["display"] as? Bool) ?? false
    }
}

class RateHelper{
    static let shared = RateHelper()
    private init() {}
    
    var config: RateConfigModel?
    
    func fetchConfig() async{
        let param: [String: Any] = [
            /*serviceCode*/"F+2yCOJ0IRa+X29XeHHanA==".dm_decrypt(): /*CL_MARK*/"eAj7/Wlkrnvsh8kmqbtuFg==".dm_decrypt()
        ]
        let model = await SDKCoreService<RateConfigModel>.request(method: .get, path: .requestPath(.fetchRate), parameters: param)
        self.config = model
    }
}
