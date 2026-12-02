//
//  skinModel.swift
//  Demo
//
//  Created by xmiles on 13/7/2026.
//

import Foundation
import CoreGraphics
import VeryFriendlyBoardBaseSDK

struct SkinItem {
    let id: Int
    let title: String
    let previewImageName: String
}

enum SkinMockData {
    static let items: [SkinItem] = [
        SkinItem(id: 0, title: /* 青溪泛舟 */ "dxiRzUsZ8cp4d851W/WAbA==".qr_decrypt(), previewImageName: /* skin_eg1 */ "BViz0zq7pEBt3fZ90Qrpng==".qr_decrypt()),
        SkinItem(id: 1, title: /* 锦岁红檐 */ "V9LHTpZl2eoTQyxHjAfdZQ==".qr_decrypt(), previewImageName: /* skin_eg2 */ "5vDr9/s5eVFKqzieUQOXcA==".qr_decrypt()),
        SkinItem(id: 2, title: /* 荷风浅夏 */ "HYRlvlcTKGe6qSbamcjplA==".qr_decrypt(), previewImageName: /* skin_eg3 */ "o5oDiYjuk+nKwarX6ptLWQ==".qr_decrypt()),
        SkinItem(id: 3, title: /* 远山墨渡 */ "suimNdDuP38Ul4JDju5KiQ==".qr_decrypt(), previewImageName: /* skin_eg4 */ "nl7SY8nE0RvnhXZx/c8/qA==".qr_decrypt()),
        SkinItem(id: 4, title: /* 素白清笺 */ "MYhR8ciS7836dsmNNdI4kw==".qr_decrypt(), previewImageName: /* skin_eg5 */ "i5e5HUYmiXRCvgftkG6TYg==".qr_decrypt()),
        SkinItem(id: 5, title: /* 杏月柔光 */ "ueqEy1R60vs+HDzOhu/Zrw==".qr_decrypt(), previewImageName: /* skin_eg6 */ "UUp4bDyCQ8Rb8UShgDkKeA==".qr_decrypt()),
        SkinItem(id: 6, title: /* 幽兰寻蝶 */ "Tox1zBr1e0o61V1Snvf/tw==".qr_decrypt(), previewImageName: /* skin_eg7 */ "9B6jYlZ7kVwjbhMAumunHQ==".qr_decrypt()),
        SkinItem(id: 7, title: /* 静夜深灰 */ "JZ545MpFw4EhrJVTuHt4hg==".qr_decrypt(), previewImageName: /* skin_eg8 */ "FA1455H+yEUX0T2HgPh/8A==".qr_decrypt())
    ]
}

struct WordSizeSetting {
    let previewTitle: String
    let previewText: String
    let settingTitle: String
    let helperText: String
    let minTitle: String
    let maxTitle: String
    let buttonTitle: String
    let selectedIndex: Int
}

enum WordSizeMockData {
    static let setting = WordSizeSetting(
        previewTitle: /* 候选字预览 */ "5K+9lXIMFcKVmWJQL8HJ+g==".qr_decrypt(),
        previewText: /* 你好 */ "gq9xqXMHd9yG3eX9mDlpyw==".qr_decrypt(),
        settingTitle: /* 设置大小 */ "lbvWUikzNn9FaBa0Ef9q/Q==".qr_decrypt(),
        helperText: /* 左右滑动调整大小 */ "JPTodW2M6Y8ysrh8GuIkkIpQlKj4OTe9RtuX/5WOK0I=".qr_decrypt(),
        minTitle: /* 小号 */ "epxIvsFpSrwTsUjSlFO8tg==".qr_decrypt(),
        maxTitle: /* 超大号 */ "1FQsMmnTPjNvCPJa36CCMg==".qr_decrypt(),
        buttonTitle: /* 启用 */ "cE7i5RoMfOE8S1vP1NLR1g==".qr_decrypt(),
        selectedIndex: 1
    )

    static let sizeTitles = [/* 小号 */ "epxIvsFpSrwTsUjSlFO8tg==".qr_decrypt(), /* 较小 */ "7zCdodF8rUZIkXFl2T+WCQ==".qr_decrypt(), /* 标准 */ "9CryFLHcmPVQugjX9aImXg==".qr_decrypt(), /* 较大 */ "mk+SgouSlHpjgFEsygvZIQ==".qr_decrypt(), /* 大号 */ "v+epZJh6rtqwBpX6rMM/gA==".qr_decrypt(), /* 特大号 */ "fX+cGBKFzQeCXMRytGKmOw==".qr_decrypt(), /* 超大号 */ "1FQsMmnTPjNvCPJa36CCMg==".qr_decrypt()]
    static let candidateFontSizes: [CGFloat] = [18, 20, 22, 24, 26, 28, 30]

    static func title(for size: CGFloat) -> String {
        guard let nearest = candidateFontSizes.enumerated().min(by: {
            abs($0.element - size) < abs($1.element - size)
        }) else {
            return sizeTitles[setting.selectedIndex]
        }

        return sizeTitles[nearest.offset]
    }
}

struct WordSizeAlertConfiguration {
    let title: String
    let message: String
    let cancelTitle: String
    let confirmTitle: String

    static func `default`(sizeTitle: String) -> WordSizeAlertConfiguration {
        WordSizeAlertConfiguration(
            title: /* 提示 */ "wptUcyWjNxQ/pl39A2cLZw==".qr_decrypt(),
            message: "确认将候选字大小调整为“\(sizeTitle)”？",
            cancelTitle: /* 取消 */ "V8xfZAT3NPJ3kFLYbUQtTQ==".qr_decrypt(),
            confirmTitle: /* 确定 */ "3ILbEd4apRV9CVjt7zIDtw==".qr_decrypt()
        )
    }
}
