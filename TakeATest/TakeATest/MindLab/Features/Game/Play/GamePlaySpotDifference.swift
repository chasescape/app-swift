import UIKit
import SnapKit

private enum BundledSpotDifferenceDesign {
    static func content(for level: Int) -> (images: [String], hotspotsByImage: [[NormalizedPoint]]) {
        let safeLevel = min(max(level, 1), 10)
        // 设计稿中的第 3、4 组素材顺序与资源编号相反。
        // 图片和热区都使用同一个素材关卡编号，避免交换图片后点击位置错位。
        let assetLevel: Int
        switch safeLevel {
        case 3: assetLevel = 4
        case 4: assetLevel = 3
        case 6: assetLevel = 8
        case 7: assetLevel = 6
        case 8: assetLevel = 7
        default: assetLevel = safeLevel
        }
        let images = assetLevel == 1
            ? ["SpotDifferenceOriginal", "SpotDifferenceChanged"]
            : [
                "SpotDifference\(String(format: "%02d", assetLevel))Original",
                "SpotDifference\(String(format: "%02d", assetLevel))Changed"
            ]
        let originalHotspots = hotspots(for: assetLevel)
        let changedHotspots: [NormalizedPoint]
        switch assetLevel {
        case 2:
            // In the Figma artwork the hat and moon move between the two images.
            changedHotspots = [point(99, 47, 40), point(216, 139, 40), point(251, 39, 40)]
        default:
            changedHotspots = originalHotspots
        }
        return (images, [originalHotspots, changedHotspots])
    }

    private static func hotspots(for level: Int) -> [NormalizedPoint] {
        switch level {
        case 1: return [point(263, 246, 63, sourceWidth: 512, sourceHeight: 288)]
        case 2: return [point(99, 29, 40), point(216, 139, 40), point(253, 35, 40)]
        case 3: return [
            point(47, 141, 40), point(25, 20, 40), point(254, 68, 40), point(100, 155, 40),
            point(120, 115, 30), point(169, 130, 30), point(197, 119, 30), point(277, 110, 30),
            point(299, 68, 30), point(157, 78, 30), point(106, 60, 30)
        ]
        case 4: return [
            point(65, 12, 40), point(56, 77, 40), point(114, 85, 40),
            point(40, 165, 40), point(306, 57, 40), point(171, 42, 40)
        ]
        case 5: return [
            point(203, 48, 30), point(263, 26, 30), point(308, 120, 30), point(235, 150, 30),
            point(166, 130, 30), point(123, 124, 30), point(74, 101, 20), point(51, 99, 20),
            point(12, 128, 20), point(54, 148, 20), point(151, 69, 40)
        ]
        case 6: return [
            point(19, 93, 20), point(77, 98, 20), point(118, 132, 20), point(57, 55, 20),
            point(135, 12, 20), point(138, 60, 30), point(154, 92, 30), point(140, 159, 30),
            point(187, 173, 30), point(276, 17, 30), point(253, 73, 30), point(217, 101, 30),
            point(239, 151, 30), point(307, 113, 30), point(287, 84, 30), point(186, 52, 40)
        ]
        case 7: return [
            point(41, 97, 20), point(53, 158, 20), point(119, 165, 20), point(77, 152, 20),
            point(84, 94, 30), point(260, 163, 30), point(262, 87, 30), point(196, 107, 30),
            point(199, 43, 30), point(20, 32, 40), point(309, 74, 40), point(309, 145, 40)
        ]
        case 8: return [
            point(31, 53, 20), point(217, 51, 20), point(228, 81, 20), point(71, 171, 30),
            point(132, 12, 20), point(71, 107, 30), point(119, 38, 40), point(150, 89, 40),
            point(139, 140, 40), point(233, 25, 40), point(209, 120, 30), point(281, 101, 30),
            point(308, 148, 30), point(194, 23, 30)
        ]
        case 9: return [point(291, 60, 40)]
        default: return [
            point(224, 171, 40), point(278, 12, 40), point(184, 17, 40), point(111, 172, 40),
            point(238, 50, 40), point(186, 58, 40), point(31, 61, 30), point(42, 131, 30),
            point(121, 15, 30), point(103, 46, 30), point(109, 78, 30), point(121, 110, 30),
            point(270, 167, 30), point(273, 70, 30), point(174, 149, 30), point(81, 7, 30),
            point(163, 93, 20), point(190, 95, 20), point(279, 134, 20), point(81, 103, 20)
        ]
        }
    }

    private static func point(
        _ x: CGFloat,
        _ y: CGFloat,
        _ diameter: CGFloat,
        sourceWidth: CGFloat = 319,
        sourceHeight: CGFloat = 182
    ) -> NormalizedPoint {
        NormalizedPoint(
            id: "\(Int(x))-\(Int(y))",
            x: x / sourceWidth,
            y: y / sourceHeight,
            radius: diameter / 2 / min(sourceWidth, sourceHeight)
        )
    }
}

extension GamePlayViewController {
    func showDifferenceBoard(_ config: SpotDifferenceConfig) {
        let usesBundledDesign = config.leftImageURL == nil && config.rightImageURL == nil
        let bundledDesign = BundledSpotDifferenceDesign.content(for: level.level)
        let hotspotsByImage = usesBundledDesign
            ? bundledDesign.hotspotsByImage
            : [config.differences, config.differences]
        spotDifferenceTargetCount = hotspotsByImage.first?.count ?? 0
        bottomButton.setTitle("找完啦", for: .normal)
        bottomButton.configuration?.baseBackgroundColor = .black
        bottomButton.isEnabled = true
        bottomButton.isHidden = false
        let card = WhiteCardView()
        card.snp.makeConstraints { $0.height.equalTo(424) }
        let imageNames = bundledDesign.images
        let imageURLs = [config.leftImageURL, config.rightImageURL]
        var differenceViews: [DifferenceMazeView] = []
        for (index, pair) in zip(imageNames, imageURLs).enumerated() {
            let (imageName, imageURL) = pair
            let maze = DifferenceMazeView(imageName: imageName, imageURL: imageURL)
            differenceViews.append(maze)
            card.addSubview(maze)
            maze.snp.makeConstraints { make in
                make.top.equalToSuperview().offset(index == 0 ? 24 : 218)
                make.left.right.equalToSuperview().inset(12)
                make.height.equalTo(182)
            }
        }
        let firstDifferenceView = differenceViews.first
        let secondDifferenceView = differenceViews.last
        differenceViews.enumerated().forEach { imageIndex, maze in
            maze.onTap = { [weak self, weak maze, weak firstDifferenceView, weak secondDifferenceView] point in
                guard let maze else { return }
                guard let self else { return }
                guard hotspotsByImage.indices.contains(imageIndex) else { return }
                for (index, difference) in hotspotsByImage[imageIndex].enumerated()
                where !self.foundDifferences.contains(index) {
                    if maze.contains(point, hotspot: difference) {
                        self.foundDifferences.insert(index)
                        if let originalHotspots = hotspotsByImage.first,
                           originalHotspots.indices.contains(index) {
                            firstDifferenceView?.mark(hotspot: originalHotspots[index])
                        }
                        if secondDifferenceView !== firstDifferenceView,
                           hotspotsByImage.count > 1,
                           hotspotsByImage[1].indices.contains(index) {
                            secondDifferenceView?.mark(hotspot: hotspotsByImage[1][index])
                        }
                        break
                    }
                }
            }
        }
        contentStack.addArrangedSubview(card)
    }

}
