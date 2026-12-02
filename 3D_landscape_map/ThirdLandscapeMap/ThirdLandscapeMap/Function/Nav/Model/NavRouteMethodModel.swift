//
//  NavRouteMethodModel.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/5/26.
//

import Foundation

class NavRouteMethodModel{
    let title: String
    let imageName: String
    let type: NavRouteMethod
    
    init(title: String, imageName: String, type: NavRouteMethod) {
        self.title = title
        self.imageName = imageName
        self.type = type
    }
}
