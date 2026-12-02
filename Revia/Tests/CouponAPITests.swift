import Foundation

@main
struct CouponAPITests {
    static func main() async throws {
        var checks = 0
        func check(_ condition: @autoclosure () -> Bool, _ message: String) {
            guard condition() else { fatalError(message) }; checks += 1; print("PASS: " + message)
        }
        let device = "1d677e61c2354145b511b77435a1fc99", timestamp: Int64 = 1795077577787
        check(CouponRequestSigner.signature(deviceID: device, timestamp: timestamp) == "583e1a65446f155be1ba0aa870717ff9", "signature matches the supplied encoded MD5 example")
        let request = try CouponRequestSigner.request(page: 2, deviceID: device, timestamp: timestamp, requestID: "request-2")
        check(request.httpMethod == "POST" && request.url?.absoluteString == "https://app.cdsainiexinxi.com/tool-business/api/taodianCoupon/v1/bestSellers", "production domain and documented endpoint are used")
        let auth = try JSONSerialization.jsonObject(with: Data(request.value(forHTTPHeaderField: "Authorization")!.utf8)) as! [String: Any]
        let body = try JSONSerialization.jsonObject(with: request.httpBody!) as! [String: Any]
        check(auth["prdId"] as? String == "190602" && auth["timestamp"] as? Int64 == timestamp && auth["deviceId"] as? String == device, "authorization is a JSON header with synchronized timestamp and device")
        check((body["data"] as? [String: Int]) == ["pageNo": 2, "pageSize": 20] && body["uuid"] as? String == "request-2" && body["signature"] as? String == "", "unencrypted request wrapper and page parameters are correct")
        let item: [String: Any] = ["id": "product-1", "commodityName": "商品完整名称", "shortTitle": "好物", "commodityImg": "https://example.com/main.jpg", "smallImgList": ["https://example.com/main.jpg", "//example.com/detail.jpg"], "originalPrice": "19.90", "finalPrice": "12.90", "discountAmount": "2", "salesVolume": 88, "userType": 1, "levelOneCategoryName": "生活用品", "categoryName": "清洁用品", "brandName": "品牌", "realPostFee": "0.00", "couponShareUrl": NSNull(), "promotionUrl": "https://example.com/item", "taoCommand": NSNull()]
        func response(_ items: [[String: Any]], more: Bool = true) throws -> Data { try JSONSerialization.data(withJSONObject: ["code": 0, "success": true, "data": ["haveMore": more, "taoCommandInfoVoList": items]]) }
        let page = try CouponAPI.decode(response([item]))
        let product = page.products.first!
        check(page.haveMore && product.tiers[0].price == 1290 && product.offer?.originalPrice == 1990, "decimal prices map to exact integer cents")
        check(product.offer?.discount == 200 && product.offer?.source == "天猫" && product.offer?.shipping == "包邮", "coupon, source and supplied freight map without invented wholesale data")
        check(product.offer?.destination?.absoluteString == "https://example.com/item" && product.offer?.command == "", "missing coupon URL falls back to promotion URL; missing command stays absent")
        check(product.offer?.imageURLs.count == 2 && product.offer?.imageURLs.last == "https://example.com/detail.jpg", "gallery normalizes protocol-relative URLs and deduplicates images")
        check(CouponOffer.webURL("javascript:alert(1)") == nil && CouponOffer.webURL("file:///tmp/data") == nil, "non-web link schemes are rejected")
        var invalid = item; invalid["finalPrice"] = "unknown"
        let invalidPage = try CouponAPI.decode(response([invalid]))
        check(invalidPage.products.isEmpty, "invalid prices are not presented as zero")
        var numeric = item; numeric["id"] = 123; numeric["finalPrice"] = 7.81; numeric["originalPrice"] = NSNull(); numeric["discountAmount"] = NSNull()
        let decoded = try CouponAPI.decode(response([numeric])).products.first!
        check(decoded.id == "coupon:123" && decoded.tiers[0].price == 781 && decoded.offer?.discount == 0, "nullable and numeric field variants decode safely")
        let emptyPage = try CouponAPI.decode(response([], more: false))
        check(emptyPage.products.isEmpty, "empty successful page is supported")
        do {
            _ = try CouponAPI.decode(JSONSerialization.data(withJSONObject: ["code": 401, "success": false, "msg": "鉴权失败"]))
            fatalError("business failure must not become an empty successful feed")
        } catch let error as CouponAPIError { check(error.message == "鉴权失败", "business error message is retained") }
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("coupon-cache-" + UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = WholesaleStore(directory: directory, catalog: [])
        store.replaceCatalog([product, product])
        check(store.products.count == 1, "duplicate paginated items collapse by server product ID")
        store.toggleFavorite(product)
        store.replaceCatalog([decoded])
        let restored = WholesaleStore(directory: directory)
        check(restored.products.count == 1 && restored.products.first?.id == decoded.id, "remote product cache survives restart without bundled mock fallback")
        check(restored.state.favorites == [product.id] && restored.product(product.id)?.offer?.destination != nil, "favorite snapshot remains available after a page refresh and relaunch")
        let model = CatalogViewModel(store: store)
        model.quick = "有优惠"
        check(model.products.isEmpty, "coupon filter excludes items without a supplied discount")
        model.quick = "全部"; model.keyword = "haowu"
        check(model.products.count == 1, "fuzzy search indexes newly loaded API products")
        model.keyword = ""
        check(model.availableSources == ["全部", "天猫"], "source options include only platforms present in the feed")
        var taobao = item; taobao["id"] = "taobao-1"; taobao["userType"] = 0
        let taobaoProduct = try CouponAPI.decode(response([taobao])).products.first!
        store.replaceCatalog([decoded, taobaoProduct])
        check(model.availableSources == ["全部", "天猫", "淘宝"], "newly loaded platforms become available without hardcoded empty choices")
        model.source = "淘宝"
        check(model.products.map(\.id) == [taobaoProduct.id], "source selection matches the server platform type")
        store.replaceCatalog([decoded])
        check(model.source == "全部" && model.products.count == 1, "refreshing away a selected platform clears the unavailable filter")
        if CommandLine.arguments.count > 1 {
            let live = try CouponAPI.decode(Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
            check(live.products.count == 20 && live.haveMore, "captured live response decodes all twenty real products")
        }
        print("All \(checks) coupon API checks passed.")
    }
}
