//
//  ZKLimitHelper.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/30/26.
//

import Foundation
import Alamofire

struct ZKLimitInfoModel: Codable{
    var allowed: Bool = false
    
    enum CodingKeys: CodingKey {
        case allowed
        
        var stringValue: String{
            switch self {
            case .allowed:
                return /*allowed*/"JLRXWxD6pzjMVScW7/DUbg==".zf_decrypt()
            }
        }
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        allowed = (try? container.decode(Bool.self, forKey: .allowed)) ?? false
    }
}

struct ZKLimitCountInfoModel: Codable{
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
    
    var limitCount: Int{
        guard let data = valueString?.data(using: .utf8) else { return 3}
        let ob = try? JSONSerialization.jsonObject(with: data, options: [])
        guard let dic = ob as? [String: Any] else { return 3}
        return (dic["count"] as? Int) ?? 3
    }
}

class ZKLimitHelper {
    static let shared = ZKLimitHelper()
    
    var model: ZKLimitInfoModel?
    var limitCountModel: ZKLimitCountInfoModel?
    
    func fetchConfig() async{
        let param: [String: Any] = [
            /*serviceType*/"vqWaRYSfvQQsniaZ3mjiEw==".zf_decrypt(): /*api*/"JrKugXe4JWdhKlZGBMj+dg==".zf_decrypt()
        ]
        let model = await SDKCoreService<ZKLimitInfoModel>.request(method: .post, path: .requestPath(.fetchZkLimitInfo), parameters: param)
        self.model = model
    }
    
    func fetchZKLimitCount() async {
        let param: [String: Any] = [
            /*serviceCode*/"F+2yCOJ0IRa+X29XeHHanA==".dm_decrypt(): "Non_Member_Limit"
        ]
        let model = await SDKCoreService<ZKLimitCountInfoModel>.request(method: .get, path: .requestPath(.fetchZkLimitCountInfo), parameters: param)
        self.limitCountModel = model
    }
}
