//
//  NavSearchFromServerModel.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/4/26.
//

import Foundation
import CoreLocation

struct NavSearchFromServerModel: Codable {
    var searchItems: [NavSearchFromServerItemModel] = []
    
    enum CodingKeys: CodingKey {
        case searchItems
        
        var stringValue: String {
            switch self {
            case .searchItems:
                return /*pois*/"zU0Sk+GJGA0sbwT1geQn8A==".dm_decrypt()
            }
        }
    }
}

struct NavSearchFromServerItemModel: Codable{
    var address: String = ""
    var name: String = ""
    var logLatStr: String = ""
    
    var logitude: Double{
        let arr = logLatStr.split(separator: ",")
        guard arr.count >= 1, let lon = Double(arr[0]) else { return CLLocationCoordinate2D.initCoordinate.longitude}
        return lon
    }
    
    var latitude: Double{
        let arr = logLatStr.split(separator: ",")
        guard arr.count >= 2, let lat = Double(arr[1]) else { return CLLocationCoordinate2D.initCoordinate.latitude}
        return lat
    }
    
    var location: CLLocationCoordinate2D{
        return CLLocationCoordinate2D(latitude: latitude, longitude: logitude)
    }
    
    enum CodingKeys: CodingKey {
        case address
        case name
        case logLatStr
        
        var stringValue: String {
            switch self {
            case .address:
                return /*address*/"kiwBvigT9AyPOvxBuI8f7A==".dm_decrypt()
            case .name:
                return /*name*/"+sYAHKVbZPNzrKC7jMmNqg==".dm_decrypt()
            case .logLatStr:
                return /*lonlat*/"39JqjZAmP81pi4xBAvjPbQ==".dm_decrypt()
            }
        }
    }
}

struct NavMapKeyFromServerModel: Codable{
    var canUsedKey: String = ""
    
    enum CodingKeys: CodingKey {
        case canUsedKey
        
        var stringValue: String {
            switch self {
            case .canUsedKey:
                return /*apiKey*/"fvjZ8tvTXypz7iQXHHYksQ==".dm_decrypt()
            }
        }
    }
    
    nonisolated init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.canUsedKey = (try? container.decode(String.self, forKey: .canUsedKey)) ?? ""
    }
    
    nonisolated func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.canUsedKey, forKey: .canUsedKey)
    }
}
