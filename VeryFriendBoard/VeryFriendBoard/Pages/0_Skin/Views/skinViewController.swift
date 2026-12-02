//
//  skinViewController.swift
//  Demo
//
//  Created by xmiles on 13/7/2026.
//

import UIKit
import SnapKit
import BoardCoreKit

final class SkinViewController: UIViewController {
    private var items: [SkinItem] = SkinMockData.items
    private var selectedBackgroundType = BoardManager.shared.getBackType()
    private var hasTemporaryPremiumAccess = AccessPassportDepot.hub.hasLoungePass
    private let defaultBackgroundType = 1

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = adaptView(adapt: 20)

        let view = UICollectionView(frame: .zero, collectionViewLayout: layout)
        view.backgroundColor = .clear
        view.showsVerticalScrollIndicator = false
        view.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: adaptView(adapt: 110), right: 0)
        view.dataSource = self
        view.delegate = self
        view.register(SkinViewCell.self, forCellWithReuseIdentifier: SkinViewCell.reuseIdentifier)
        return view
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        setupViews()
        syncSelectedSkinFromBoardManager(reload: false)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        syncSelectedSkinFromBoardManager(reload: true)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        BuryUploadUtil.skinTabActivity(
            activityState: "皮肤-展示",
            objectString1: currentSkinTitle(),
            objectString2: currentWordSizeTitle()
        )
    }

    private func setupViews() {
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func syncSelectedSkinFromBoardManager(reload: Bool) {
        hasTemporaryPremiumAccess = AccessPassportDepot.hub.hasLoungePass
        let currentBackgroundType = BoardManager.shared.getBackType()
        let resolvedBackgroundType: Int

        if hasTemporaryPremiumAccess {
            resolvedBackgroundType = (1...items.count).contains(currentBackgroundType) ? currentBackgroundType : defaultBackgroundType
        } else {
            resolvedBackgroundType = defaultBackgroundType
        }

        if currentBackgroundType != resolvedBackgroundType {
            BoardManager.shared.setBackType(type: resolvedBackgroundType)
        }

        selectedBackgroundType = resolvedBackgroundType
        if reload {
            collectionView.reloadData()
        }
    }

    private func activateSkin(at index: Int) {
        hasTemporaryPremiumAccess = AccessPassportDepot.hub.hasLoungePass
        let backgroundType = index + 1
        guard (1...items.count).contains(backgroundType) else { return }

        let item = items[index]
        BuryUploadUtil.skinTabActivity(
            activityState: "启动皮肤点击",
            objectString1: item.title,
            objectString2: currentWordSizeTitle()
        )

        guard hasTemporaryPremiumAccess || backgroundType == defaultBackgroundType else {
            presentPayViewController()
            return
        }

        guard selectedBackgroundType != backgroundType else { return }

        BoardManager.shared.setBackType(type: backgroundType)
        selectedBackgroundType = backgroundType
        collectionView.reloadData()
    }

    private func isUsingSkin(at index: Int) -> Bool {
        selectedBackgroundType == index + 1
    }

    private func presentPayViewController() {
        let payViewController = FBPayViewController(openEntrance: "切换键盘皮肤")
        payViewController.modalPresentationStyle = .fullScreen
        present(payViewController, animated: false)
    }

    private func currentSkinTitle() -> String? {
        let currentIndex = selectedBackgroundType - 1
        guard items.indices.contains(currentIndex) else { return nil }
        return items[currentIndex].title
    }

    private func currentWordSizeTitle() -> String {
        let currentSize = BoardManager.shared.getCandidateFontSize()
        return WordSizeMockData.title(for: currentSize)
    }
}

extension SkinViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        items.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: SkinViewCell.reuseIdentifier,
            for: indexPath
        ) as! SkinViewCell
        let item = items[indexPath.item]
        cell.configure(with: item, isUsing: isUsingSkin(at: indexPath.item)) { [weak self] in
            self?.activateSkin(at: indexPath.item)
        }
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        CGSize(width: collectionView.bounds.width, height: adaptView(adapt: 305))
    }
}
