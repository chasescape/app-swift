//
//  KeyboardSettingsViewController.swift
//  VeryFriendBoard
//
//  Created by smk on 2026/7/10.
//

import Foundation
import UIKit
import SnapKit
import BoardCoreKit
import VeryFriendlyBoardBaseSDK

private struct KeyboardSortItem: Equatable {
    let id: String
    let title: String
    let iconName: String
}

final class KeyboardSettingsViewController: UIViewController {

    /// 是否显示手写与笔画选项（默认隐藏，后续可设为 true 显示）
    var showHandwriteAndStroke: Bool = false {
        didSet {
            guard isViewLoaded else { return }
            sortItems = sortedItemsFromBoardManager()
            sortGridView.items = sortItems
        }
    }

    private let defaultSortItems: [KeyboardSortItem] = [
       // KeyboardSortItem(id: "handwrite", title: "手写", iconName: "keyboard_ic_handwrite"),
        KeyboardSortItem(id: /* pinyin9 */ "7/4apis5V/mMoLLI65PZQg==".qr_decrypt(), title: /* 拼音9键 */ "0BXW+4E0/px4n1mz0otciQ==".qr_decrypt(), iconName: /* keyboard_ic_pinyin9 */ "295Q3rZBA17frinGmqum7L0t3g98iK1DAkdou38seL4=".qr_decrypt()),
        KeyboardSortItem(id: /* pinyin26 */ "YGlmc83X5/y5rlfoK6Ozpw==".qr_decrypt(), title: /* 拼音26键 */ "pjIYSCsMj3uu3aZV7xrf8Q==".qr_decrypt(), iconName: /* keyboard_ic_pinyin26 */ "295Q3rZBA17frinGmqum7HKe4+tyV58zxv5MJP7TupI=".qr_decrypt()),
        KeyboardSortItem(id: /* english26 */ "AngSTbntJClGASckVaR+Rw==".qr_decrypt(), title: /* 英文26键 */ "L2Dvh6xJaybszgkSniAeRA==".qr_decrypt(), iconName: /* keyboard_ic_english26 */ "nyT4SWK9RJYODhbzKRSpSplV6+/dDcHfPxQO05GF9X8=".qr_decrypt()),
       // KeyboardSortItem(id: "stroke", title: "笔画", iconName: "keyboard_ic_stroke")
    ]

    private lazy var sortItems: [KeyboardSortItem] = sortedItemsFromBoardManager()

    private var isInputBroadcastOn: Bool {
        get {
            return BoardManager.shared.isInputBroadcastEnabled()
        }
        set {
            BoardManager.shared.setInputBroadcastEnabled(newValue)
        }
    }

    private lazy var fixedCardView = KeyboardContentCard.makeView()

    private lazy var scrollView = KeyboardContentCard.makeScrollView()

    private lazy var contentView = UIView()

    private lazy var inputBroadcastSwitch: KeyboardToggleSwitch = {
        let toggle = KeyboardToggleSwitch()
        toggle.isOn = isInputBroadcastOn
        toggle.onValueChanged = { [weak self] isOn in
            self?.handleInputBroadcastToggle(isOn)
        }
        return toggle
    }()

    private lazy var inputBroadcastStatusLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adapt(15))
        label.textColor = UIColor.hex(/* #666666 */ "+0mlEejlbLy4uWY1tB6PSg==".qr_decrypt())
        return label
    }()

    private lazy var sortGridView: KeyboardSortGridView = {
        let grid = KeyboardSortGridView()
        grid.items = sortItems
        grid.onOrderChanged = { [weak self] items in
            self?.sortItems = items
            BoardManager.shared.setKeyboardSortOrder(items.map(\.id))
            BuryUploadUtil.keyboardTabActivity(activityState: "调整键盘排序")
            #if DEBUG
            let order = items.map(\.title).joined(separator: /*  →  */ "GzgzyCi+jemF58cxbDkV3Q==".qr_decrypt())
            print("[键盘排序] 当前顺序: \(order)")
            #endif
        }
        return grid
    }()

    private lazy var voiceStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = adapt(13)
        return stack
    }()

    private var voiceButtons: [String: UIButton] = [:]

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        setupUI()
        refreshInputBroadcastLabel()
        rebuildVoiceRows()
        setupDarwinObserver()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshSortItems()
    }

    private static let cDarwinCallback: CFNotificationCallback = { _, observer, _, _, _ in
        guard let observer = observer else { return }
        let vc = Unmanaged<KeyboardSettingsViewController>.fromOpaque(observer).takeUnretainedValue()
        DispatchQueue.main.async {
            vc.handleSortOrderChange()
        }
    }

    private func setupDarwinObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(handleSortOrderChange), name: NSNotification.Name("KeyboardSortOrderDidChange"), object: nil)
        
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        let observer = Unmanaged.passUnretained(self).toOpaque()
        CFNotificationCenterAddObserver(
            center,
            observer,
            Self.cDarwinCallback,
            BoardManager.sortOrderChangedDarwinNotificationName,
            nil,
            .deliverImmediately
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        let observer = Unmanaged.passUnretained(self).toOpaque()
        CFNotificationCenterRemoveObserver(center, observer, CFNotificationName(rawValue: BoardManager.sortOrderChangedDarwinNotificationName), nil)
    }

    @objc private func handleSortOrderChange() {
        refreshSortItems()
    }

    func refreshSortItems() {
        sortItems = sortedItemsFromBoardManager()
        sortGridView.items = sortItems
    }

}

// MARK: - Setup

private extension KeyboardSettingsViewController {

    func setupUI() {
        view.addSubview(fixedCardView)
        fixedCardView.addSubview(scrollView)
        scrollView.addSubview(contentView)
        KeyboardContentCard.installBackground(on: contentView)

        KeyboardContentCard.applyFixedConstraints(to: fixedCardView)
        KeyboardContentCard.applyScrollStyle(to: scrollView)

        scrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }

        contentView.backgroundColor = .clear

        let inputSection = makeInputBroadcastSection()
        let sortSection = makeSortSection()
        let voiceSection = makeVoiceSection()

        contentView.addSubview(inputSection)
        contentView.addSubview(voiceSection)
        contentView.addSubview(sortSection)

        inputSection.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adapt(22))
            make.leading.trailing.equalToSuperview().inset(adapt(16))
        }

        sortSection.snp.makeConstraints { make in
            make.top.equalTo(inputSection.snp.bottom).offset(adapt(24))
            make.leading.trailing.equalToSuperview().inset(adapt(16))
        }

        voiceSection.snp.makeConstraints { make in
            make.top.equalTo(sortSection.snp.bottom).offset(adapt(24))
            make.leading.trailing.equalToSuperview().inset(adapt(16))
            make.bottom.equalToSuperview().offset(-adapt(20))
        }
    }

    func makeSectionTitle(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: adapt(17), weight: .medium)
        label.textColor = UIColor.hex(/* #333333 */ "DvnCHMstzPPyXwh3LfjI6Q==".qr_decrypt())
        return label
    }

    func makeInputBroadcastSection() -> UIView {
        let section = UIView()
        let title = makeSectionTitle(/* 输入播报 */ "WtPlW+JGg77hU7W6V8Ls8g==".qr_decrypt())

        let row = UIView()
        row.backgroundColor = UIColor.hex(/* #EEF1FE */ "s//9iSiwjbRl99T1noAL6Q==".qr_decrypt())
        row.layer.cornerRadius = adapt(12)

        row.addSubview(inputBroadcastStatusLabel)
        row.addSubview(inputBroadcastSwitch)

        inputBroadcastStatusLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adapt(16))
            make.centerY.equalToSuperview()
        }

        inputBroadcastSwitch.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-adapt(16))
            make.centerY.equalToSuperview()
            make.width.equalTo(adapt(39))
            make.height.equalTo(adapt(21))
        }

        section.addSubview(title)
        section.addSubview(row)

        title.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }

        row.snp.makeConstraints { make in
            make.top.equalTo(title.snp.bottom).offset(adapt(14))
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(adapt(54))
        }

        return section
    }

    func makeSortSection() -> UIView {
        let section = UIView()
        section.clipsToBounds = false
        let title = makeSectionTitle(/* 键盘排序 */ "vKr1sybEKP8GdaK5AROC5Q==".qr_decrypt())

        let subtitle = UILabel()
        subtitle.text = /* 拖动以调整排序 */ "9DI76j7/+DAZ/7zsnAnUiMEW5MbS1c0JHxryrwjJk3E=".qr_decrypt()
        subtitle.font = .systemFont(ofSize: adapt(15))
        subtitle.textColor = UIColor.hex(/* #666666 */ "+0mlEejlbLy4uWY1tB6PSg==".qr_decrypt())

        let titleRow = UIView()
        titleRow.addSubview(title)
        titleRow.addSubview(subtitle)

        title.snp.makeConstraints { make in
            make.leading.top.bottom.equalToSuperview()
        }

        subtitle.snp.makeConstraints { make in
            make.trailing.centerY.equalToSuperview()
        }

        section.addSubview(titleRow)
        section.addSubview(sortGridView)

        titleRow.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }

        sortGridView.snp.makeConstraints { make in
            make.top.equalTo(titleRow.snp.bottom).offset(adapt(14))
            make.leading.trailing.bottom.equalToSuperview()
        }

        return section
    }

    func makeVoiceSection() -> UIView {
        let section = UIView()
        let title = makeSectionTitle(/* 语音输入 */ "LbIq5SvxsXsAVFSpsArQog==".qr_decrypt())

        section.addSubview(title)
        section.addSubview(voiceStackView)

        title.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }

        voiceStackView.snp.makeConstraints { make in
            make.top.equalTo(title.snp.bottom).offset(adapt(14))
            make.leading.trailing.bottom.equalToSuperview()
        }

        return section
    }

    func rebuildVoiceRows() {
        voiceStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        voiceButtons.removeAll()

        let languages = VoiceLanguageBank.shared.languages
        for (index, language) in languages.enumerated() {
            let row = makeVoiceRow(language: language, index: index)
            voiceStackView.addArrangedSubview(row)
        }
    }

    func makeVoiceRow(language: VoiceLanguageEntry, index: Int) -> UIView {
        let row = UIView()
        row.backgroundColor = UIColor.hex(/* #EEF1FE */ "s//9iSiwjbRl99T1noAL6Q==".qr_decrypt())
        row.layer.cornerRadius = adapt(12)

        let titleLabel = UILabel()
        titleLabel.text = language.title
        titleLabel.font = .systemFont(ofSize: adapt(15))
        titleLabel.textColor = UIColor.hex(/* #666666 */ "+0mlEejlbLy4uWY1tB6PSg==".qr_decrypt())

        let actionButton = UIButton(type: .custom)
        actionButton.tag = index
        actionButton.addTarget(self, action: #selector(voiceDefaultTapped(_:)), for: .touchUpInside)
        voiceButtons[language.id] = actionButton
        updateVoiceButton(actionButton, for: language)

        row.addSubview(titleLabel)
        row.addSubview(actionButton)

        titleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adapt(16))
            make.centerY.equalToSuperview()
        }

        actionButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-adapt(16))
            make.centerY.equalToSuperview()
            make.height.equalTo(adapt(32))
            make.width.equalTo(adapt(80))
        }

        row.snp.makeConstraints { make in
            make.height.equalTo(adapt(54))
        }

        return row
    }

    func updateVoiceButton(_ button: UIButton, for language: VoiceLanguageEntry, animated: Bool = false) {
        let isDefault = VoiceLanguageBank.shared.isDefault(language)
        let targetBackgroundColor = UIColor.hex(/* #5B7CFF */ "Gr82vEMGbvLHt97ifGK2Gg==".qr_decrypt()).withAlphaComponent(isDefault ? 0.4 : 1)

        let applyChanges = {
            button.setTitle(/* 设为默认 */ "pmOlGBHCUqIAW2VHIJpUGg==".qr_decrypt(), for: .normal)
            button.setTitleColor(.white, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: adapt(14))
            button.backgroundColor = targetBackgroundColor
            button.layer.borderWidth = 0
            button.layer.cornerRadius = adapt(16)
            button.isUserInteractionEnabled = !isDefault
        }

        guard animated else {
            applyChanges()
            return
        }

        UIView.animate(
            withDuration: 0.28,
            delay: 0,
            usingSpringWithDamping: 0.82,
            initialSpringVelocity: 0.5,
            options: [.curveEaseOut, .allowUserInteraction, .beginFromCurrentState],
            animations: applyChanges
        )
    }

    func refreshInputBroadcastLabel() {
        inputBroadcastStatusLabel.text = isInputBroadcastOn ? /* 输入播报已打开 */ "5UFjVAyRVXnOqYH7AcCJO1JU75YtoYTyZZVwlkNmMV4=".qr_decrypt() : /* 输入播报已关闭 */ "6UYTrsN+AdeBRWAiKp4FMdbk/02RqjJT2CgeXRMTnHA=".qr_decrypt()
    }

    func handleInputBroadcastToggle(_ isOn: Bool) {
        BuryUploadUtil.keyboardTabActivity(activityState: isOn ? "输入播报-打开" : "输入播报-关闭")
        if isOn && !AccessPassportDepot.hub.hasLoungePass {
            isInputBroadcastOn = false
            inputBroadcastSwitch.isOn = false
            refreshInputBroadcastLabel()
            presentInputBroadcastPaywall()
            return
        }

        isInputBroadcastOn = isOn
        refreshInputBroadcastLabel()
    }

    func presentInputBroadcastPaywall() {
        let payViewController = FBPayViewController(openEntrance: "开启输入播报")
        payViewController.modalPresentationStyle = .fullScreen
        present(payViewController, animated: false)
    }

    func sortedItemsFromBoardManager() -> [KeyboardSortItem] {
        
        let itemstwo = BoardManager.shared.getKeyboardSortOrder()
        print("[键盘排序] 主项目 获取到的值: \(itemstwo)")
        
        let itemMap = Dictionary(uniqueKeysWithValues: defaultSortItems.map { ($0.id, $0) })
        let items = BoardManager.shared.getKeyboardSortOrder().compactMap { itemMap[$0] }
        if showHandwriteAndStroke {
            return items
        } else {
            return items.filter { $0.id != /* handwrite */ "yqhKXlC2Druw02fYqfTXDw==".qr_decrypt() && $0.id != /* stroke */ "Dm2LF2OlqyWIeN9CSu4MlQ==".qr_decrypt() }
        }
    }
}

// MARK: - Actions

extension KeyboardSettingsViewController {

    @objc func voiceDefaultTapped(_ sender: UIButton) {
        let languages = VoiceLanguageBank.shared.languages
        guard sender.tag < languages.count else { return }
        let newLanguage = languages[sender.tag]
        guard !VoiceLanguageBank.shared.isDefault(newLanguage) else { return }

        VoiceLanguageBank.shared.setDefaultLanguage(newLanguage)
        BuryUploadUtil.keyboardTabActivity(
            activityState: "设置默认语言",
            objectString1: newLanguage.title
        )

        UIView.animate(
            withDuration: 0.1,
            delay: 0,
            options: [.curveEaseOut, .allowUserInteraction, .beginFromCurrentState],
            animations: {
                sender.transform = CGAffineTransform(scaleX: 0.94, y: 0.94)
            },
            completion: { _ in
                UIView.animate(
                    withDuration: 0.32,
                    delay: 0,
                    usingSpringWithDamping: 0.55,
                    initialSpringVelocity: 0.8,
                    options: [.curveEaseOut, .allowUserInteraction, .beginFromCurrentState],
                    animations: {
                        sender.transform = .identity
                    }
                )
            }
        )

        for language in languages {
            if let button = voiceButtons[language.id] {
                updateVoiceButton(button, for: language, animated: true)
            }
        }
    }
}

// MARK: - Sort Item View

private final class KeyboardSortItemView: UIView {

    private let iconView = UIImageView()
    private let titleLabel = UILabel()

    init(item: KeyboardSortItem) {
        super.init(frame: .zero)
        backgroundColor = UIColor.hex(/* #EEF1FE */ "s//9iSiwjbRl99T1noAL6Q==".qr_decrypt())
        layer.cornerRadius = adapt(12)
        clipsToBounds = true

        iconView.contentMode = .scaleAspectFit
        titleLabel.font = .systemFont(ofSize: adapt(15))
        titleLabel.textColor = UIColor.hex(/* #666666 */ "+0mlEejlbLy4uWY1tB6PSg==".qr_decrypt())
        titleLabel.textAlignment = .center

        addSubview(iconView)
        addSubview(titleLabel)

        iconView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adapt(14))
            make.centerX.equalToSuperview()
            make.width.height.equalTo(adapt(30))
        }

        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(iconView.snp.bottom).offset(adapt(6))
            make.leading.trailing.equalToSuperview().inset(adapt(4))
        }

        configure(with: item)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    func configure(with item: KeyboardSortItem) {
        titleLabel.text = item.title
        if let image = UIImage(named: item.iconName) {
            iconView.image = image.withRenderingMode(.alwaysOriginal)
        } else {
            iconView.image = Self.fallbackIcon(for: item.id)
        }
    }

    private static func fallbackIcon(for id: String) -> UIImage? {
        let symbolName: String
        switch id {
        case /* handwrite */ "yqhKXlC2Druw02fYqfTXDw==".qr_decrypt(): symbolName = /* hand.draw */ "uzhjIGeLD093DNDBAwfK1Q==".qr_decrypt()
        case /* pinyin9 */ "7/4apis5V/mMoLLI65PZQg==".qr_decrypt(): symbolName = /* square.grid.3x3 */ "6fhd4DbbBe0pWs5l5nLnrQ==".qr_decrypt()
        case /* pinyin26 */ "YGlmc83X5/y5rlfoK6Ozpw==".qr_decrypt(): symbolName = /* keyboard */ "rbabe9j+6+SgSHuHrIUGYA==".qr_decrypt()
        case /* english26 */ "AngSTbntJClGASckVaR+Rw==".qr_decrypt(): symbolName = /* character */ "aX9ZHxscyaPRTtKG6+yQVA==".qr_decrypt()
        case /* stroke */ "Dm2LF2OlqyWIeN9CSu4MlQ==".qr_decrypt(): symbolName = /* character.textbox */ "n9rDld1oOXHruPY1vRfjFulEytOe78QC3/g78wO8j3s=".qr_decrypt()
        default: symbolName = /* square.grid.2x2 */ "6MCmEiZ3bVEqONGE8hOohQ==".qr_decrypt()
        }
        let config = UIImage.SymbolConfiguration(pointSize: adapt(22), weight: .regular)
        return UIImage(systemName: symbolName, withConfiguration: config)?
            .withTintColor(UIColor.hex(/* #5B7CFF */ "Gr82vEMGbvLHt97ifGK2Gg==".qr_decrypt()), renderingMode: .alwaysOriginal)
    }
}

// MARK: - Sort Grid View

/// 键盘拖动排序实现
private final class KeyboardSortGridView: UIView {

    var items: [KeyboardSortItem] = [] {
        didSet {
            guard !isDragging else { return }
            rebuildItemViews()
        }
    }

    var onOrderChanged: (([KeyboardSortItem]) -> Void)?

    private let columns = 3
    private var itemViews: [KeyboardSortItemView] = []
    private var draggingView: KeyboardSortItemView?
    private var draggingIndex: Int?
    private var dragTouchOffset = CGPoint.zero
    private var isDragging = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        clipsToBounds = false
        isMultipleTouchEnabled = false
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    override var intrinsicContentSize: CGSize {
        let rowCount = max(1, (items.count + columns - 1) / columns)
        let height = CGFloat(rowCount) * itemHeight + CGFloat(max(0, rowCount - 1)) * itemSpacing
        return CGSize(width: UIView.noIntrinsicMetric, height: height)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        if itemViews.isEmpty, !items.isEmpty {
            rebuildItemViews()
            return
        }
        guard !isDragging else { return }
        layoutItemViews(animated: false)
    }

    private func rebuildItemViews() {
        itemViews.forEach { $0.removeFromSuperview() }
        itemViews = items.map { item in
            let view = KeyboardSortItemView(item: item)
            let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
            view.addGestureRecognizer(pan)
            view.isUserInteractionEnabled = true
            addSubview(view)
            return view
        }
        invalidateIntrinsicContentSize()
        layoutItemViews(animated: false)
    }

    private var itemSpacing: CGFloat { adapt(13) }
    private var itemHeight: CGFloat { adapt(83) }

    private func itemSize(for bounds: CGRect) -> CGSize {
        let totalSpacing = itemSpacing * CGFloat(columns - 1)
        let width = floor((bounds.width - totalSpacing) / CGFloat(columns))
        return CGSize(width: width, height: itemHeight)
    }

    private func slotFrame(for index: Int, in bounds: CGRect) -> CGRect {
        let size = itemSize(for: bounds)
        let col = index % columns
        let row = index / columns
        let x = CGFloat(col) * (size.width + itemSpacing)
        let y = CGFloat(row) * (size.height + itemSpacing)
        return CGRect(x: x, y: y, width: size.width, height: size.height)
    }

    private func layoutItemViews(animated: Bool, excluding excludedView: UIView? = nil) {
        let updates = {
            for (index, view) in self.itemViews.enumerated() where view !== excludedView {
                view.frame = self.slotFrame(for: index, in: self.bounds)
                view.transform = .identity
                view.alpha = 1
            }
        }
        if animated {
            UIView.animate(
                withDuration: 0.28,
                delay: 0,
                usingSpringWithDamping: 0.78,
                initialSpringVelocity: 0.6,
                options: [.curveEaseOut, .allowUserInteraction, .beginFromCurrentState]
            ) {
                updates()
            }
        } else {
            updates()
        }
    }

    private func nearestSlotIndex(for point: CGPoint) -> Int {
        var nearest = 0
        var minDistance = CGFloat.greatestFiniteMagnitude
        for index in 0..<items.count {
            let frame = slotFrame(for: index, in: bounds)
            let center = CGPoint(x: frame.midX, y: frame.midY)
            let distance = hypot(point.x - center.x, point.y - center.y)
            if distance < minDistance {
                minDistance = distance
                nearest = index
            }
        }
        return nearest
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let view = gesture.view as? KeyboardSortItemView,
              let sourceIndex = itemViews.firstIndex(where: { $0 === view }) else { return }

        let location = gesture.location(in: self)

        switch gesture.state {
        case .began:
            isDragging = true
            draggingView = view
            draggingIndex = sourceIndex
            dragTouchOffset = CGPoint(
                x: location.x - view.frame.midX,
                y: location.y - view.frame.midY
            )
            bringSubviewToFront(view)
            UIView.animate(withDuration: 0.2) {
                view.transform = CGAffineTransform(scaleX: 1.06, y: 1.06)
                view.layer.shadowColor = UIColor.black.cgColor
                view.layer.shadowOpacity = 0.12
                view.layer.shadowRadius = adapt(8)
                view.layer.shadowOffset = CGSize(width: 0, height: adapt(4))
                view.layer.masksToBounds = false
            }

        case .changed:
            guard let draggingIndex else { return }
            view.center = CGPoint(
                x: location.x - dragTouchOffset.x,
                y: location.y - dragTouchOffset.y
            )
            let targetIndex = nearestSlotIndex(for: view.center)
            guard targetIndex != draggingIndex else { return }

            let moved = items.remove(at: draggingIndex)
            items.insert(moved, at: targetIndex)
            itemViews.remove(at: draggingIndex)
            itemViews.insert(view, at: targetIndex)
            self.draggingIndex = targetIndex
            layoutItemViews(animated: true, excluding: view)

        case .ended, .cancelled:
            guard let draggingIndex else { return }
            let targetFrame = slotFrame(for: draggingIndex, in: bounds)
            UIView.animate(
                withDuration: 0.25,
                delay: 0,
                usingSpringWithDamping: 0.82,
                initialSpringVelocity: 0.5,
                options: [.curveEaseOut, .beginFromCurrentState]
            ) {
                view.transform = .identity
                view.frame = targetFrame
                view.layer.shadowOpacity = 0
                view.layer.masksToBounds = true
            } completion: { _ in
                self.isDragging = false
                self.draggingView = nil
                self.draggingIndex = nil
                self.onOrderChanged?(self.items)
            }

        default:
            break
        }
    }
}

// MARK: - Toggle Switch

final class KeyboardToggleSwitch: UIControl {

    var isOn: Bool = false {
        didSet {
            guard oldValue != isOn else { return }
            updateAppearance(animated: true)
        }
    }

    var onValueChanged: ((Bool) -> Void)?

    private static let offTrackColor = UIColor.hex(/* #DFDFE4 */ "bpnN2m514HjJQU+bvdWclg==".qr_decrypt())

    private let trackView = UIView()
    private let thumbView = UIView()
    private var thumbLeadingConstraint: Constraint?

    private var thumbTravelOffset: CGFloat {
        adapt(39) - adapt(17) - adapt(4)
    }

    override var intrinsicContentSize: CGSize {
        CGSize(width: adapt(39), height: adapt(21))
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        updateAppearance(animated: false)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    private func setupUI() {
        trackView.isUserInteractionEnabled = false
        trackView.layer.masksToBounds = true

        thumbView.backgroundColor = .white
        thumbView.isUserInteractionEnabled = false
        thumbView.layer.shadowColor = UIColor.black.cgColor
        thumbView.layer.shadowOffset = CGSize(width: 0, height: adapt(1))
        thumbView.layer.shadowRadius = adapt(2)
        thumbView.layer.shadowOpacity = 0.12

        addSubview(trackView)
        addSubview(thumbView)

        trackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        thumbView.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.width.height.equalTo(adapt(17))
            thumbLeadingConstraint = make.leading.equalToSuperview().offset(adapt(2)).constraint
        }

        addTarget(self, action: #selector(toggleTapped), for: .touchUpInside)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        trackView.layer.cornerRadius = bounds.height / 2
        thumbView.layer.cornerRadius = adapt(17) / 2
    }

    private func updateAppearance(animated: Bool) {
        let offset = isOn ? thumbTravelOffset : adapt(2)
        let trackColor = isOn ? UIColor.hex(/* #5B7CFF */ "Gr82vEMGbvLHt97ifGK2Gg==".qr_decrypt()) : Self.offTrackColor

        let updates = {
            self.trackView.backgroundColor = trackColor
            self.thumbLeadingConstraint?.update(offset: offset)
            self.layoutIfNeeded()
        }

        if animated {
            UIView.animate(withDuration: 0.22, delay: 0, options: [.curveEaseInOut], animations: updates)
        } else {
            updates()
        }
    }

    @objc private func toggleTapped() {
        isOn.toggle()
        onValueChanged?(isOn)
    }
}

// MARK: - Voice Language Bank

private struct VoiceLanguageEntry: Codable, Equatable {
    let id: String
    let title: String
}

private final class VoiceLanguageBank {

    static let shared = VoiceLanguageBank()

    private(set) var languages: [VoiceLanguageEntry] = []

    private var defaultLanguageId: String

    private init() {
        defaultLanguageId = BoardManager.shared.getVoiceDefaultLanguageId()
        loadFromBundle()
    }

    var defaultLanguage: VoiceLanguageEntry? {
        languages.first { $0.id == defaultLanguageId }
    }

    func setDefaultLanguage(_ entry: VoiceLanguageEntry) {
        guard languages.contains(entry) else { return }
        defaultLanguageId = entry.id
        BoardManager.shared.setVoiceDefaultLanguageId(entry.id)
    }

    func isDefault(_ entry: VoiceLanguageEntry) -> Bool {
        entry.id == defaultLanguageId
    }

    private func loadFromBundle() {
        guard let url = Bundle.main.url(forResource: /* voice_language_bank */ "a23iNmO7B1ER+1ZF0rfhcHJlpOOnl1jf2+ZURiqQVB0=".qr_decrypt(), withExtension: /* json */ "LbQRk2iFQV0nCjIDq2Gm8w==".qr_decrypt()) else {
            assertionFailure(/* voice_language_bank.json not found in bundle */ "a23iNmO7B1ER+1ZF0rfhcFecDj0xjJzuTNTjtwSTE7UmohK1qobAhd6POoBPLtSK".qr_decrypt())
            languages = [VoiceLanguageEntry(id: BoardManager.defaultVoiceLanguageId, title: /* 普通话 */ "1N8cg9zhTx0s6di18l82gQ==".qr_decrypt())]
            return
        }

        do {
            let data = try Data(contentsOf: url)
            let container = try JSONDecoder().decode(Container.self, from: data)
            languages = container.voiceLanguages
        } catch {
            assertionFailure("Failed to decode voice_language_bank.json: \(error)")
            languages = [VoiceLanguageEntry(id: BoardManager.defaultVoiceLanguageId, title: /* 普通话 */ "1N8cg9zhTx0s6di18l82gQ==".qr_decrypt())]
        }

        if !languages.contains(where: { $0.id == defaultLanguageId }) {
            defaultLanguageId = BoardManager.defaultVoiceLanguageId
            BoardManager.shared.setVoiceDefaultLanguageId(defaultLanguageId)
        }
    }

    private struct Container: Codable {
        let voiceLanguages: [VoiceLanguageEntry]
    }

}
