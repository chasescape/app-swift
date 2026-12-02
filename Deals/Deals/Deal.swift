import UIKit

struct Deal: Hashable {
    let id: Int
    let brand: String
    let title: String
    let category: String
    let imageName: String
    let originalPrice: Int
    let price: Int
    let discount: String
    let tag: String
    let channel: String
    let endsAt: Date
    let highlight: String
    let ruleSummary: String

    init(
        id: Int,
        brand: String,
        title: String,
        category: String,
        imageName: String,
        originalPrice: Int,
        price: Int,
        discount: String,
        tag: String,
        channel: String,
        endsAt: Date,
        highlight: String,
        ruleSummary: String
    ) {
        self.id = id
        self.brand = brand
        self.title = title
        self.category = category
        self.imageName = imageName
        self.originalPrice = originalPrice
        self.price = price
        self.discount = discount
        self.tag = tag
        self.channel = channel
        self.endsAt = DealExpirationStore.expirationDate(for: id, suggestedEndDate: endsAt)
        self.highlight = highlight
        self.ruleSummary = ruleSummary
    }

    var isExpired: Bool { endsAt.timeIntervalSinceNow <= 0 }

    var deadline: String {
        let totalSeconds = max(0, Int(endsAt.timeIntervalSinceNow.rounded(.up)))
        guard totalSeconds > 0 else { return "已结束" }

        let days = totalSeconds / 86_400
        let hours = (totalSeconds % 86_400) / 3_600
        let minutes = (totalSeconds % 3_600) / 60
        let seconds = totalSeconds % 60
        if days > 0 {
            return String(format: "剩余 %d天 %02d:%02d:%02d", days, hours, minutes, seconds)
        }
        return String(format: "剩余 %02d:%02d:%02d", hours, minutes, seconds)
    }

    var savings: Int { max(0, originalPrice - price) }
}

private enum DealExpirationStore {
    private static let storageKey = "fixedDealExpirationDates.v1"
    private static let secondsPerDay: TimeInterval = 86_400

    static func expirationDate(for id: Int, suggestedEndDate: Date) -> Date {
        let defaults = UserDefaults.standard
        var storedDates = defaults.dictionary(forKey: storageKey) ?? [:]
        let dealKey = String(id)

        if let timestamp = storedDates[dealKey] as? NSNumber {
            return Date(timeIntervalSince1970: timestamp.doubleValue)
        }

        // 首次生成时把原有的时长作为分布种子，固定为 10–30 天，并保存绝对时间。
        let suggestedHours = max(0, Int(suggestedEndDate.timeIntervalSinceNow / 3_600))
        let durationDays = 10 + ((id * 7 + suggestedHours) % 21)
        let extraHours = (id * 5 + suggestedHours) % 18
        let expirationDate = Date().addingTimeInterval(
            Double(durationDays) * secondsPerDay + Double(extraHours) * 3_600
        )

        storedDates[dealKey] = expirationDate.timeIntervalSince1970
        defaults.set(storedDates, forKey: storageKey)
        return expirationDate
    }
}

final class DealCountdownTicker {
    static let shared = DealCountdownTicker()
    static let didTick = Notification.Name("DealCountdownTicker.didTick")
    static let expirationDidChange = Notification.Name("DealCountdownTicker.expirationDidChange")

    private var timer: Timer?
    private var expiredDealIDs = Set<Int>()

    private init() {}

    func start() {
        guard timer == nil else { return }
        expiredDealIDs = Set(Deal.samples.filter(\.isExpired).map(\.id))
        let timer = Timer(timeInterval: 1, target: self, selector: #selector(tick), userInfo: nil, repeats: true)
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
        tick()
    }

    @objc private func tick() {
        let currentExpiredDealIDs = Set(Deal.samples.filter(\.isExpired).map(\.id))
        if currentExpiredDealIDs != expiredDealIDs {
            expiredDealIDs = currentExpiredDealIDs
            NotificationCenter.default.post(name: Self.expirationDidChange, object: nil)
        }
        NotificationCenter.default.post(name: Self.didTick, object: nil)
    }
}

extension Deal {
    private static func endDate(hoursFromNow hours: Double) -> Date {
        Date().addingTimeInterval(hours * 3600)
    }

    static let samples: [Deal] = [
        Deal(id: 1, brand: "ATELIER NOIR", title: "云朵真皮腋下包", category: "服饰", imageName: "ivory-bag", originalPrice: 2590, price: 1299, discount: "5 折", tag: "今日臻选", channel: "品牌旗舰店", endsAt: endDate(hoursFromNow: 8), highlight: "经典云朵廓形，头层牛皮，适合通勤与周末出门。", ruleSummary: "指定颜色参与；以品牌官方渠道实时价格与库存为准。"),
        Deal(id: 2, brand: "SONORA LAB", title: "沉浸式降噪耳机", category: "数码", imageName: "gold-headphones", originalPrice: 1999, price: 1099, discount: "立省 ¥900", tag: "限时礼遇", channel: "官方商城", endsAt: endDate(hoursFromNow: 14), highlight: "主动降噪与长续航，适合差旅与日常通勤。", ruleSummary: "活动期内指定配色；配件以页面说明为准。"),
        Deal(id: 3, brand: "ÉCLAT BEAUTÉ", title: "焕亮修护精华套装", category: "美妆", imageName: "skincare-duo", originalPrice: 1280, price: 699, discount: "约 5.5 折", tag: "品牌折扣", channel: "品牌小程序", endsAt: endDate(hoursFromNow: 30), highlight: "日夜修护组合，适合换季维稳与提亮。", ruleSummary: "套装不可拆分；敏感肌请先做局部测试。"),
        Deal(id: 4, brand: "NOIR TEMPS", title: "曜黑计时腕表", category: "服饰", imageName: "black-watch", originalPrice: 3280, price: 1880, discount: "立省 ¥1400", tag: "会员专享", channel: "品牌旗舰店", endsAt: endDate(hoursFromNow: 20), highlight: "精钢表壳与计时功能，商务与日常都能搭配。", ruleSummary: "限量配货；售后政策以品牌官方说明为准。"),
        Deal(id: 5, brand: "CAFÉ LUMIÈRE", title: "双人咖啡甜点套餐", category: "美食", imageName: "cafe-dessert", originalPrice: 198, price: 118, discount: "约 6 折", tag: "到店特惠", channel: "精选餐厅", endsAt: endDate(hoursFromNow: 72), highlight: "双人饮品加甜点，适合周末慢享时光。", ruleSummary: "仅限指定门店到店核销；节假日可能不适用。"),
        Deal(id: 6, brand: "MOTION STUDIO", title: "轻量复古运动鞋", category: "服饰", imageName: "studio-sneakers", originalPrice: 899, price: 499, discount: "限时 5.5 折", tag: "人气单品", channel: "官方商城", endsAt: endDate(hoursFromNow: 10), highlight: "轻量鞋底与复古鞋面，城市步行友好。", ruleSummary: "指定尺码参与；售罄不补。"),
        Deal(id: 7, brand: "FRAME LAB", title: "高画质单反相机", category: "数码", imageName: "marble-camera", originalPrice: 8999, price: 7299, discount: "立省 ¥1700", tag: "限量好价", channel: "摄影器材专营店", endsAt: endDate(hoursFromNow: 48), highlight: "高像素机身，适合旅行与创作记录。", ruleSummary: "机身套装内容以渠道说明为准；保修走官方。"),
        Deal(id: 8, brand: "MAISON DE ROSE", title: "木质花香淡香精", category: "美妆", imageName: "satin-perfume", originalPrice: 1080, price: 699, discount: "约 6.5 折", tag: "新品礼遇", channel: "品牌小程序", endsAt: endDate(hoursFromNow: 36), highlight: "木质花香调，日常与约会都好用。", ruleSummary: "正装规格；不接受已开封退换。"),
        Deal(id: 9, brand: "FORM & CLAY", title: "手作哑光陶瓷花瓶", category: "家居", imageName: "ceramic-vase", originalPrice: 499, price: 299, discount: "立省 ¥200", tag: "设计师精选", channel: "家居生活馆", endsAt: endDate(hoursFromNow: 96), highlight: "哑光釉面与手作质感，适合餐桌与玄关。", ruleSummary: "易碎品请确认包装完整；尺寸以详情为准。"),
        Deal(id: 10, brand: "SOLARIS", title: "复古窄框太阳镜", category: "服饰", imageName: "dark-sunglasses", originalPrice: 1290, price: 759, discount: "约 5.9 折", tag: "秋冬特选", channel: "品牌旗舰店", endsAt: endDate(hoursFromNow: 26), highlight: "窄框复古造型，遮阳与街拍都合适。", ruleSummary: "UV 防护等级以商品说明为准。"),
        Deal(id: 11, brand: "NORDIC ROOM", title: "设计师休闲单椅", category: "家居", imageName: "designer-interior", originalPrice: 2699, price: 1699, discount: "立省 ¥1000", tag: "空间焕新", channel: "设计家居馆", endsAt: endDate(hoursFromNow: 120), highlight: "北欧线条与舒适坐感，适合阅读角。", ruleSummary: "大件家具配送范围以渠道说明为准。"),
        Deal(id: 12, brand: "ATELIER NOIR", title: "迷你云朵斜挎包", category: "服饰", imageName: "ivory-bag", originalPrice: 1890, price: 999, discount: "约 5.3 折", tag: "热门推荐", channel: "品牌旗舰店", endsAt: endDate(hoursFromNow: 18), highlight: "迷你尺寸，适合轻出行与夜间活动。", ruleSummary: "指定配色；以官方实时库存为准。"),
        Deal(id: 13, brand: "SONORA LAB", title: "便携降噪耳机盒套装", category: "数码", imageName: "gold-headphones", originalPrice: 2299, price: 1399, discount: "约 6 折", tag: "限时礼遇", channel: "官方商城", endsAt: endDate(hoursFromNow: 22), highlight: "耳机与保护套组合，适合常出差用户。", ruleSummary: "套装不可拆分售卖。"),
        Deal(id: 14, brand: "ÉCLAT BEAUTÉ", title: "修护面霜体验装", category: "美妆", imageName: "skincare-duo", originalPrice: 420, price: 229, discount: "约 5.5 折", tag: "今日臻选", channel: "品牌小程序", endsAt: endDate(hoursFromNow: 12), highlight: "轻盈质地，适合先试用再决定正装。", ruleSummary: "每人限购数量以活动规则为准。"),
        Deal(id: 15, brand: "NOIR TEMPS", title: "极简钢链腕表", category: "服饰", imageName: "black-watch", originalPrice: 2680, price: 1580, discount: "约 5.9 折", tag: "会员专享", channel: "品牌旗舰店", endsAt: endDate(hoursFromNow: 40), highlight: "细钢链与极简表盘，通勤气质更利落。", ruleSummary: "质保与调表服务以品牌规则为准。"),
        Deal(id: 16, brand: "CAFÉ LUMIÈRE", title: "周末早午餐双人餐", category: "美食", imageName: "cafe-dessert", originalPrice: 268, price: 168, discount: "约 6.3 折", tag: "到店特惠", channel: "精选餐厅", endsAt: endDate(hoursFromNow: 60), highlight: "含主食与饮品，适合周末约会。", ruleSummary: "需提前预约；部分门店不可用。"),
        Deal(id: 17, brand: "MOTION STUDIO", title: "城市跑步训练鞋", category: "服饰", imageName: "studio-sneakers", originalPrice: 1099, price: 649, discount: "约 5.9 折", tag: "人气单品", channel: "官方商城", endsAt: endDate(hoursFromNow: 16), highlight: "缓震与透气兼顾，日常训练更轻松。", ruleSummary: "指定配色尺码；换货政策按平台规则。"),
        Deal(id: 18, brand: "FRAME LAB", title: "旅行微单相机套装", category: "数码", imageName: "marble-camera", originalPrice: 6599, price: 5299, discount: "立省 ¥1300", tag: "限量好价", channel: "摄影器材专营店", endsAt: endDate(hoursFromNow: 54), highlight: "轻机身与套头组合，旅行拍摄更灵活。", ruleSummary: "套装清单以购买页为准。"),
        Deal(id: 19, brand: "MAISON DE ROSE", title: "淡香精旅行装", category: "美妆", imageName: "satin-perfume", originalPrice: 480, price: 299, discount: "约 6.2 折", tag: "新品礼遇", channel: "品牌小程序", endsAt: endDate(hoursFromNow: 28), highlight: "便携规格，出差与出门补香方便。", ruleSummary: "开封后不支持无理由退货。"),
        Deal(id: 20, brand: "FORM & CLAY", title: "餐桌陶瓷花器双件套", category: "家居", imageName: "ceramic-vase", originalPrice: 780, price: 459, discount: "约 5.9 折", tag: "设计师精选", channel: "家居生活馆", endsAt: endDate(hoursFromNow: 84), highlight: "高低组合更有层次，适合餐桌布置。", ruleSummary: "套装发货；破损请在签收时验货。"),
        Deal(id: 21, brand: "SOLARIS", title: "偏光驾驶太阳镜", category: "服饰", imageName: "dark-sunglasses", originalPrice: 980, price: 589, discount: "约 6 折", tag: "秋冬特选", channel: "品牌旗舰店", endsAt: endDate(hoursFromNow: 32), highlight: "偏光镜片减少眩光，白天驾车更轻松。", ruleSummary: "驾驶场景请遵守交通法规。"),
        Deal(id: 22, brand: "NORDIC ROOM", title: "客厅休闲单椅套装", category: "家居", imageName: "designer-interior", originalPrice: 3299, price: 2199, discount: "约 6.7 折", tag: "空间焕新", channel: "设计家居馆", endsAt: endDate(hoursFromNow: 140), highlight: "含坐垫组合，客厅阅读区一次配齐。", ruleSummary: "配送安装范围以渠道说明为准。"),
        Deal(id: 23, brand: "LUMEN HOME", title: "黄铜桌面台灯", category: "家居", imageName: "designer-interior", originalPrice: 899, price: 529, discount: "约 5.9 折", tag: "热门推荐", channel: "设计家居馆", endsAt: endDate(hoursFromNow: 44), highlight: "暖光氛围灯，适合床头与书桌。", ruleSummary: "电压规格以商品页为准。"),
        Deal(id: 24, brand: "BOWL & BONE", title: "精品牛排双人套餐", category: "美食", imageName: "cafe-dessert", originalPrice: 398, price: 248, discount: "约 6.2 折", tag: "到店特惠", channel: "精选餐厅", endsAt: endDate(hoursFromNow: 70), highlight: "含主菜与配菜，适合纪念日聚餐。", ruleSummary: "需预约；加收服务费以门店为准。"),
        Deal(id: 25, brand: "PIXEL NORTH", title: "轻薄商务笔记本内胆包", category: "数码", imageName: "ivory-bag", originalPrice: 399, price: 229, discount: "约 5.7 折", tag: "今日臻选", channel: "官方商城", endsAt: endDate(hoursFromNow: 9), highlight: "轻薄防震，适配常见 13–14 寸设备。", ruleSummary: "尺寸兼容性请对照商品说明。"),
        Deal(id: 26, brand: "GLOW LAB", title: "氨基酸洁面两件套", category: "美妆", imageName: "skincare-duo", originalPrice: 298, price: 169, discount: "约 5.7 折", tag: "品牌折扣", channel: "品牌小程序", endsAt: endDate(hoursFromNow: 38), highlight: "温和清洁，适合日常早晚护理。", ruleSummary: "护肤效果因人而异。"),
        Deal(id: 27, brand: "TRAIL FORM", title: "户外轻量登山鞋", category: "服饰", imageName: "studio-sneakers", originalPrice: 1299, price: 799, discount: "约 6.2 折", tag: "限时礼遇", channel: "官方商城", endsAt: endDate(hoursFromNow: 50), highlight: "防滑大底与透气鞋面，轻徒步友好。", ruleSummary: "专业登山场景请选择更高防护装备。"),
        Deal(id: 28, brand: "SHUTTER HOUSE", title: "街拍定焦镜头体验价", category: "数码", imageName: "marble-camera", originalPrice: 4599, price: 3699, discount: "立省 ¥900", tag: "限量好价", channel: "摄影器材专营店", endsAt: endDate(hoursFromNow: 64), highlight: "虚化与锐度平衡，适合人像与街拍。", ruleSummary: "卡口版本请在购买前核对。"),
        Deal(id: 29, brand: "SCENT ALLEY", title: "中性木质香氛礼盒", category: "美妆", imageName: "satin-perfume", originalPrice: 860, price: 529, discount: "约 6.1 折", tag: "新品礼遇", channel: "品牌小程序", endsAt: endDate(hoursFromNow: 34), highlight: "礼盒装更适合送礼与自用收藏。", ruleSummary: "礼盒内容以活动页为准。"),
        Deal(id: 30, brand: "CLAY STUDIO", title: "手工餐盘四件套", category: "家居", imageName: "ceramic-vase", originalPrice: 560, price: 329, discount: "约 5.9 折", tag: "设计师精选", channel: "家居生活馆", endsAt: endDate(hoursFromNow: 100), highlight: "哑光餐盘组合，提升日常餐桌质感。", ruleSummary: "微波炉适用性以商品说明为准。"),
        Deal(id: 31, brand: "DAYLIGHT OPTICS", title: "金属细框墨镜", category: "服饰", imageName: "dark-sunglasses", originalPrice: 860, price: 499, discount: "约 5.8 折", tag: "秋冬特选", channel: "品牌旗舰店", endsAt: endDate(hoursFromNow: 24), highlight: "轻金属镜框，久戴更轻松。", ruleSummary: "镜片功能以商品参数为准。"),
        Deal(id: 32, brand: "SOFT SEAT", title: "懒人沙发单人位", category: "家居", imageName: "designer-interior", originalPrice: 1999, price: 1299, discount: "约 6.5 折", tag: "空间焕新", channel: "设计家居馆", endsAt: endDate(hoursFromNow: 160), highlight: "软包承托更放松，适合小户型客厅。", ruleSummary: "面料保养方式请见商品说明。"),
        Deal(id: 33, brand: "URBAN BREW", title: "精品手冲咖啡豆礼盒", category: "美食", imageName: "cafe-dessert", originalPrice: 268, price: 158, discount: "约 5.9 折", tag: "热门推荐", channel: "精选餐厅", endsAt: endDate(hoursFromNow: 42), highlight: "多产区拼配，适合居家手冲与送礼。", ruleSummary: "食品保质期请见包装说明。"),
        Deal(id: 34, brand: "KEYNOTE", title: "便携机械键盘体验款", category: "数码", imageName: "marble-camera", originalPrice: 899, price: 549, discount: "约 6.1 折", tag: "限时礼遇", channel: "官方商城", endsAt: endDate(hoursFromNow: 28), highlight: "低噪轴体，差旅办公更安静。", ruleSummary: "轴体版本以商品页为准。"),
        Deal(id: 35, brand: "LINEN LAB", title: "亚麻休闲衬衫", category: "服饰", imageName: "ivory-bag", originalPrice: 599, price: 349, discount: "约 5.8 折", tag: "今日臻选", channel: "品牌旗舰店", endsAt: endDate(hoursFromNow: 15), highlight: "透气亚麻，春夏通勤轻松有型。", ruleSummary: "洗涤方式请见洗标。"),
        Deal(id: 36, brand: "PURE TONE", title: "修护唇膏双色套", category: "美妆", imageName: "satin-perfume", originalPrice: 260, price: 149, discount: "约 5.7 折", tag: "品牌折扣", channel: "品牌小程序", endsAt: endDate(hoursFromNow: 52), highlight: "日常与约会双色组合，随身补妆方便。", ruleSummary: "开封后不支持无理由退货。"),
        Deal(id: 37, brand: "SHELF & CO", title: "实木桌面收纳架", category: "家居", imageName: "ceramic-vase", originalPrice: 420, price: 249, discount: "约 5.9 折", tag: "设计师精选", channel: "家居生活馆", endsAt: endDate(hoursFromNow: 88), highlight: "桌面分层收纳，提升书房整洁感。", ruleSummary: "木材纹理存在自然差异。"),
        Deal(id: 38, brand: "SERVICE PLUS", title: "家政深度清洁体验", category: "生活服务", imageName: "designer-interior", originalPrice: 399, price: 239, discount: "约 6 折", tag: "到店特惠", channel: "生活服务馆", endsAt: endDate(hoursFromNow: 76), highlight: "两小时深度清洁体验，适合小户型。", ruleSummary: "需预约上门；服务范围以城市为准。"),
        Deal(id: 39, brand: "CARE CIRCLE", title: "宠物洗护到店套餐", category: "生活服务", imageName: "cafe-dessert", originalPrice: 298, price: 178, discount: "约 6 折", tag: "热门推荐", channel: "生活服务馆", endsAt: endDate(hoursFromNow: 58), highlight: "含基础洗护，适合中小型犬猫。", ruleSummary: "需提前预约门店档期。"),
        Deal(id: 40, brand: "PRINT HOUSE", title: "证件快照精修套餐", category: "生活服务", imageName: "marble-camera", originalPrice: 128, price: 68, discount: "约 5.3 折", tag: "今日臻选", channel: "生活服务馆", endsAt: endDate(hoursFromNow: 33), highlight: "含精修电子档，适合求职与考试报名。", ruleSummary: "规格以门店现场确认为准。")
    ]

    static func deal(id: Int) -> Deal? {
        samples.first { $0.id == id }
    }

    static var active: [Deal] { samples.filter { !$0.isExpired } }

    static var endingSoon: [Deal] {
        active
            .filter { $0.endsAt.timeIntervalSinceNow <= 36 * 3600 }
            .sorted { $0.endsAt < $1.endsAt }
    }

    static var todayPicks: [Deal] {
        active.filter { $0.tag.contains("今日") || $0.tag.contains("热门") || $0.tag.contains("限时") }
    }

    static var hotPicks: [Deal] {
        active.filter { $0.tag.contains("热门") || $0.tag.contains("人气") || $0.tag.contains("限量") }
    }

    static let hotSearchKeywords = ["耳机", "美妆", "咖啡", "家居", "腕表", "太阳镜", "生活服务"]
}

final class DealStore {
    static let shared = DealStore()
    static let favoritesDidChange = Notification.Name("DealStore.favoritesDidChange")
    static let recentDidChange = Notification.Name("DealStore.recentDidChange")
    static let todayNewDidChange = Notification.Name("DealStore.todayNewDidChange")
    static let remindersDidChange = Notification.Name("DealStore.remindersDidChange")
    static let viewedDidChange = Notification.Name("DealStore.viewedDidChange")
    static let dataDidReset = Notification.Name("DealStore.dataDidReset")

    private let favoritesKey = "favoriteDealIDs"
    private let favoriteTimestampsKey = "favoriteDealTimestamps"
    private let recentKey = "recentBrowseDealIDs"
    private let viewedKey = "viewedDealIDs"
    private let todayNewKey = "todayNewDealIDs"
    private let todayNewDateKey = "todayNewDealDate"
    private let remindersKey = "reminderDealIDs"
    private let searchHistoryKey = "searchHistory"
    private let catalogCachedAtKey = "catalogCachedAt"
    private let catalogSnapshotKey = "catalogSnapshotIDs"
    private let maxRecentCount = 30
    private let maxSearchHistory = 12

    private(set) var favoriteIDs: Set<Int> {
        didSet {
            UserDefaults.standard.set(Array(favoriteIDs), forKey: favoritesKey)
            NotificationCenter.default.post(name: Self.favoritesDidChange, object: nil)
        }
    }

    private(set) var favoriteTimestamps: [Int: TimeInterval] {
        didSet {
            let mapped = Dictionary(uniqueKeysWithValues: favoriteTimestamps.map { (String($0.key), $0.value) })
            UserDefaults.standard.set(mapped, forKey: favoriteTimestampsKey)
        }
    }

    private(set) var recentIDs: [Int] {
        didSet {
            UserDefaults.standard.set(recentIDs, forKey: recentKey)
            NotificationCenter.default.post(name: Self.recentDidChange, object: nil)
        }
    }

    private(set) var viewedIDs: Set<Int> {
        didSet {
            UserDefaults.standard.set(Array(viewedIDs), forKey: viewedKey)
            NotificationCenter.default.post(name: Self.viewedDidChange, object: nil)
        }
    }

    private(set) var todayNewIDs: [Int] {
        didSet {
            UserDefaults.standard.set(todayNewIDs, forKey: todayNewKey)
            NotificationCenter.default.post(name: Self.todayNewDidChange, object: nil)
        }
    }

    private(set) var reminderIDs: Set<Int> {
        didSet {
            UserDefaults.standard.set(Array(reminderIDs), forKey: remindersKey)
            NotificationCenter.default.post(name: Self.remindersDidChange, object: nil)
        }
    }

    private(set) var searchHistory: [String] {
        didSet {
            UserDefaults.standard.set(searchHistory, forKey: searchHistoryKey)
        }
    }

    private(set) var catalogCachedAt: Date {
        didSet {
            UserDefaults.standard.set(catalogCachedAt.timeIntervalSince1970, forKey: catalogCachedAtKey)
        }
    }

    var favoriteDeals: [Deal] {
        Deal.samples
            .filter { favoriteIDs.contains($0.id) }
            .sorted {
                let lhs = favoriteTimestamps[$0.id] ?? 0
                let rhs = favoriteTimestamps[$1.id] ?? 0
                return lhs > rhs
            }
    }

    var viewedFavoriteDeals: [Deal] {
        favoriteDeals.filter { viewedIDs.contains($0.id) }
    }

    var recentDeals: [Deal] {
        recentIDs.compactMap(Deal.deal(id:))
    }

    var historyDeals: [Deal] {
        let seenIDs = viewedIDs.union(Set(recentIDs))
        return Deal.samples
            .filter { seenIDs.contains($0.id) && $0.isExpired }
            .sorted { $0.endsAt > $1.endsAt }
    }

    var todayNewDeals: [Deal] {
        refreshTodayNewIfNeeded()
        return todayNewIDs.compactMap(Deal.deal(id:)).filter { !$0.isExpired }
    }

    var endingSoonFavorites: [Deal] {
        favoriteDeals.filter { !$0.isExpired && $0.endsAt.timeIntervalSinceNow <= 36 * 3600 }
    }

    var catalogCachedAtText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日 HH:mm"
        return formatter.string(from: catalogCachedAt)
    }

    private init() {
        favoriteIDs = Set((UserDefaults.standard.array(forKey: favoritesKey) as? [Int]) ?? [])
        if let raw = UserDefaults.standard.dictionary(forKey: favoriteTimestampsKey) as? [String: TimeInterval] {
            favoriteTimestamps = Dictionary(uniqueKeysWithValues: raw.compactMap { key, value in
                Int(key).map { ($0, value) }
            })
        } else {
            favoriteTimestamps = Dictionary(uniqueKeysWithValues: favoriteIDs.map { ($0, Date().timeIntervalSince1970) })
        }
        recentIDs = (UserDefaults.standard.array(forKey: recentKey) as? [Int]) ?? []
        viewedIDs = Set((UserDefaults.standard.array(forKey: viewedKey) as? [Int]) ?? [])
        todayNewIDs = (UserDefaults.standard.array(forKey: todayNewKey) as? [Int]) ?? []
        reminderIDs = Set((UserDefaults.standard.array(forKey: remindersKey) as? [Int]) ?? [])
        searchHistory = (UserDefaults.standard.array(forKey: searchHistoryKey) as? [String]) ?? []
        if let cached = UserDefaults.standard.object(forKey: catalogCachedAtKey) as? TimeInterval {
            catalogCachedAt = Date(timeIntervalSince1970: cached)
        } else {
            catalogCachedAt = Date()
        }
        refreshTodayNewIfNeeded()
        refreshCatalogSnapshotIfNeeded()
    }

    func isFavorite(_ deal: Deal) -> Bool { favoriteIDs.contains(deal.id) }
    func isViewed(_ deal: Deal) -> Bool { viewedIDs.contains(deal.id) }
    func hasReminder(_ deal: Deal) -> Bool { reminderIDs.contains(deal.id) }

    @discardableResult
    func toggle(_ deal: Deal) -> Bool {
        if favoriteIDs.contains(deal.id) {
            favoriteIDs.remove(deal.id)
            favoriteTimestamps[deal.id] = nil
        } else {
            favoriteIDs.insert(deal.id)
            favoriteTimestamps[deal.id] = Date().timeIntervalSince1970
        }
        return favoriteIDs.contains(deal.id)
    }

    func markViewed(_ deal: Deal) {
        guard !viewedIDs.contains(deal.id) else { return }
        viewedIDs.insert(deal.id)
    }

    func recordBrowse(_ deal: Deal) {
        markViewed(deal)
        var next = recentIDs.filter { $0 != deal.id }
        next.insert(deal.id, at: 0)
        if next.count > maxRecentCount { next = Array(next.prefix(maxRecentCount)) }
        recentIDs = next
    }

    func removeRecent(_ deal: Deal) {
        recentIDs = recentIDs.filter { $0 != deal.id }
    }

    func clearRecent() { recentIDs = [] }

    func removeHistory(_ deal: Deal) {
        viewedIDs.remove(deal.id)
        recentIDs = recentIDs.filter { $0 != deal.id }
    }

    func clearHistory() {
        let expiredIDs = Set(Deal.samples.filter(\.isExpired).map(\.id))
        viewedIDs = viewedIDs.subtracting(expiredIDs)
        recentIDs = recentIDs.filter { !expiredIDs.contains($0) }
    }

    func addSearchHistory(_ query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        var next = searchHistory.filter { $0.caseInsensitiveCompare(trimmed) != .orderedSame }
        next.insert(trimmed, at: 0)
        searchHistory = Array(next.prefix(maxSearchHistory))
    }

    func clearSearchHistory() { searchHistory = [] }

    func markReminder(_ deal: Deal) {
        reminderIDs.insert(deal.id)
    }

    func clearAllLocalData() {
        favoriteIDs = []
        favoriteTimestamps = [:]
        recentIDs = []
        viewedIDs = []
        reminderIDs = []
        searchHistory = []
        ReminderService.shared.cancelAll()
        NotificationCenter.default.post(name: Self.dataDidReset, object: nil)
    }

    func refreshTodayNewIfNeeded() {
        let today = Self.dayStamp()
        let savedDay = UserDefaults.standard.string(forKey: todayNewDateKey)
        if savedDay == today, !todayNewIDs.isEmpty { return }

        let catalog = Deal.active
        guard !catalog.isEmpty else {
            todayNewIDs = []
            return
        }
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let start = (dayOfYear - 1) % catalog.count
        let rotated = Array(catalog[start...]) + Array(catalog[..<start])
        let selected = Array(rotated.prefix(min(8, catalog.count))).map(\.id)
        UserDefaults.standard.set(today, forKey: todayNewDateKey)
        todayNewIDs = selected
    }

    func refreshCatalogSnapshotIfNeeded() {
        let ids = Deal.samples.map(\.id)
        let saved = UserDefaults.standard.array(forKey: catalogSnapshotKey) as? [Int]
        if saved != ids {
            UserDefaults.standard.set(ids, forKey: catalogSnapshotKey)
            catalogCachedAt = Date()
        }
    }

    private static func dayStamp() -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }
}
