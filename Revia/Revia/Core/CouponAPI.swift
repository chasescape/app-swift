import Foundation
import CryptoSwift

/// Service-side product/version values supplied for this integration.
enum CouponAPIConfiguration {
    static let baseURL = URL(string: "https://app.cdsainiexinxi.com")!
    static let productID = "190602"
    static let appVersionCode = 112
    static let signingKey = "xkX2Ab1P3KuI214V"
    static let pageSize = 20
}


struct CouponPage { let products: [WholesaleProduct]; let haveMore: Bool }

struct CouponRequestSigner {
    static func signature(deviceID: String, timestamp: Int64, productID: String = CouponAPIConfiguration.productID) -> String {
        let raw = "prdId=\(productID)&deviceId=\(deviceID)&timestamp=\(timestamp)&key=\(CouponAPIConfiguration.signingKey)"
        var allowed = CharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "!*'\"();:@&=+$,/?%#[]% ")
        return (raw.addingPercentEncoding(withAllowedCharacters: allowed) ?? raw).md5()
    }
    static func request(page: Int, deviceID: String, timestamp: Int64 = Int64(Date().timeIntervalSince1970 * 1000), requestID: String = UUID().uuidString) throws -> URLRequest {
        var request = URLRequest(url: CouponAPIConfiguration.baseURL.appendingPathComponent("tool-business/api/taodianCoupon/v1/bestSellers"))
        request.httpMethod = "POST"; request.timeoutInterval = 25
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let auth: [String: Any] = ["prdId": CouponAPIConfiguration.productID, "deviceId": deviceID, "platform": "ios", "appVersionCode": CouponAPIConfiguration.appVersionCode, "timestamp": timestamp, "signature": signature(deviceID: deviceID, timestamp: timestamp)]
        let header = try JSONSerialization.data(withJSONObject: auth, options: .sortedKeys)
        request.setValue(String(decoding: header, as: UTF8.self), forHTTPHeaderField: "Authorization")
        // The documented unencrypted endpoint does not sign the request wrapper.
        request.httpBody = try JSONSerialization.data(withJSONObject: ["data": ["pageNo": page, "pageSize": CouponAPIConfiguration.pageSize], "signature": "", "timestamp": timestamp, "uuid": requestID])
        return request
    }
}

final class CouponAPI {
    private let session: URLSession
    init(session: URLSession = .shared) { self.session = session }
    func fetch(page: Int, deviceID: String) async throws -> CouponPage {
        let request = try CouponRequestSigner.request(page: page, deviceID: deviceID)
        let (data, response) = try await session.data(for: request)
        guard let response = response as? HTTPURLResponse, (200..<300).contains(response.statusCode) else { throw CouponAPIError(message: "商品加载失败，请稍后重试") }
        return try Self.decode(data)
    }
    static func decode(_ data: Data) throws -> CouponPage {
        let response = try JSONDecoder().decode(CouponResponse.self, from: data)
        guard response.success != false, response.code == 0 else {
            throw CouponAPIError(message: response.msg?.isEmpty == false ? response.msg! : "商品暂不可用，请稍后重试")
        }
        guard let page = response.data else { throw CouponAPIError(message: "商品数据暂不可用，请稍后重试") }
        return CouponPage(products: page.taoCommandInfoVoList.compactMap { $0.product }, haveMore: page.haveMore ?? false)
    }
}
struct CouponAPIError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}
private struct CouponResponse: Decodable {
    let code: Int?
    let success: Bool?
    let msg: String?
    let data: CouponPageDTO?
    enum CodingKeys: String, CodingKey { case code, success, msg, data }
    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        code = try values.decodeIfPresent(Int.self, forKey: .code)
        success = try values.decodeIfPresent(Bool.self, forKey: .success)
        msg = try values.decodeIfPresent(String.self, forKey: .msg)
        data = try? values.decodeIfPresent(CouponPageDTO.self, forKey: .data)
    }
}
private struct CouponPageDTO: Decodable {
    let haveMore: Bool?
    let taoCommandInfoVoList: [CouponItemDTO]
    enum CodingKeys: String, CodingKey { case haveMore, taoCommandInfoVoList }
    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        haveMore = try values.decodeIfPresent(Bool.self, forKey: .haveMore)
        taoCommandInfoVoList = try values.decodeIfPresent([CouponItemDTO].self, forKey: .taoCommandInfoVoList) ?? []
    }
}
struct CouponItemDTO: Decodable {
    let id, commodityName, shortTitle, commodityImg, finalPrice, originalPrice, discountAmount, salesVolume, brandName, categoryName, levelOneCategoryName, couponShareUrl, promotionUrl, realPostFee, provcity, taoCommand, userType: String
    let smallImgList: [String]
    enum CodingKeys: String, CodingKey {
        case id, commodityName, shortTitle, commodityImg, finalPrice, originalPrice, discountAmount, salesVolume, brandName, categoryName, levelOneCategoryName, couponShareUrl, promotionUrl, realPostFee, provcity, taoCommand, userType, smallImgList
    }
    init(from decoder: Decoder) throws {
        let v = try decoder.container(keyedBy: CodingKeys.self)
        func text(_ key: CodingKeys) -> String {
            if let value = try? v.decode(String.self, forKey: key) { return value.trimmingCharacters(in: .whitespacesAndNewlines) }
            if let value = try? v.decode(Decimal.self, forKey: key) { return NSDecimalNumber(decimal: value).stringValue }
            return ""
        }
        id = text(.id); commodityName = text(.commodityName); shortTitle = text(.shortTitle); commodityImg = text(.commodityImg)
        finalPrice = text(.finalPrice); originalPrice = text(.originalPrice); discountAmount = text(.discountAmount); salesVolume = text(.salesVolume)
        brandName = text(.brandName); categoryName = text(.categoryName); levelOneCategoryName = text(.levelOneCategoryName)
        couponShareUrl = text(.couponShareUrl); promotionUrl = text(.promotionUrl); realPostFee = text(.realPostFee); provcity = text(.provcity); taoCommand = text(.taoCommand); userType = text(.userType)
        smallImgList = (try? v.decode([String].self, forKey: .smallImgList)) ?? []
    }
    static func cents(_ value: String) -> Int? {
        guard value.range(of: "^[0-9]+(?:\\.[0-9]+)?$", options: .regularExpression) != nil,
              let amount = Decimal(string: value, locale: Locale(identifier: "en_US_POSIX")), amount >= 0, amount <= 1_000_000 else { return nil }
        return NSDecimalNumber(decimal: amount * 100).rounding(accordingToBehavior: NSDecimalNumberHandler(roundingMode: .plain, scale: 0, raiseOnExactness: false, raiseOnOverflow: false, raiseOnUnderflow: false, raiseOnDivideByZero: false)).intValue
    }
    var product: WholesaleProduct? {
        guard !id.isEmpty, !(commodityName.isEmpty && shortTitle.isEmpty), let price = Self.cents(finalPrice) else { return nil }
        let original = max(price, Self.cents(originalPrice) ?? price), discount = Self.cents(discountAmount) ?? 0
        let category = levelOneCategoryName.isEmpty ? (categoryName.isEmpty ? "其他" : categoryName) : levelOneCategoryName
        let source = userType == "1" ? "天猫" : userType == "3" ? "淘特" : userType == "0" ? "淘宝" : "平台商品"
        var seen = Set<String>()
        let images = ([commodityImg] + smallImgList).compactMap { CouponOffer.webURL($0)?.absoluteString }.filter { seen.insert($0).inserted }
        let shipping = Self.cents(realPostFee).map { $0 == 0 ? "包邮" : "运费 ¥" + money($0) } ?? ""
        let offer = CouponOffer(originalPrice: original, discount: discount, salesVolume: salesVolume, brand: brandName, category: categoryName, source: source, shipping: shipping, location: provcity, imageURLs: images, couponShareURL: couponShareUrl, promotionURL: promotionUrl, command: taoCommand)
        let tags = discount > 0 ? ["优惠 ¥" + money(discount)] : [source]
        return WholesaleProduct(id: "coupon:" + id, title: shortTitle.isEmpty ? commodityName : shortTitle, subtitle: commodityName, image: images.first ?? "", category: category, shop: brandName.isEmpty ? source : brandName, location: provcity, unit: "", moq: 1, step: 1, stock: 0, retail: original, tiers: [PriceTier(min: 1, price: price)], variants: [], tags: tags, description: commodityName, offer: offer)
    }
}
