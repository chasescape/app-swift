import Foundation

/// 冷启动路由（对齐 TVControl `TVLaunchFlow` + DailyCamera 服务端会员刷新）
enum HGLaunchFlow {
    /// 冷启动是否展示订阅页：非会员才展示（本地态；进订阅页后会再拉服务端会员）。
    static var shouldPresentSubscriptionOnLaunch: Bool {
        HGMembershipGate.shouldPresentSubscriptionFunnel
    }
}
