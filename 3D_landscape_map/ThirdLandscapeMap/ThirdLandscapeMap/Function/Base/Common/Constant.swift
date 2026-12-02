//
//  Constant.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/29/25.
//

import Foundation

class Constant {
    static var amapSecretKey: String{
        return Debug.isDebug ? /*8dc73962084f50b9375b0322f10bcdd8*/"7JyPojzJResGy5Kij6cBcO9c1yy/KyydUZLrNk5z3VhGNXdI5MqdRMDqmuAe/9wv".dm_decrypt() : /*6bb452d1d439aef7d567248d388999d3*/"zTDuFW+uZDcKl0mKpff5nZTBjB5od6/PZlTnmNdKPuh0DSM57XOVrzjg46bW+XLu".dm_decrypt()
    }
}
