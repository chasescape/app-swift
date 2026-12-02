import SnapKit
import UIKit

@MainActor
enum StartupFlow {
    /// 系统 LaunchScreen 结束后的首屏；订阅 AB 未完成时延续开屏画面，避免先渲染 A 再切 B。
    static func rootViewControllerAfterLaunchCommerce() -> UIViewController {
        if !StartupStore.shared.hasAcceptedDisclaimer {
            return UINavigationController(rootViewController: DisclaimerViewController())
        }
        if !StartupStore.shared.hasCompletedGuide {
            return UINavigationController(rootViewController: OnboardingViewController())
        }
        if HGLaunchFlow.shouldPresentSubscriptionOnLaunch {
            return LaunchCommerceWaitingViewController()
        }
        return RootTabBarController()
    }

    static func transitionFromLaunchScreen(in window: UIWindow) {
        replaceRoot(on: window, with: rootViewControllerAfterLaunchCommerce())
    }

    /// SDK 会员刷新后：服务端已是 VIP 却停在订阅/挽留/路由页时，切主 Tab。
    static func reconcileRootAfterCommerceReady(in window: UIWindow) {
        let root = window.rootViewController

        if HGLaunchFlow.shouldPresentSubscriptionOnLaunch {
            // AB 与会员态完成后才创建订阅页，确保首帧就是最终 A/B 样式。
            // 首次免责声明和引导页不在这里打断，完成引导时会再次执行会员门禁。
            if root is RootTabBarController || root is LaunchCommerceWaitingViewController {
                setRootSubscription(on: window)
            }
            return
        }

        if root is LaunchCommerceWaitingViewController {
            showMain(in: window)
            return
        }

        if isColdStartSubscriptionRoot(root) {
            showMain(in: window)
            return
        }
        if subscriptionFunnelIsVisible(on: root) {
            showMain(in: window)
        }
    }

    private static func isColdStartSubscriptionRoot(_ root: UIViewController?) -> Bool {
        guard let nav = root as? UINavigationController else { return false }
        return nav.viewControllers.first is SubscriptionViewController
    }

    private static func subscriptionFunnelIsVisible(on root: UIViewController?) -> Bool {
        guard let nav = root as? UINavigationController else { return false }
        return nav.viewControllers.contains { isSubscriptionFunnelScreen($0) }
    }

    static func isSubscriptionFunnelScreen(_ viewController: UIViewController) -> Bool {
        viewController is SubscriptionViewController
            || viewController is SubscriptionRejectReasonViewController
            || viewController is SubscriptionFeedbackReceivedViewController
            || viewController is SubscriptionTrialOfferViewController
    }

    static func makeSubscriptionStartupRoot() -> UIViewController {
        SubscriptionFlowPresenter.makeStartupRoot {
            guard let window = (UIApplication.shared.delegate as? AppDelegate)?.window else { return }
            showMain(in: window)
        }
    }

    static func showMain(from viewController: UIViewController) {
        guard let window = viewController.view.window else { return }
        window.backgroundColor = AppColor.background
        // 引导结束：先留在引导页等 SDK/会员，再一次性切订阅或主 Tab（避免中间空白路由页闪屏）
        if HGLaunchFlow.shouldPresentSubscriptionOnLaunch {
            Task { @MainActor in
                await prepareForSubscriptionGate()
                if HGMembershipGate.shouldPresentSubscriptionFunnel {
                    setRootSubscription(on: window)
                } else {
                    showMain(in: window)
                }
            }
            return
        }
        showMain(in: window)
    }

    static func showMain(in window: UIWindow) {
        HealthStore.shared.warmUpCloudMeasurementsAtLaunch()
        replaceRoot(on: window, with: RootTabBarController())
    }

    private static func prepareForSubscriptionGate() async {
        // 不能只等 SDK configured；订阅页必须等 AB 后置步骤完成后再创建。
        await HGLaunchCommerce.awaitSubscriptionStyleReady()
        let isVip = await HGMembershipGate.refreshFromServerIfPossible()
        // 调试切换 deviceId 后 launch commerce 可能已是 ready；订阅页创建前再拉一次，
        // 避免切换瞬间的空值 / 旧缓存把本应为 B 的设备固定成 A。
        if !isVip, HGCommerceSDK.isConfigured {
            await HGCommerceSDK.refreshSubscriptionStyleVariant()
        }
    }

    private static func setRootSubscription(on window: UIWindow) {
        let root = makeSubscriptionStartupRoot()
        preloadSubscriptionView(in: root)
        replaceRoot(on: window, with: root)
    }

    private static func preloadSubscriptionView(in root: UIViewController) {
        guard let nav = root as? UINavigationController else { return }
        nav.loadViewIfNeeded()
        nav.viewControllers.first?.loadViewIfNeeded()
    }

    private static func replaceRoot(on window: UIWindow, with root: UIViewController) {
        window.backgroundColor = AppColor.background
        let transition = CATransition()
        transition.type = .fade
        transition.duration = 0.25
        window.layer.add(transition, forKey: "rootTransition")
        window.rootViewController = root
    }
}

/// 冷启动商业化与订阅 AB 的无闪烁占位页；视觉与系统 LaunchScreen 保持一致。
private final class LaunchCommerceWaitingViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 220 / 255, green: 240 / 255, blue: 241 / 255, alpha: 1)

        let launchImageView = UIImageView(image: UIImage(named: "LaunchPageV2"))
        launchImageView.contentMode = .scaleAspectFill
        launchImageView.clipsToBounds = true
        view.addSubview(launchImageView)
        launchImageView.snp.makeConstraints { $0.edges.equalToSuperview() }
    }
}

/// 使用前请了解（Figma `1621:53226`）
final class DisclaimerViewController: UIViewController {
    /// 与 Figma 页面底、banner 图底一致（`#e8eeee`，同 `AppColor.background`）
    private let pageBackground = AppColor.background
    private let bodyColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
    private let tipColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = pageBackground
        navigationItem.hidesBackButton = true
        configureContent()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        HGAnalytics.Guide.track(
            HGAnalyticsState.Guide.disclaimerShow,
            extra: [HGAnalyticsState.Guide.objectString1Key: HGAnalyticsLaunchTiming.splashDwellSecondsString()]
        )
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    private func configureContent() {
        let bottom = UIView()
        view.addSubview(bottom)

        let accept = PrimaryButton(title: "我已了解，继续使用")
        accept.addTarget(self, action: #selector(acceptDisclaimer), for: .touchUpInside)
        bottom.addSubview(accept)

        let tip = UILabel()
        tip.text = "继续使用即表示您已阅读并同意以上健康提示。使用扫脸检测功能前，我们还会再次征求您的授权。"
        tip.font = .systemFont(ofSize: 12)
        tip.textColor = tipColor
        tip.textAlignment = .center
        tip.numberOfLines = 0
        bottom.addSubview(tip)

        bottom.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview()
            $0.bottom.equalTo(view.safeAreaLayoutGuide)
        }
        accept.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(48)
        }
        tip.snp.makeConstraints {
            $0.top.equalTo(accept.snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview().inset(46)
            $0.bottom.equalToSuperview().inset(8)
        }

        // 顶区装饰固定在屏幕顶部（设计稿 banner 高 238 @375），避免在 ScrollView 里 aspectFit + 右偏导致「歪」
        let bannerHeightGuide = UILayoutGuide()
        view.addLayoutGuide(bannerHeightGuide)
        bannerHeightGuide.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.height.equalTo(view.snp.width).multipliedBy(238.0 / 375.0)
        }

        let bannerContainer = UIView()
        bannerContainer.backgroundColor = pageBackground
        bannerContainer.clipsToBounds = true
        view.addSubview(bannerContainer)
        bannerContainer.snp.makeConstraints {
            $0.edges.equalTo(bannerHeightGuide)
        }

        let banner = UIImageView(image: UIImage(named: "health_disclaimer_banner"))
        banner.contentMode = .scaleAspectFill
        banner.clipsToBounds = true
        bannerContainer.addSubview(banner)
        banner.snp.makeConstraints { $0.edges.equalToSuperview() }

        let scroll = UIScrollView()
        scroll.alwaysBounceVertical = true
        scroll.showsVerticalScrollIndicator = false
        // 必须透明，否则会盖住下层 banner 图
        scroll.backgroundColor = .clear
        view.addSubview(scroll)

        let content = UIView()
        content.backgroundColor = .clear
        scroll.addSubview(content)

        let card = makeInfoCard()
        content.addSubview(card)

        scroll.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.bottom.equalTo(bottom.snp.top)
        }
        content.snp.makeConstraints {
            $0.edges.equalToSuperview()
            $0.width.equalTo(scroll)
        }
        card.snp.makeConstraints {
            $0.top.equalToSuperview().offset(179)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.bottom.equalToSuperview().inset(16)
        }

        view.bringSubviewToFront(scroll)
        view.bringSubviewToFront(bottom)
    }

    private func makeInfoCard() -> UIView {
        let card = DisclaimerGlassCard()
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 20
        card.addSubview(stack)
        stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 24, left: 16, bottom: 24, right: 16)) }

        let items: [(String, String)] = [
            (
                "1、本应用并非医疗产品",
                "本应用仅提供日常健康数据的记录、估算与参考，不用于疾病的诊断、治疗、监测或医疗决策。若身体感到不适，请及时咨询执业医师。"
            ),
            (
                "2、我们不提供医疗建议",
                "血压、血糖可由您根据外部设备读数手动记录；脉率由手机摄像头与闪光灯采集的光电容积脉搏波信号估算；血压等指标也可由手机摄像头采集面部血流特征估算得出，结果受环境光线、测量状态等因素影响，仅供日常健康参考，不能替代专业医疗设备的测量结果。"
            ),
            (
                "3、关于你的数据",
                "使用扫脸检测时，摄像头画面仅在本机用于提取面部血流特征，原始视频不会上传或保存。我们仅上传加密后的特征数据用于生成健康报告，不用于其他任何用途。"
            )
        ]
        items.forEach { stack.addArrangedSubview(makeSection(title: $0.0, body: $0.1)) }
        return card
    }

    private func makeSection(title: String, body: String) -> UIView {
        let wrap = UIStackView()
        wrap.axis = .vertical
        wrap.spacing = 8

        let t = UILabel()
        t.text = title
        t.font = .systemFont(ofSize: 16, weight: .semibold)
        t.textColor = AppColor.text

        let b = UILabel()
        b.numberOfLines = 0
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineHeightMultiple = 1.5
        b.attributedText = NSAttributedString(
            string: body,
            attributes: [
                .font: UIFont.systemFont(ofSize: 14),
                .foregroundColor: bodyColor,
                .paragraphStyle: paragraph
            ]
        )

        wrap.addArrangedSubview(t)
        wrap.addArrangedSubview(b)
        return wrap
    }

    @objc private func acceptDisclaimer() {
        HGAnalytics.Guide.track(HGAnalyticsState.Guide.disclaimerAccept)
        StartupStore.shared.acceptDisclaimer()
        navigationController?.setViewControllers([OnboardingViewController()], animated: true)
    }
}

private final class DisclaimerGlassCard: UIView {
    private let fill = CAGradientLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.cornerRadius = 20
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.cgColor
        clipsToBounds = true
        fill.colors = [
            UIColor.white.withAlphaComponent(0.43).cgColor,
            UIColor.white.withAlphaComponent(0.8).cgColor
        ]
        fill.startPoint = CGPoint(x: 0.5, y: 0)
        fill.endPoint = CGPoint(x: 0.5, y: 1)
        layer.insertSublayer(fill, at: 0)
    }

    required init?(coder: NSCoder) { nil }

    override func layoutSubviews() {
        super.layoutSubviews()
        fill.frame = bounds
    }
}

/// 启动引导三页（Figma `1732:46052` / `1732:46127` / `1732:46174`）
final class OnboardingViewController: UIViewController, UIScrollViewDelegate {
    /// Figma「文案 / 引导标题区」三页一致；文案区略高于稿 87pt，避免 15pt×2 行 + 行距被裁成单行
    private enum OnboardingCopyLayout {
        static let copyHeightRatio: CGFloat = 102.0 / 569.0
        static let titleBandHeightRatio: CGFloat = 1.0 - 0.6331
        static let titleSubtitleGap: CGFloat = 10
        static let subtitleBottomInset: CGFloat = 8
        static let subtitleLeadingRatio: CGFloat = 0.0604
        static let subtitleTrailingRatio: CGFloat = 0.0574
        static let titleHeight: CGFloat = 28
    }

    private struct Page {
        let illustration: String?
        let titleImage: String?
        let subtitle: String?
        /// 无拆分素材时用整卡图（第 3 页）
        let fallbackCard: String?
    }

    private let gradientLayer = CAGradientLayer()
    private let scrollView = UIScrollView()
    private let pageStack = UIStackView()
    private let pageDots = OnboardingPageDotsView(count: 3)
    private let continueButton = ShineContinueButton(enablesBreathing: false)
    private var currentPage = 0
    private var trackedOnboardingShowIndexes = Set<Int>()

    private let pages: [Page] = [
        Page(
            illustration: "onboarding_p1_illust",
            titleImage: "onboarding_p1_title",
            subtitle: "30 秒扫脸快速检测，无需额外设备，快速采集生理信号，实时追踪身体各项状态变化",
            fallbackCard: nil
        ),
        Page(
            illustration: "onboarding_p2_illust",
            titleImage: "onboarding_p2_title",
            subtitle: "依托血谱光学成像技术，通过光学采集体表血流信号，无创获取你的心率生理数据",
            fallbackCard: nil
        ),
        Page(
            illustration: "onboarding_p3_illust",
            titleImage: "onboarding_p3_title",
            subtitle: "一次检测产出 10 项健康指标，血压、心率、HRV 等数据可视化，随时查看身体评估结果",
            fallbackCard: nil
        )
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        configureBackground()
        configureChrome()
        configurePages()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        trackGuidePageShow(currentPage)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }

    private func trackGuidePageShow(_ index: Int) {
        guard pages.indices.contains(index) else { return }
        guard trackedOnboardingShowIndexes.insert(index).inserted else { return }
        HGAnalytics.Guide.track(HGAnalyticsState.Guide.onboardingShows[index])
    }

    private func trackGuidePageClick(_ index: Int) {
        guard (0..<3).contains(index) else { return }
        HGAnalytics.Guide.track(HGAnalyticsState.Guide.onboardingClicks[index])
    }

    private func configureBackground() {
        gradientLayer.colors = [
            AppColor.primary.cgColor,
            UIColor(red: 220 / 255, green: 241 / 255, blue: 243 / 255, alpha: 1).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(gradientLayer, at: 0)
        view.backgroundColor = AppColor.background
    }

    private func configureChrome() {
        continueButton.title = "继续"
        continueButton.addTarget(self, action: #selector(continueTapped), for: .touchUpInside)
        view.addSubview(continueButton)
        view.addSubview(pageDots)

        continueButton.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(16)
            $0.height.equalTo(ShineContinueButtonLayout.height)
        }
        pageDots.snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.bottom.equalTo(continueButton.snp.top).offset(-16)
            $0.height.equalTo(4)
        }
        pageDots.setCurrent(0)
    }

    private func configurePages() {
        scrollView.isPagingEnabled = true
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.delegate = self
        scrollView.bounces = false
        view.insertSubview(scrollView, belowSubview: pageDots)

        pageStack.axis = .horizontal
        pageStack.alignment = .fill
        pageStack.distribution = .fillEqually
        scrollView.addSubview(pageStack)

        for page in pages {
            pageStack.addArrangedSubview(makePage(page))
        }

        scrollView.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.bottom.equalTo(pageDots.snp.top).offset(-12)
        }
        pageStack.snp.makeConstraints {
            $0.edges.equalToSuperview()
            $0.height.equalTo(scrollView)
        }
        for page in pageStack.arrangedSubviews {
            page.snp.makeConstraints { $0.width.equalTo(scrollView.snp.width) }
        }
    }

    private func makePage(_ model: Page) -> UIView {
        let page = UIView()
        // Figma：白卡 331×569 @ top≈96；标题区叠在卡底，不挤占插画
        let card = UIView()
        card.backgroundColor = .white
        card.layer.cornerRadius = 24
        card.clipsToBounds = true
        page.addSubview(card)
        card.snp.makeConstraints {
            $0.top.equalTo(page.safeAreaLayoutGuide).offset(52)
            $0.leading.trailing.equalToSuperview().inset(22)
            $0.height.equalTo(card.snp.width).multipliedBy(569.0 / 331.0)
            $0.bottom.lessThanOrEqualToSuperview().inset(8)
        }

        if let fallback = model.fallbackCard {
            let image = UIImageView(image: UIImage(named: fallback))
            image.contentMode = .scaleAspectFill
            image.clipsToBounds = true
            card.addSubview(image)
            image.snp.makeConstraints { $0.edges.equalToSuperview() }
            return page
        }

        let illust = UIImageView(image: UIImage(named: model.illustration ?? ""))
        // 插画铺满白卡；文案叠在卡底留白（Figma `1732:46127` 标题区约 82%↓）
        illust.contentMode = .scaleAspectFill
        illust.clipsToBounds = true
        card.addSubview(illust)
        illust.snp.makeConstraints { $0.edges.equalToSuperview() }

        attachOnboardingCopy(to: card, titleImageName: model.titleImage, subtitle: model.subtitle)
        return page
    }

    private func attachOnboardingCopy(to card: UIView, titleImageName: String?, subtitle text: String?) {
        let copy = UIView()
        copy.isUserInteractionEnabled = false
        copy.backgroundColor = .clear
        card.addSubview(copy)
        copy.snp.makeConstraints {
            $0.leading.trailing.bottom.equalToSuperview()
            $0.height.equalTo(card.snp.height).multipliedBy(OnboardingCopyLayout.copyHeightRatio)
        }

        let titleBand = UIView()
        titleBand.isUserInteractionEnabled = false
        copy.addSubview(titleBand)
        titleBand.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.height.equalTo(copy.snp.height).multipliedBy(OnboardingCopyLayout.titleBandHeightRatio)
        }

        let titleImage = UIImage(named: titleImageName ?? "")
        let title = UIImageView(image: titleImage)
        title.contentMode = .scaleAspectFit
        titleBand.addSubview(title)

        let titleWidth: CGFloat = {
            guard let img = titleImage, img.size.height > 0 else { return 227 }
            return OnboardingCopyLayout.titleHeight * img.size.width / img.size.height
        }()
        title.snp.makeConstraints {
            $0.center.equalToSuperview()
            $0.height.equalTo(OnboardingCopyLayout.titleHeight)
            $0.width.equalTo(titleWidth).priority(.high)
            $0.leading.greaterThanOrEqualToSuperview()
            $0.trailing.lessThanOrEqualToSuperview()
        }

        let subtitle = UILabel()
        subtitle.textAlignment = .center
        subtitle.numberOfLines = 0
        subtitle.lineBreakMode = .byWordWrapping
        subtitle.setContentCompressionResistancePriority(.required, for: .vertical)
        subtitle.setContentHuggingPriority(.required, for: .vertical)
        let subColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 0.8)
        let subPara = NSMutableParagraphStyle()
        subPara.alignment = .center
        subPara.lineHeightMultiple = 1.3
        if let text {
            subtitle.attributedText = NSAttributedString(
                string: text,
                attributes: [
                    .font: UIFont.systemFont(ofSize: 15),
                    .foregroundColor: subColor,
                    .paragraphStyle: subPara
                ]
            )
        }

        copy.addSubview(subtitle)
        let subtitleWidthRatio = 1 - OnboardingCopyLayout.subtitleLeadingRatio - OnboardingCopyLayout.subtitleTrailingRatio
        subtitle.snp.makeConstraints {
            $0.top.equalTo(titleBand.snp.bottom).offset(OnboardingCopyLayout.titleSubtitleGap)
            $0.centerX.equalToSuperview()
            $0.width.equalTo(copy.snp.width).multipliedBy(subtitleWidthRatio)
            $0.bottom.lessThanOrEqualToSuperview().inset(OnboardingCopyLayout.subtitleBottomInset)
        }
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let page = resolvedPageIndex(from: scrollView)
        guard pages.indices.contains(page), page != currentPage else { return }
        currentPage = page
        pageDots.setCurrent(page)
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        commitPageFromScroll(scrollView)
    }

    func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
        commitPageFromScroll(scrollView)
    }

    private func resolvedPageIndex(from scrollView: UIScrollView) -> Int {
        let width = max(scrollView.bounds.width, 1)
        let page = Int((scrollView.contentOffset.x / width).rounded())
        return min(max(page, 0), pages.count - 1)
    }

    private func commitPageFromScroll(_ scrollView: UIScrollView) {
        let page = resolvedPageIndex(from: scrollView)
        guard pages.indices.contains(page) else { return }
        currentPage = page
        pageDots.setCurrent(page)
        trackGuidePageShow(page)
    }

    @objc private func continueTapped() {
        trackGuidePageClick(currentPage)
        guard currentPage >= pages.count - 1 else {
            let next = currentPage + 1
            scrollView.setContentOffset(CGPoint(x: CGFloat(next) * scrollView.bounds.width, y: 0), animated: true)
            return
        }
        StartupStore.shared.completeGuide()
        StartupFlow.showMain(from: self)
    }
}

/// 引导分页：当前页为胶囊，其余为圆点
private final class OnboardingPageDotsView: UIView {
    private let stack = UIStackView()
    private var dots: [UIView] = []
    private let count: Int

    init(count: Int) {
        self.count = count
        super.init(frame: .zero)
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 2
        addSubview(stack)
        stack.snp.makeConstraints { $0.edges.equalToSuperview() }
        for _ in 0..<count {
            let dot = UIView()
            dot.backgroundColor = UIColor(red: 181 / 255, green: 220 / 255, blue: 220 / 255, alpha: 1)
            dot.layer.cornerRadius = 2
            stack.addArrangedSubview(dot)
            dots.append(dot)
            dot.snp.makeConstraints { $0.size.equalTo(4) }
        }
    }

    required init?(coder: NSCoder) { nil }

    func setCurrent(_ index: Int) {
        for (i, dot) in dots.enumerated() {
            let active = i == index
            dot.backgroundColor = active
                ? AppColor.primary
                : UIColor(red: 181 / 255, green: 220 / 255, blue: 220 / 255, alpha: 1)
            dot.snp.remakeConstraints {
                $0.height.equalTo(4)
                $0.width.equalTo(active ? 14 : 4)
            }
            dot.layer.cornerRadius = 2
        }
    }
}
