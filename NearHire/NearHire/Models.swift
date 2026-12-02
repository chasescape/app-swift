import Foundation
import UIKit

struct Job: Hashable {
    let id: Int
    let title: String
    let company: String
    let salary: String
    let district: String
    let education: String
    let experience: String
    let workSchedule: String
    let tags: [String]
    let published: String
    let color: UIColor
    let introduction: String
    let requirements: [String]
    let benefits: [String]

    var isPartTime: Bool { tags.contains("兼职") }
    var workType: String { isPartTime ? "兼职" : "全职" }
}

enum ApplicationStatus: String, CaseIterable {
    case applied = "已投递"
}

final class AppStore {
    static let shared = AppStore()

    private let baseJobs: [Job] = [
        Job(
            id: 1,
            title: "iOS 开发工程师",
            company: "极光互动科技",
            salary: "15–22K",
            district: "深圳 · 南山区",
            education: "本科",
            experience: "1–3 年",
            workSchedule: "每周 5 天",
            tags: ["UIKit", "Swift", "双休"],
            published: "今天",
            color: .nhOrange,
            introduction: "负责公司移动端核心产品的 iOS 客户端设计、开发与持续迭代，参与需求分析、技术方案评审、功能拆分和上线后的质量跟踪。你将与产品经理、设计师、服务端工程师及测试团队紧密协作，持续优化启动速度、页面流畅度、网络稳定性和整体用户体验；同时参与公共组件、基础工具和工程规范建设，推动代码质量、研发效率与产品体验不断提升。",
            requirements: [
                "2 年以上 iOS 客户端开发经验，具备独立完成业务模块设计与交付的能力",
                "熟练掌握 Swift、UIKit、Auto Layout，了解 Swift Concurrency、GCD 及常见异步编程方式",
                "熟悉 MVC、MVVM 等常用架构，能够根据业务复杂度进行合理的模块拆分与职责划分",
                "熟悉网络请求、数据缓存、文件存储、性能分析和常见异常排查方法",
                "理解 iOS 应用生命周期、内存管理、线程安全及 App Store 发布审核流程",
                "具备良好的代码习惯，能够编写清晰、易维护的代码并积极参与代码评审",
                "有较强的沟通协作意识和产品意识，能够主动发现问题并推动解决",
                "有大型项目、组件化建设、性能优化或独立上架应用经验者优先"
            ],
            benefits: ["周末双休", "五险一金", "弹性打卡", "带薪年假", "年度体检", "餐饮补贴", "交通补贴", "学习基金", "项目奖金", "节日礼物", "定期团建", "晋升通道" ]
        ),
        Job(id: 2, title: "产品设计师", company: "小岛生活实验室", salary: "12–18K", district: "深圳 · 福田区", education: "本科", experience: "1–3 年", workSchedule: "每周 5 天", tags: ["移动端", "Figma", "体验设计"], published: "2 天前", color: .nhBlue, introduction: "负责生活服务产品的体验设计，与产品和研发协作推动方案落地。", requirements: ["熟悉移动端设计规范", "具备完整项目作品集", "能够独立完成交互与视觉方案"], benefits: ["下午茶", "带薪年假", "学习基金"]),
        Job(id: 3, title: "运营专员", company: "橙子文化创意", salary: "8–12K", district: "深圳 · 宝安区", education: "大专", experience: "经验不限", workSchedule: "每周 5 天", tags: ["内容运营", "应届可投", "五险一金"], published: "3 天前", color: .nhPurple, introduction: "协助品牌内容策划、活动执行和数据复盘，维护社区用户关系。", requirements: ["文字表达清晰", "对内容趋势敏感", "执行力强，善于协作"], benefits: ["五险一金", "节日礼物", "团队团建"])
    ]

    private let cityCatalog: [(name: String, districts: [String], companies: [String], titles: [String])] = [
        ("深圳", ["南山区", "福田区", "宝安区"], ["极光互动科技", "小岛生活实验室", "橙子文化创意"], ["iOS 开发工程师", "产品设计师", "运营专员"]),
        ("广州", ["天河区", "海珠区", "番禺区"], ["木棉数智科技", "珠江产品工作室", "岭南新媒体"], ["移动端开发工程师", "用户体验设计师", "新媒体运营"]),
        ("东莞", ["南城区", "松山湖", "虎门镇"], ["莞城云创科技", "松湖设计中心", "湾区内容工场"], ["智能硬件 App 工程师", "工业产品设计师", "电商运营专员"]),
        ("佛山", ["禅城区", "南海区", "顺德区"], ["醒狮互联科技", "千灯湖设计", "顺德生活研究所"], ["iOS 客户端工程师", "家居体验设计师", "品牌内容运营"]),
        ("惠州", ["惠城区", "仲恺区", "惠阳区"], ["西湖数字科技", "仲恺创新中心", "东江文化创意"], ["移动应用开发工程师", "交互设计师", "社区运营专员"]),
        ("上海", ["浦东新区", "徐汇区", "静安区"], ["星河移动科技", "梧桐产品设计", "海派内容实验室"], ["高级 iOS 工程师", "资深产品设计师", "品牌运营经理"]),
        ("北京", ["海淀区", "朝阳区", "东城区"], ["北辰互动科技", "朝阳体验设计", "胡同内容工场"], ["移动端研发工程师", "UX 体验设计师", "内容策略运营"]),
        ("杭州", ["余杭区", "滨江区", "西湖区"], ["良渚数字科技", "滨江产品实验室", "西湖文化创意"], ["电商 iOS 工程师", "增长产品设计师", "直播运营专员"]),
        ("成都", ["高新区", "锦江区", "武侯区"], ["蓉城互动科技", "锦江体验设计", "天府内容工场"], ["iOS 应用开发工程师", "视觉体验设计师", "游戏社区运营"])
    ]

    var jobs: [Job] { jobs(for: profile.city) }
    var allJobs: [Job] { cityCatalog.flatMap { jobs(for: $0.name) } }

    func jobs(for city: String) -> [Job] {
        let normalized = city.replacingOccurrences(of: "市", with: "")
        let catalogIndex = cityCatalog.firstIndex { $0.name == normalized }
        let entry: (name: String, districts: [String], companies: [String], titles: [String]) = catalogIndex.map { cityCatalog[$0] } ?? (name: normalized, districts: ["中心城区", "高新区", "开发区"], companies: ["本地数字科技", "城市产品工作室", "同城文化创意"], titles: ["移动端开发工程师", "产品体验设计师", "本地生活运营"])
        let cityCode = (catalogIndex ?? cityCatalog.count) + 1
        let fullTimeJobs = baseJobs.enumerated().map { index, source in
            Job(id: cityCode * 100 + source.id,
                title: entry.titles[index],
                company: entry.companies[index],
                salary: source.salary,
                district: "\(normalized) · \(entry.districts[index])",
                education: source.education,
                experience: source.experience,
                workSchedule: source.workSchedule,
                tags: source.tags,
                published: source.published,
                color: source.color,
                introduction: source.introduction,
                requirements: source.requirements,
                benefits: source.benefits)
        }
        let partTimeJobs = [
            Job(
                id: cityCode * 100 + 90,
                title: "周末活动执行兼职",
                company: "\(entry.name)青年活动中心",
                salary: "¥180–260/天",
                district: "\(normalized) · \(entry.districts[0])",
                education: "不限",
                experience: "经验不限",
                workSchedule: "周末 1–2 天",
                tags: ["兼职", "日结", "活动执行"],
                published: "今天",
                color: .nhOrange,
                introduction: "协助线下活动签到、物料布置、现场引导及秩序维护。工作时间以周末为主，每次活动约 6–8 小时，完成当日工作后结算。",
                requirements: ["年满 18 周岁，守时可靠", "沟通表达清晰，能够配合现场安排", "可至少连续工作一个完整活动时段"],
                benefits: ["日结", "工作餐", "交通补贴"]
            ),
            Job(
                id: cityCode * 100 + 91,
                title: "线上内容标注兼职",
                company: "\(entry.name)数据服务工作室",
                salary: "¥35–50/小时",
                district: "\(normalized) · 远程",
                education: "大专及以上",
                experience: "经验不限",
                workSchedule: "每周 8–15 小时",
                tags: ["兼职", "远程", "按小时结算"],
                published: "1 天前",
                color: .nhBlue,
                introduction: "根据标注规范完成文本和图片内容分类，在线提交结果并参与抽样复核。时间可灵活安排，按有效工作时长结算。",
                requirements: ["自备电脑并具备稳定网络", "做事细致，能够理解并执行标注规范", "每周可稳定投入至少 8 小时"],
                benefits: ["远程办公", "时间灵活", "按周结算"]
            )
        ]
        return fullTimeJobs + partTimeJobs
    }

    private(set) var favorites: Set<Int>
    private(set) var records: [Int: ApplicationStatus]

    private init() {
        let defaults = UserDefaults.standard
        if !defaults.bool(forKey: "nearhire.didRemoveDemoRecords") {
            favorites = []
            records = [:]
            defaults.set([], forKey: "nearhire.favorites")
            defaults.set([String: String](), forKey: "nearhire.records")
            defaults.set(true, forKey: "nearhire.didRemoveDemoRecords")
            return
        }
        if let saved = UserDefaults.standard.array(forKey: "nearhire.favorites") as? [Int] {
            favorites = Set(saved)
        } else {
            favorites = []
        }
        if let saved = UserDefaults.standard.dictionary(forKey: "nearhire.records") as? [String: String] {
            records = Dictionary(uniqueKeysWithValues: saved.compactMap { key, value in
                guard let id = Int(key) else { return nil }
                return (id, ApplicationStatus.applied)
            })
        } else {
            records = [:]
        }
        UserDefaults.standard.set(Dictionary(uniqueKeysWithValues: records.map { (String($0.key), $0.value.rawValue) }), forKey: "nearhire.records")
    }

    var profile: UserProfile {
        get {
            guard let data = UserDefaults.standard.data(forKey: "nearhire.profile"),
                  let value = try? JSONDecoder().decode(UserProfile.self, from: data) else { return .default }
            return value
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                UserDefaults.standard.set(data, forKey: "nearhire.profile")
            }
            changed()
        }
    }

    var resumeURL: URL? {
        guard let fileName = UserDefaults.standard.string(forKey: "nearhire.resumeFileName") else { return nil }
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent(fileName)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    var resumeFileName: String? { resumeURL?.lastPathComponent }

    var avatarImage: UIImage? {
        guard let url = avatarURL,
              let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    private var avatarURL: URL? {
        guard let fileName = UserDefaults.standard.string(forKey: "nearhire.avatarFileName") else { return nil }
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent(fileName)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    func saveAvatar(_ image: UIImage) throws {
        guard let data = image.jpegData(compressionQuality: 0.88) else {
            throw CocoaError(.fileWriteUnknown)
        }
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let destination = documents.appendingPathComponent("profile-avatar.jpg")
        try data.write(to: destination, options: .atomic)
        UserDefaults.standard.set(destination.lastPathComponent, forKey: "nearhire.avatarFileName")
        changed()
    }

    func saveResume(from sourceURL: URL) throws {
        let fileManager = FileManager.default
        let documents = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        if let oldURL = resumeURL { try? fileManager.removeItem(at: oldURL) }
        let destination = documents.appendingPathComponent(sourceURL.lastPathComponent)
        if fileManager.fileExists(atPath: destination.path) { try fileManager.removeItem(at: destination) }
        try fileManager.copyItem(at: sourceURL, to: destination)
        UserDefaults.standard.set(destination.lastPathComponent, forKey: "nearhire.resumeFileName")
        changed()
    }

    func toggleFavorite(_ id: Int) {
        if favorites.contains(id) { favorites.remove(id) } else { favorites.insert(id) }
        changed()
    }

    func update(jobID: Int, status: ApplicationStatus) {
        records[jobID] = status
        changed()
    }

    func removeRecord(jobID: Int) {
        records.removeValue(forKey: jobID)
        changed()
    }

    private func changed() {
        UserDefaults.standard.set(Array(favorites), forKey: "nearhire.favorites")
        UserDefaults.standard.set(Dictionary(uniqueKeysWithValues: records.map { (String($0.key), $0.value.rawValue) }), forKey: "nearhire.records")
        NotificationCenter.default.post(name: .storeDidChange, object: nil)
    }
}

struct UserProfile: Codable {
    var name: String
    var city: String
    var targetRole: String
    var salary: String
    var experience: String
    var skills: [String]

    static let `default` = UserProfile(
        name: "求职人", city: "深圳", targetRole: "iOS 开发工程师",
        salary: "15–25K", experience: "1–3 年", skills: ["Swift", "UIKit", "SnapKit", "MVVM"]
    )

    var initials: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return "我" }
        if trimmed.range(of: "[A-Za-z]", options: .regularExpression) != nil {
            return String(trimmed.prefix(2)).uppercased()
        }
        return String(trimmed.prefix(1))
    }
}
