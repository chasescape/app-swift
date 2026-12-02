//
//  Date+Ex.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/30/26.
//

import Foundation

extension Date {
    func toString(format: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        return formatter.string(from: self)
    }
}
