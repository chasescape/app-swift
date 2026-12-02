//
//  AltitudeServerModel.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 2/2/26.
//

import Foundation

struct AltitudeServerModel: Codable{
    var height: Double = 0
    
    enum CodingKeys: CodingKey {
        case height
        
        var stringValue: String{
            switch self {
            case .height:
                return /*height*/"19kuEVqc27MU1e4FkL2FWA==".zf_decrypt()
            }
        }
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        height = (try? container.decode(Double.self, forKey: .height)) ?? 0
    }
}
