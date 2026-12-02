//
//  DataModels.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation

// MARK: - 服务器响应模型

/// 服务器响应模型
struct ServerResponseModel: Codable {
    var isSuccess: Bool = false
    var message: String?
    
    enum CodingKeys: String, CodingKey {
        case isSuccess
        case message
        
        var stringValue: String {
            switch self {
            case .isSuccess:
                return /*code*/"mwP/4qvHdBFDNX8iN6w8ow==".dm_decrypt()
            case .message:
                return /*message*/"/1X3aXGW1vXnnvFUifsx1A==".dm_decrypt()
            }
        }
    }
    
    init() {}
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        // 服务器返回的 code 可能是 Int 或 Bool，统一处理为 Bool
        if let boolValue = try? container.decode(Bool.self, forKey: .isSuccess) {
            isSuccess = boolValue
        } else if let intValue = try? container.decode(Int.self, forKey: .isSuccess) {
            isSuccess = (intValue == 200 || intValue == 0) // 根据实际业务逻辑调整
        }
        message = try? container.decode(String.self, forKey: .message)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(isSuccess, forKey: .isSuccess)
        try container.encodeIfPresent(message, forKey: .message)
    }
}

// MARK: - 审核状态模型

/// 审核状态模型
struct ReviewStatusModel: Codable {
    var reviewState: Bool = true
    
    enum CodingKeys: String, CodingKey {
        case reviewState
        
        var stringValue: String {
            switch self {
            case .reviewState:
                return /*customDataKey*/"/A6qM0K/jPOCywOdkum9HA==".dm_decrypt()
            }
        }
    }
    
    init() {}
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        reviewState = (try? container.decode(Bool.self, forKey: .reviewState)) ?? true
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(reviewState, forKey: .reviewState)
    }
}

// MARK: - 产品配置模型

/// 产品配置模型
struct ProductConfigModel: Codable {
    var pageConfigs: [PageConfigModel]?
    
    enum CodingKeys: String, CodingKey {
        case pageConfigs
        
        var stringValue: String {
            switch self {
            case .pageConfigs:
                return /*commodityGroupDtoList*/"ecZ/oqEaDfXr8HKq/Fhoiz8bRYamLXPvQrvB4zZ2lzc=".dm_decrypt()
            }
        }
    }
    
    init() {}
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        pageConfigs = try? container.decode([PageConfigModel].self, forKey: .pageConfigs)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(pageConfigs, forKey: .pageConfigs)
    }
}

/// 页面配置模型
struct PageConfigModel: Codable {
    var pageType: String?
    var productList: [ProductModel]?
    var pageName: String?
    var showRetention: Bool?
    var defaultAgreeProtocol: Bool?
    var pageStyle: PageStyleModel?
    var benifitString: String?
    var closeDelay: Int?
    
    enum CodingKeys: String, CodingKey {
        case pageType
        case productList
        case pageName
        case showRetention
        case defaultAgreeProtocol
        case pageStyle
        case benifitString
        case closeDelay
        
        var stringValue: String {
            switch self {
            case .pageType:
                return /*groupType*/"lbYvC28jG5M18L3zoLzTRA==".dm_decrypt()
            case .productList:
                return /*commodityDtoList*/"1Y1+c/Zg6YlPK0xYen0FgDfbpdR7GfDwBjD2Y0bLbb4=".dm_decrypt()
            case .pageName:
                return /*groupName*/"lzsCe31urYSKKzLRJjIvcg==".dm_decrypt()
            case .showRetention:
                return /*retentionPopUpCheck*/"XxXYJr3wUebkO476wYV7zUsq9UiIQDleMbZm4CNR6EA=".dm_decrypt()
            case .defaultAgreeProtocol:
                return /*protocolCheck*/"00RBuck8rZCpY1ancSw/Wg==".dm_decrypt()
            case .pageStyle:
                return /*memberIosStyleDto*/"KSog9Gn/64hs7wNp6XkLaCRnnUHnh8PtOqwP+Gv2+wg=".dm_decrypt()
            case .benifitString:
                return /*rightsDesc*/"JiyYvqYc3clmgZN9A7Cd6g==".dm_decrypt()
            case .closeDelay:
                return /*closeButtonDelay*/"sMY5AZQVncneNyfvg4dsp4iuND0RWN1DeLCq2IugunU=".dm_decrypt()
            }
        }
    }
    
    init() {}
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        pageType = try? container.decode(String.self, forKey: .pageType)
        productList = try? container.decode([ProductModel].self, forKey: .productList)
        pageName = try? container.decode(String.self, forKey: .pageName)
        showRetention = try? container.decode(Bool.self, forKey: .showRetention)
        defaultAgreeProtocol = try? container.decode(Bool.self, forKey: .defaultAgreeProtocol)
        pageStyle = try? container.decode(PageStyleModel.self, forKey: .pageStyle)
        benifitString = try? container.decode(String.self, forKey: .benifitString)
        closeDelay = try? container.decode(Int.self, forKey: .closeDelay)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(pageType, forKey: .pageType)
        try container.encodeIfPresent(productList, forKey: .productList)
        try container.encodeIfPresent(pageName, forKey: .pageName)
        try container.encodeIfPresent(showRetention, forKey: .showRetention)
        try container.encodeIfPresent(defaultAgreeProtocol, forKey: .defaultAgreeProtocol)
        try container.encodeIfPresent(pageStyle, forKey: .pageStyle)
        try container.encodeIfPresent(benifitString, forKey: .benifitString)
        try container.encodeIfPresent(closeDelay, forKey: .closeDelay)
    }
}

/// 产品模型
struct ProductModel: Codable {
    var serverProductId: String?
    var defaultSelected: Bool?
    var extraDescription: String?
    var extraDescriptionAlpha: Double?
    var detailInfo: ProductDetailModel?
    var topTag: String?
    var bottomTag: String?
    var remarkName: String?
    var discountDescription: String?
    var customConfig: String?
    
    enum CodingKeys: String, CodingKey {
        case serverProductId
        case defaultSelected
        case extraDescription
        case extraDescriptionAlpha
        case detailInfo
        case topTag
        case bottomTag
        case remarkName
        case discountDescription
        case customConfig
        
        var stringValue: String {
            switch self {
            case .serverProductId:
                return /*commodityId*/"YnG07ph/TKmClfvxxL9AAg==".dm_decrypt()
            case .defaultSelected:
                return /*defaultCheck*/"y1a39N7ypd8QYf9ZwY+c/Q==".dm_decrypt()
            case .extraDescription:
                return /*extraDesc*/"kr8i5NpiJmMVa/OZWhW14w==".dm_decrypt()
            case .extraDescriptionAlpha:
                return /*extraDescTransparency*/"t7hjEdCo1pKt/0ADrfYg8hv9yko/MPElVmQTI/HW4to=".dm_decrypt()
            case .detailInfo:
                return /*goodsInfo*/"f9slSl/2xMNCODxq2fRBXQ==".dm_decrypt()
            case .topTag:
                return /*topMark*/"8PH4ZQ3f8/mrRdikrXQVCA==".dm_decrypt()
            case .bottomTag:
                return /*bottomMark*/"I1mTHpM9Ixat/l0SShzg0Q==".dm_decrypt()
            case .remarkName:
                return /*remarkName*/"aiqobNWyo05+iQnevuHnRg==".dm_decrypt()
            case .discountDescription:
                return /*discountPriceDesc*/"waVNtVZ/GytOiNnKe00+repaMYCpxzEG6poqFNEyTCU=".dm_decrypt()
            case .customConfig:
                return /*customConfig*/"customConfig"
            }
        }
    }
    
    init() {}
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        serverProductId = try? container.decode(String.self, forKey: .serverProductId)
        defaultSelected = try? container.decode(Bool.self, forKey: .defaultSelected)
        extraDescription = try? container.decode(String.self, forKey: .extraDescription)
        extraDescriptionAlpha = try? container.decode(Double.self, forKey: .extraDescriptionAlpha)
        detailInfo = try? container.decode(ProductDetailModel.self, forKey: .detailInfo)
        topTag = try? container.decode(String.self, forKey: .topTag)
        bottomTag = try? container.decode(String.self, forKey: .bottomTag)
        remarkName = try? container.decode(String.self, forKey: .remarkName)
        discountDescription = try? container.decode(String.self, forKey: .discountDescription)
        customConfig = try? container.decode(String.self, forKey: .customConfig)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(serverProductId, forKey: .serverProductId)
        try container.encodeIfPresent(defaultSelected, forKey: .defaultSelected)
        try container.encodeIfPresent(extraDescription, forKey: .extraDescription)
        try container.encodeIfPresent(extraDescriptionAlpha, forKey: .extraDescriptionAlpha)
        try container.encodeIfPresent(detailInfo, forKey: .detailInfo)
        try container.encodeIfPresent(topTag, forKey: .topTag)
        try container.encodeIfPresent(bottomTag, forKey: .bottomTag)
        try container.encodeIfPresent(remarkName, forKey: .remarkName)
        try container.encodeIfPresent(discountDescription, forKey: .discountDescription)
        try container.encodeIfPresent(customConfig, forKey: .customConfig)
    }
}

/// 页面样式模型
struct PageStyleModel: Codable {
    var mainButtonTag: String?
    var pageVideoURL: String?
    var closeButtonAlpha: Double?
    var discountText: String?
    var styleName: String?
    var mainButtonTitle: String?
    var backgroundImageURL: String?
    
    enum CodingKeys: String, CodingKey {
        case mainButtonTag
        case pageVideoURL
        case closeButtonAlpha
        case discountText
        case styleName
        case mainButtonTitle
        case backgroundImageURL
        
        var stringValue: String {
            switch self {
            case .mainButtonTag:
                return /*mainButtonSubscript*/"f+lET5dZRKMTS+x4PDzqUr9najGf1Od3tB9oRASAUac=".dm_decrypt()
            case .pageVideoURL:
                return /*pageMaterialUrl*/"26PLCDTBl38O2JLr06wq7Q==".dm_decrypt()
            case .closeButtonAlpha:
                return /*closeButtonTransparency*/"MjnapdtQwoqnSKcDEgcEnTm5zxdOfRNjqjcs3aJmFTo=".dm_decrypt()
            case .discountText:
                return /*discountButtonCopywriting*/"9PHXdfms0rpBwQGrDB9QpiulcnK094YO3SiDJ2O+jkk=".dm_decrypt()
            case .styleName:
                return /*styleName*/"2aEOiqLXmCunII+Kim1UrA==".dm_decrypt()
            case .mainButtonTitle:
                return /*mainButtonCopywriting*/"Sd5yv3xx8SCbm4LieADpPR20b2PPpuFBJRRS1pUxIVQ=".dm_decrypt()
            case .backgroundImageURL:
                return /*pageBackgroundImage*/"Tb5CiYoWRjHFvet2nvnw5tJfQ+v2qBPM3bY0IqKYEVM=".dm_decrypt()
            }
        }
    }
    
    init() {}
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        mainButtonTag = try? container.decode(String.self, forKey: .mainButtonTag)
        pageVideoURL = try? container.decode(String.self, forKey: .pageVideoURL)
        closeButtonAlpha = try? container.decode(Double.self, forKey: .closeButtonAlpha)
        discountText = try? container.decode(String.self, forKey: .discountText)
        styleName = try? container.decode(String.self, forKey: .styleName)
        mainButtonTitle = try? container.decode(String.self, forKey: .mainButtonTitle)
        backgroundImageURL = try? container.decode(String.self, forKey: .backgroundImageURL)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(mainButtonTag, forKey: .mainButtonTag)
        try container.encodeIfPresent(pageVideoURL, forKey: .pageVideoURL)
        try container.encodeIfPresent(closeButtonAlpha, forKey: .closeButtonAlpha)
        try container.encodeIfPresent(discountText, forKey: .discountText)
        try container.encodeIfPresent(styleName, forKey: .styleName)
        try container.encodeIfPresent(mainButtonTitle, forKey: .mainButtonTitle)
        try container.encodeIfPresent(backgroundImageURL, forKey: .backgroundImageURL)
    }
}

/// 产品详情模型
struct ProductDetailModel: Codable {
    var serverProductId: String?
    var validityDays: Int?
    var productId: String?
    var unitPrice: Double?
    var commodityProperty: String?
    
    enum CodingKeys: String, CodingKey {
        case serverProductId
        case validityDays
        case productId
        case unitPrice
        case commodityProperty
        
        var stringValue: String {
            switch self {
            case .serverProductId:
                return /*commodityId*/"YnG07ph/TKmClfvxxL9AAg==".dm_decrypt()
            case .validityDays:
                return /*timeliness*/"7tfed/brgFFHDbrveHeATQ==".dm_decrypt()
            case .productId:
                return /*iosProductId*/"IWOlZBnOe/5Qnsc1zwPZ/Q==".dm_decrypt()
            case .unitPrice:
                return /*unitPrice*/"91V42MXFKZBSmp2wDDAECQ==".dm_decrypt()
            case .commodityProperty:
                return "commodityProperty"
            }
        }
    }
    
    init() {}
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        serverProductId = try? container.decode(String.self, forKey: .serverProductId)
        validityDays = try? container.decode(Int.self, forKey: .validityDays)
        productId = try? container.decode(String.self, forKey: .productId)
        unitPrice = try? container.decode(Double.self, forKey: .unitPrice)
        commodityProperty = try? container.decode(String.self, forKey: .commodityProperty)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(serverProductId, forKey: .serverProductId)
        try container.encodeIfPresent(validityDays, forKey: .validityDays)
        try container.encodeIfPresent(productId, forKey: .productId)
        try container.encodeIfPresent(unitPrice, forKey: .unitPrice)
        try container.encodeIfPresent(commodityProperty, forKey: .commodityProperty)
    }
}

// MARK: - 会员信息模型

/// 会员信息模型
struct MemberInfoModel: Codable {
    var isVipUser: Bool?
    var expirationDate: String?
    
    enum CodingKeys: String, CodingKey {
        case isVipUser
        case expirationDate
        
        var stringValue: String {
            switch self {
            case .isVipUser:
                return /*member*/"gmZI6T50CRn8eYATzv+78A==".dm_decrypt()
            case .expirationDate:
                return /*memberDeadline*/"dOc+olzMfFgAaLh5KNZhvg==".dm_decrypt()
            }
        }
    }
    
    init() {}
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        isVipUser = try? container.decode(Bool.self, forKey: .isVipUser)
        expirationDate = try? container.decode(String.self, forKey: .expirationDate)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(isVipUser, forKey: .isVipUser)
        try container.encodeIfPresent(expirationDate, forKey: .expirationDate)
    }
}

// MARK: - 订单模型

/// 新订单模型
struct NewOrderModel: Codable {
    var orderId: String?
    var uuidString: String?
    
    enum CodingKeys: String, CodingKey {
        case orderId
        case uuidString
        
        var stringValue: String {
            switch self {
            case .orderId:
                return /*orderId*/"yE0AQm7ZWWsER99lal3Zpw==".dm_decrypt()
            case .uuidString:
                return /*uuidString*/"y2dXBodpe0DXWKOgb1Jn2w==".dm_decrypt()
            }
        }
    }
    
    init() {}
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        orderId = try? container.decode(String.self, forKey: .orderId)
        uuidString = try? container.decode(String.self, forKey: .uuidString)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(orderId, forKey: .orderId)
        try container.encodeIfPresent(uuidString, forKey: .uuidString)
    }
}

// MARK: - 登录和归因模型

/// 登录数据模型
struct LoginDataModel: Codable {
    var isNewUser: Bool = true
    var userId: Int64 = 0
    
    enum CodingKeys: String, CodingKey {
        case isNewUser
        case userId
        
        var stringValue: String {
            switch self {
            case .isNewUser:
                return /*newUser*/"M2y+3cST6Bsxv7S3XdIuKg==".dm_decrypt()
            case .userId:
                return /*userId*/"G+kSoEuYblZ3d6l+tsX3Rg==".dm_decrypt()
            }
        }
    }
    
    init() {}
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        isNewUser = (try? container.decode(Bool.self, forKey: .isNewUser)) ?? true
        userId = (try? container.decode(Int64.self, forKey: .userId)) ?? 0
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(isNewUser, forKey: .isNewUser)
        try container.encode(userId, forKey: .userId)
    }
}

/// 归因数据模型
struct AttributionDataModel: Codable {
    var cityNameStr: String = ""
    var activityChannel: Int = 0
    var isNaturalChannel = true
    
    enum CodingKeys: String, CodingKey {
        case cityNameStr
        case activityChannel
        case isNaturalChannel
        
        var stringValue: String {
            switch self {
            case .cityNameStr:
                return /*city*/"61+g1Si21uA1zzKEmt5ong==".dm_decrypt()
            case .activityChannel:
                return /*activityChannel*/"RliRGH/9mdv/pFAm9tvRjw==".dm_decrypt()
            case .isNaturalChannel:
                return /*isNatureChannel*/"z9Iz/aSse+4gI9ppNvXxRA==".dm_decrypt()
            }
        }
    }
    
    init() {}
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        cityNameStr = (try? container.decode(String.self, forKey: .cityNameStr)) ?? ""
        activityChannel = (try? container.decode(Int.self, forKey: .activityChannel)) ?? 0
        isNaturalChannel = (try? container.decode(Bool.self, forKey: .isNaturalChannel)) ?? true
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(cityNameStr, forKey: .cityNameStr)
        try container.encode(activityChannel, forKey: .activityChannel)
        try container.encode(isNaturalChannel, forKey: .isNaturalChannel)
    }
}

/// 用户登录归因模型
struct UserLoginAttributionModel: Codable {
    var loginModel: LoginDataModel?
    var attModel: AttributionDataModel?
    
    enum CodingKeys: String, CodingKey {
        case loginModel
        case attModel
        
        var stringValue: String {
            switch self {
            case .loginModel:
                return /*loginResponse*/"Gt+wDZ5tUTcdlFPOT00azw==".dm_decrypt()
            case .attModel:
                return /*appStartNewResponse*/"JWO2QoqfuVWPUQpft7w7NiVWZ5LGOZ/Wugy6h0Qm0WQ=".dm_decrypt()
            }
        }
    }
    
    init() {}
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        loginModel = try? container.decode(LoginDataModel.self, forKey: .loginModel)
        attModel = try? container.decode(AttributionDataModel.self, forKey: .attModel)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(loginModel, forKey: .loginModel)
        try container.encodeIfPresent(attModel, forKey: .attModel)
    }
}

