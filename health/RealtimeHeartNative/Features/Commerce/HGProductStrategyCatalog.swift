import Foundation
import HelaGuadSDK

/// 与后台 `queryCommodityInfo` 的 `groupType` 对齐（同 TVControl）。
enum HGProductStrategyGroup: String {
    /// 冷启动订阅页（TVControl / 部分后台）
    case startGroup
    /// 新人订阅组（HelaGuad 注释里的 newUserGroup）
    case newUserGroup
    /// 端内付费页（周/年等多档）
    case defaultGroup
    /// 挽留 / 折扣等活动组
    case discountGroup
}

/// 从 HelaGuad 商品策略解析档位（封装 `EngineerschainIcinessSumo`）。
enum HGProductStrategyCatalog {
    static func viewModel(for group: HGProductStrategyGroup) -> EngineerschainIcinessSumo {
        EngineerschainIcinessSumo(detuskGlengebhardInvertebrate: group.rawValue)
    }

    static func commodities(for group: HGProductStrategyGroup) -> [HystricidaeAutomobileBarbettecarriage] {
        viewModel(for: group).railUmbrian
    }

    static func defaultCommodity(for group: HGProductStrategyGroup) -> HystricidaeAutomobileBarbettecarriage? {
        viewModel(for: group).realiseImpaleLeftoversFee
    }

    private static let startFlowGroups: [HGProductStrategyGroup] = [
        .startGroup, .newUserGroup, .defaultGroup
    ]

    /// 冷启动订阅页：依次尝试 startGroup → newUserGroup → defaultGroup。
    static func startFlowCommodity() -> HystricidaeAutomobileBarbettecarriage? {
        for group in startFlowGroups {
            if let item = defaultCommodity(for: group) { return item }
            let list = commodities(for: group)
            if let first = list.first { return first }
        }
        return nil
    }

    /// 冷启动订阅页使用的策略组（与购买档位兜底顺序一致）。
    static func startFlowStrategyGroup() -> HGProductStrategyGroup {
        for group in startFlowGroups {
            if subscriptionCardDescription(for: group) != nil { return group }
            if defaultCommodity(for: group) != nil { return group }
            if !commodities(for: group).isEmpty { return group }
        }
        return .startGroup
    }

    /// 按时效升序：最短一般为周卡，最长一般为年卡。
    static func weekAndYearCommodities(
        for group: HGProductStrategyGroup = .defaultGroup
    ) -> (week: HystricidaeAutomobileBarbettecarriage?, year: HystricidaeAutomobileBarbettecarriage?) {
        let list = commodities(for: group)
        guard !list.isEmpty else { return (nil, nil) }
        if list.count == 1 { return (list[0], nil) }
        let sorted = list.sorted {
            ($0.browbeatEdgeLassafever?.firmEbbSnoot ?? 0) < ($1.browbeatEdgeLassafever?.firmEbbSnoot ?? 0)
        }
        return (sorted.first, sorted.last)
    }

    static func commodityId(_ commodity: HystricidaeAutomobileBarbettecarriage?) -> String? {
        guard let id = commodity?.preemptFoolproofPagan, !id.isEmpty else { return nil }
        return id
    }

    /// 后台 `iosProductId`，用于 StoreKit 预检（如 jc.week / jc.nian）。
    static func iosProductId(for commodityId: String) -> String? {
        for group in [
            HGProductStrategyGroup.startGroup,
            .newUserGroup,
            .defaultGroup,
            .discountGroup
        ] {
            for item in commodities(for: group) {
                if item.preemptFoolproofPagan == commodityId {
                    let appleId = item.browbeatEdgeLassafever?.crowutCidadedepraia
                    if let appleId, !appleId.isEmpty { return appleId }
                }
            }
        }
        return nil
    }

    static func displayTitle(_ commodity: HystricidaeAutomobileBarbettecarriage) -> String {
        if let remark = commodity.rePizarro, !remark.isEmpty { return remark }
        return commodity.browbeatEdgeLassafever?.takePsilophytales ?? ""
    }

    /// SDK 后台价（过审 `unitPrice` / `discountPriceDesc` 等），不一定等于 App Store 弹窗价。
    static func displayPrice(_ commodity: HystricidaeAutomobileBarbettecarriage) -> String {
        commodity.hopskipUner()
    }

    /// 与唤起支付一致：优先 StoreKit `displayPrice`，否则回退 SDK `hopskipUner()`。
    static func purchaseAlignedPrice(for commodity: HystricidaeAutomobileBarbettecarriage) -> String {
        if let appleId = commodity.browbeatEdgeLassafever?.crowutCidadedepraia,
           !appleId.isEmpty,
           let storePrice = HGStoreKitPriceCache.displayPrice(forAppleProductId: appleId) {
            return storePrice
        }
        return displayPrice(commodity)
    }

    static func appleProductId(for commodity: HystricidaeAutomobileBarbettecarriage?) -> String? {
        guard let id = commodity?.browbeatEdgeLassafever?.crowutCidadedepraia, !id.isEmpty else { return nil }
        return id
    }

    static func prefetchStorePrices(for commodities: [HystricidaeAutomobileBarbettecarriage?]) {
        let ids = commodities.compactMap { appleProductId(for: $0) }
        HGStoreKitPriceCache.prefetch(productIds: ids)
    }

    /// 冷启动 / 订阅前：汇总各 `groupType` 的 Apple 商品 id 预热 StoreKit。
    static func appleProductIdsForLaunchPrefetch() -> [String] {
        let groups: [HGProductStrategyGroup] = [
            .startGroup, .newUserGroup, .defaultGroup, .discountGroup
        ]
        var ids: [String] = []
        for group in groups {
            for commodity in commodities(for: group) {
                if let appleId = appleProductId(for: commodity) {
                    ids.append(appleId)
                }
            }
        }
        return Array(Set(ids))
    }

    static func prefetchLaunchStoreKitPrices() async {
        let ids = appleProductIdsForLaunchPrefetch()
        if ids.isEmpty {
            prefetchStorePrices(for: [startFlowCommodity()])
            return
        }
        _ = await HGStoreKitPriceCache.loadProducts(productIds: ids)
    }

    /// 后台 `topMark`（如「解锁全部测量功能」）
    static func displayTopMark(_ commodity: HystricidaeAutomobileBarbettecarriage) -> String? {
        let mark = commodity.tortureSawpalmetto?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return mark.isEmpty ? nil : mark
    }

    static func displaySubtitle(_ commodity: HystricidaeAutomobileBarbettecarriage) -> String? {
        if let extra = commodity.pickoutSommeriver, !extra.isEmpty { return extra }
        if let mark = commodity.muddyOystercrackerBurr, !mark.isEmpty { return mark }
        return nil
    }

    /// 订阅页卡底：`rightsDesc` 优先，再回落档位 `extraDesc` 等。
    static func subscriptionCardDescription(for group: HGProductStrategyGroup) -> String? {
        let vm = viewModel(for: group)
        let rights = vm.rightsDes.trimmingCharacters(in: .whitespacesAndNewlines)
        if !rights.isEmpty { return rights }
        return introFooterText(for: group)
    }

    /// 后台 `protocolCheck`：为 true 时协议区默认勾选（与 TVControl 一致）。
    static func protocolDefaultAgreed(for group: HGProductStrategyGroup) -> Bool {
        viewModel(for: group).blockSullyGunmollMercantileagency
    }

    /// `memberIosStyleDto.mainButtonCopywriting`，展示取 `&` 前主文案（如 `立即订阅&付费107` → `立即订阅`）
    static func continueButtonTitle(for group: HGProductStrategyGroup) -> String? {
        let raw = viewModel(for: group).enchainSkateoverTragopogondubius
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty else { return nil }
        return parseMainButtonCopywriting(raw)
    }

    static func parseMainButtonCopywriting(_ raw: String) -> String {
        let segment = raw.split(separator: "&", maxSplits: 1, omittingEmptySubsequences: false).first
        let main = segment.map(String.init) ?? raw
        let trimmed = main.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? raw : trimmed
    }

    static func introFooterText(for group: HGProductStrategyGroup) -> String? {
        let vm = viewModel(for: group)
        if !vm.jogSpoonfeedAdh.isEmpty { return vm.jogSpoonfeedAdh }
        if let extra = vm.realiseImpaleLeftoversFee?.pickoutSommeriver, !extra.isEmpty { return extra }
        return nil
    }

    /// `memberIosStyleDto.pageMaterialUrl`（视频 / 图片素材地址）
    static func pageMaterialURL(for group: HGProductStrategyGroup) -> URL? {
        let raw = viewModel(for: group)
            .glazeoverBelittleFamilyramphastidaeLiquaemin
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty, let url = URL(string: raw) else { return nil }
        return url
    }

    /// 挽留方案页：后台 `groupName` 挽留多为 `newUserGroup`
    static func retentionPageMaterialURL() -> URL? {
        for group in [HGProductStrategyGroup.newUserGroup, .discountGroup, .defaultGroup] {
            if let url = pageMaterialURL(for: group) { return url }
        }
        return nil
    }

    static func retentionGroup() -> HGProductStrategyGroup {
        for group in [HGProductStrategyGroup.newUserGroup, .discountGroup, .defaultGroup] {
            let rights = viewModel(for: group).rightsDes.trimmingCharacters(in: .whitespacesAndNewlines)
            if !rights.isEmpty, !commodities(for: group).isEmpty {
                return group
            }
        }
        if !commodities(for: .newUserGroup).isEmpty { return .newUserGroup }
        if !commodities(for: .discountGroup).isEmpty { return .discountGroup }
        return .defaultGroup
    }

    /// 挽留页购买档：当前 `retentionGroup()` 下 `defaultCheck` 或首档。
    static func retentionCommodity() -> HystricidaeAutomobileBarbettecarriage? {
        let group = retentionGroup()
        if let item = defaultCommodity(for: group) { return item }
        return commodities(for: group).first
    }

    /// 挽留页权益行：后台 `rightsDesc`，按换行拆分
    static func retentionRightsLines() -> [String] {
        rightsDescLines(for: retentionGroup())
    }

    static func rightsDescLines(for group: HGProductStrategyGroup) -> [String] {
        parseMultilineRights(viewModel(for: group).rightsDes)
    }

    static func parseMultilineRights(_ raw: String) -> [String] {
        raw
            .replacingOccurrences(of: "\\n", with: "\n")
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }
}
