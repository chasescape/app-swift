//
//  IntegerSlotMachinePriceView.swift
//  ThirdLandscapeMap
//
//  Created by Cursor on 2026/6/11.
//

import UIKit
import SnapKit

/// 订阅/优惠价格解析与动画起止价
enum IntegerPriceAnimationHelper {
    
    /// 测试开关：true 时用固定起止价看动画效果
    static var useTestValues = false
    static let testStartPrice = 190
    static let testEndPrice = 129
    
    static func parsePrice(from text: String?) -> Int {
        guard let text = text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else {
            return 0
        }
        let digits = text.filter { $0.isNumber || $0 == "." }
        guard let value = Double(digits) else { return 0 }
        return Int(value.rounded())
    }
    
    static func countdownRange(
        originalText: String?,
        discountText: String?,
        fallbackOffset: Int = 61
    ) -> (start: Int, end: Int)? {
        if useTestValues {
            return (testStartPrice, testEndPrice)
        }
        
        var endPrice = parsePrice(from: discountText)
        guard endPrice > 0 else { return nil }
        
        var startPrice = parsePrice(from: originalText)
        if startPrice <= endPrice {
            startPrice = endPrice + fallbackOffset
        }
        guard startPrice > endPrice else { return nil }
        return (startPrice, endPrice)
    }

    /// 解析商品 `customConfig` JSON，如 {"beginPrice":129,"endPrice":68}
    static func customPriceRange(from customConfig: String?) -> (start: Int, end: Int)? {
        guard let raw = customConfig?.trimmingCharacters(in: .whitespacesAndNewlines),
              !raw.isEmpty,
              raw != "null",
              let data = raw.data(using: .utf8),
              let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        guard let begin = intPrice(dict["beginPrice"]),
              let end = intPrice(dict["endPrice"]),
              begin > end,
              end > 0 else {
            return nil
        }
        return (begin, end)
    }

    /// customConfig 价差：beginPrice - endPrice
    static func customPriceDifference(from customConfig: String?) -> Int? {
        guard let range = customPriceRange(from: customConfig) else { return nil }
        return range.start - range.end
    }

    /// 优先 customConfig，其次 extraDesc + discountPriceDesc
    static func priceRange(for product: ProductModel?) -> (start: Int, end: Int)? {
        if let custom = customPriceRange(from: product?.customConfig) {
            return custom
        }
        return countdownRange(
            originalText: product?.extraDescription,
            discountText: product?.discountDescription
        )
    }

    private static func intPrice(_ value: Any?) -> Int? {
        if let intValue = value as? Int { return intValue }
        if let doubleValue = value as? Double { return Int(doubleValue.rounded()) }
        if let stringValue = value as? String { return parsePrice(from: stringValue) }
        return nil
    }

    /// 展示价：优先 customConfig.endPrice
    static func displayPriceText(for product: ProductModel?) -> String {
        if let end = customPriceRange(from: product?.customConfig)?.end {
            return "\(end)"
        }
        return product?.discountDescription ?? ""
    }

    /// 端内付费卡片展示价：主推走 customConfig；非主推 discountPriceDesc 为空则取 unitPrice
    static func internalCardPriceText(for product: ProductModel?, isPrimary: Bool) -> String {
        let raw: String
        if isPrimary {
            raw = displayPriceText(for: product)
        } else {
            let discount = product?.discountDescription?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if !discount.isEmpty {
                raw = discount
            } else {
                raw = unitPriceText(for: product) ?? ""
            }
        }
        return yuanPrefixedPriceText(raw)
    }

    /// 纯数字价格补 ¥；已有 ¥ 或含非数字文案则原样返回
    static func yuanPrefixedPriceText(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return trimmed }
        if trimmed.hasPrefix("¥") { return trimmed }
        if trimmed.allSatisfy({ $0.isNumber || $0 == "." }) {
            return "¥\(trimmed)"
        }
        return trimmed
    }

    private static func unitPriceText(for product: ProductModel?) -> String? {
        guard let unitPrice = product?.detailInfo?.unitPrice, unitPrice > 0 else { return nil }
        let rounded = unitPrice.rounded()
        if unitPrice == rounded {
            return "\(Int(rounded))"
        }
        return String(format: "%.2f", unitPrice)
    }

    /// 划线原价：优先 customConfig.beginPrice；审核模式下不展示
    static func originalPriceText(for product: ProductModel?) -> String? {
        guard !SDKCore.shared.reviewStatus() else { return nil }
        guard let begin = customPriceRange(from: product?.customConfig)?.start else { return nil }
        return "原价\(begin)"
    }

    /// 端内付费卡片副标题/划线价：主推 customConfig.beginPrice；非主推 extraDesc；审核模式下不展示
    static func internalCardOriginalPriceText(for product: ProductModel?, isPrimary: Bool) -> String? {
        guard !SDKCore.shared.reviewStatus() else { return nil }
        if isPrimary {
            return originalPriceText(for: product)
        }
        let extraDesc = product?.extraDescription?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return extraDesc.isEmpty ? nil : extraDesc
    }

    static func internalCardOriginalPriceAlpha(for product: ProductModel?) -> CGFloat {
        CGFloat(product?.extraDescriptionAlpha ?? 1.0)
    }

    /// 卡片底部文案：extraDesc 优先，否则 bottomMark
    static func footerText(for product: ProductModel?) -> (text: String, alpha: CGFloat) {
        let extraDesc = product?.extraDescription?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let bottomMark = product?.bottomTag?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let text = !extraDesc.isEmpty ? extraDesc : bottomMark
        let alpha = CGFloat(product?.extraDescriptionAlpha ?? 1.0)
        return (text, alpha)
    }

    /// 仅取 bottomMark（端内付费主推卡片 footer）
    static func bottomMarkText(for product: ProductModel?) -> String? {
        let text = product?.bottomTag?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return text.isEmpty ? nil : text
    }

    /// 主推商品：defaultCheck 优先，否则第一个
    static func primaryProduct(from list: [ProductModel]?) -> ProductModel? {
        guard let list, !list.isEmpty else { return nil }
        return list.first(where: { $0.defaultSelected == true }) ?? list.first
    }
}

/// 整数老虎机价格动画配置
struct IntegerSlotMachinePriceConfiguration {
    var font: UIFont
    var textColor: UIColor
    var minDuration: TimeInterval = 3.0
    var maxDuration: TimeInterval = 5.0
    var stepDurationFactor: TimeInterval = 0.025
}

/// 单 digit 老虎机滚轮（0-9 竖条，支持小数偏移实现连续滚动）
private final class SlotMachineDigitView: UIView {

    private let slotHeight: CGFloat
    private let slotWidth: CGFloat
    private let contentView = UIView()

    init(font: UIFont, textColor: UIColor) {
        slotWidth = Self.width(for: font)
        slotHeight = ceil(font.lineHeight)

        super.init(frame: .zero)
        clipsToBounds = true

        for digit in 0...9 {
            let label = UILabel()
            label.font = font
            label.textColor = textColor
            label.textAlignment = .center
            label.text = "\(digit)"
            label.frame = CGRect(x: 0, y: CGFloat(digit) * slotHeight, width: slotWidth, height: slotHeight)
            contentView.addSubview(label)
        }

        contentView.frame = CGRect(x: 0, y: 0, width: slotWidth, height: slotHeight * 10)
        addSubview(contentView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var intrinsicContentSize: CGSize {
        CGSize(width: slotWidth, height: slotHeight)
    }

    func setScrollOffset(_ digitOffset: Double) {
        contentView.layer.removeAllAnimations()
        contentView.frame.origin.y = -CGFloat(digitOffset) * slotHeight
    }

    static func width(for font: UIFont) -> CGFloat {
        let maxWidth = (0...9)
            .map { String($0).size(withAttributes: [.font: font]).width }
            .max() ?? font.lineHeight
        return ceil(maxWidth)
    }
}

/// 整数逐步递减的老虎机价格视图（连续滚轮 + easeInOut 节奏）
final class IntegerSlotMachinePriceView: UIView {

    private let configuration: IntegerSlotMachinePriceConfiguration
    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.alignment = .bottom
        stack.spacing = 0
        stack.distribution = .fill
        return stack
    }()

    private var digitSlots: [SlotMachineDigitView] = []
    private var displayLink: CADisplayLink?
    private var currentDisplayPrice: Int = 0
    private var countdownCompletion: (() -> Void)?
    private var countdownStartTime: CFTimeInterval = 0
    private var countdownTotalDuration: TimeInterval = 0
    private var countdownStartPrice: Int = 0
    private var countdownEndPrice: Int = 0
    private var countdownStepCount: Int = 0

    init(configuration: IntegerSlotMachinePriceConfiguration) {
        self.configuration = configuration
        super.init(frame: .zero)
        setContentHuggingPriority(.required, for: .horizontal)
        setContentCompressionResistancePriority(.required, for: .horizontal)
        addSubview(stackView)
        stackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    override var intrinsicContentSize: CGSize {
        let digitWidth = SlotMachineDigitView.width(for: configuration.font)
        let height = ceil(configuration.font.lineHeight)
        guard !digitSlots.isEmpty else {
            return CGSize(width: digitWidth, height: height)
        }
        return CGSize(width: digitWidth * CGFloat(digitSlots.count), height: height)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        stopCountdown()
    }

    func prepare(startPrice: Int, endPrice: Int) {
        rebuildDigitSlots(for: max(startPrice, endPrice))
    }
    
    func setPrice(_ price: Int, animated: Bool) {
        applyPriceDisplayImmediate(to: price)
        currentDisplayPrice = price
    }
    
    /// 连续滚轮递减，整体节奏 easeInOut（慢→快→慢），帧间无停顿
    func startCountdown(from startPrice: Int, to endPrice: Int, completion: (() -> Void)? = nil) {
        stopCountdown()
        countdownCompletion = completion
        
        guard startPrice > endPrice else {
            setPrice(endPrice, animated: false)
            completion?()
            return
        }
        
        prepare(startPrice: startPrice, endPrice: endPrice)
        setPrice(startPrice, animated: false)
        
        countdownStartPrice = startPrice
        countdownEndPrice = endPrice
        countdownStepCount = startPrice - endPrice
        countdownTotalDuration = min(
            max(Double(countdownStepCount) * configuration.stepDurationFactor, configuration.minDuration),
            configuration.maxDuration
        )
        countdownStartTime = CACurrentMediaTime()
        
        let link = CADisplayLink(target: self, selector: #selector(handleCountdownFrame))
        displayLink = link
        link.add(to: .main, forMode: .common)
    }
    
    func stopCountdown() {
        displayLink?.invalidate()
        displayLink = nil
        countdownCompletion = nil
    }
    
    @objc private func handleCountdownFrame() {
        let elapsed = CACurrentMediaTime() - countdownStartTime
        let progress = min(elapsed / countdownTotalDuration, 1.0)
        let easedProgress = Self.easeInOutCubic(progress)
        let stepFloat = Double(countdownStepCount) * easedProgress
        let completedSteps = Int(floor(stepFloat))
        let fraction = stepFloat - Double(completedSteps)
        
        let priceA = countdownStartPrice - completedSteps
        let priceB = max(countdownEndPrice, priceA - 1)
        
        applyContinuousScroll(priceA: priceA, priceB: priceB, fraction: fraction)
        
        let displayPrice = fraction < 0.0001 ? priceA : priceB
        if displayPrice != currentDisplayPrice {
            currentDisplayPrice = displayPrice
        }
        
        guard progress >= 1.0 else { return }
        
        applyPriceDisplayImmediate(to: countdownEndPrice)
        currentDisplayPrice = countdownEndPrice
        
        let completion = countdownCompletion
        stopCountdown()
        completion?()
    }
    
    private static func easeInOutCubic(_ t: Double) -> Double {
        if t < 0.5 {
            return 4 * t * t * t
        }
        return 1 - pow(-2 * t + 2, 3) / 2
    }
    
    /// 在当前整数与下一整数之间连续插值滚轮位置
    private static func interpolateDigitScroll(from: Int, to: Int, fraction: Double) -> Double {
        if from == to { return Double(from) }
        if from > to {
            return Double(from) - fraction * Double(from - to)
        }
        // 借位：0 → 9，连续滚过 1…9
        return fraction * 9.0
    }
    
    private func digitCount(for price: Int) -> Int {
        String(price).count
    }
    
    private func digitsArray(from price: Int) -> [Int] {
        String(price).compactMap { Int(String($0)) }
    }
    
    private func rebuildDigitSlots(for price: Int) {
        rebuildDigitSlots(count: digitCount(for: price))
    }
    
    private func rebuildDigitSlots(count: Int) {
        stackView.arrangedSubviews.forEach { view in
            stackView.removeArrangedSubview(view)
            view.removeFromSuperview()
        }
        digitSlots.removeAll()
        
        for _ in 0..<count {
            let slot = SlotMachineDigitView(font: configuration.font, textColor: configuration.textColor)
            digitSlots.append(slot)
            stackView.addArrangedSubview(slot)
        }
        invalidateIntrinsicContentSize()
    }

    private func applyContinuousScroll(priceA: Int, priceB: Int, fraction: Double) {
        let countA = digitCount(for: priceA)
        let countB = digitCount(for: priceB)
        
        if countA != countB {
            let displayPrice = fraction >= 0.5 ? priceB : priceA
            if digitSlots.count != digitCount(for: displayPrice) {
                rebuildDigitSlots(for: displayPrice)
            }
            applyPriceDisplayImmediate(to: displayPrice)
            return
        }
        
        if digitSlots.count != countA {
            rebuildDigitSlots(count: countA)
        }
        
        let digitsA = digitsArray(from: priceA)
        let digitsB = digitsArray(from: priceB)
        
        if fraction <= 0.0001 {
            for (index, digit) in digitsA.enumerated() {
                digitSlots[index].setScrollOffset(Double(digit))
            }
            return
        }
        
        for index in 0..<digitSlots.count {
            let fromDigit = digitsA[index]
            let toDigit = digitsB[index]
            let offset = Self.interpolateDigitScroll(from: fromDigit, to: toDigit, fraction: fraction)
            digitSlots[index].setScrollOffset(offset)
        }
    }
    
    private func applyPriceDisplayImmediate(to price: Int) {
        rebuildDigitSlots(for: price)
        let digits = digitsArray(from: price)
        for (index, digit) in digits.enumerated() {
            digitSlots[index].setScrollOffset(Double(digit))
        }
    }
}

extension ProductModel {

    /// 是否需要展示《自动续期协议》（终身/非续订商品为 false）
    var requiresAutoRenewalAgreement: Bool {
        if let property = detailInfo?.commodityProperty?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased(),
           !property.isEmpty {
            if property.contains("AUTO_RENEWAL") { return true }
            if property.contains("NO_COMSUMABLE") || property.contains("NON_CONSUMABLE") {
                return false
            }
        }

        let bottom = bottomTag?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if bottom.contains("自动续费") { return true }

        let name = remarkName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if name.contains("终身") || bottom.contains("终身") { return false }

        return false
    }
}
