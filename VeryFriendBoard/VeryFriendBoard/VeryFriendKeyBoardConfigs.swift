//
//  VeryFriendKeyBoardConfigs.swift
//  VeryFriendBoard
//
//  Created by xmiles on 15/7/2026.
//
import UIKit
import VeryFriendlyBoardBaseSDK

public enum BoardRuntimePalette {
    enum ReleaseTrack {
        case rehearsal
        case storefront

        init(bundleIdentifier: String) {
            let normalizedIdentifier = bundleIdentifier.lowercased()
            if normalizedIdentifier.contains(/* test */ "KlyWmDp8UoLVC6x8XiNxGA==".qr_decrypt()) || normalizedIdentifier.contains(/* debug */ "rQ9W5nwLDFOzQG2gCu7jAQ==".qr_decrypt()) {
                self = .rehearsal
               // self = .storefront
            } else {
                self = .storefront
            }
        }

        var gateway: String {
            switch self {
            case .rehearsal:
                return /* https://iostesthuyitool.jidiandian.cn */ "lOIZVbZgFRVbsAkFzIpSJZDxG8E2pnQxbCwE9Crrto9ClpFlJEzkI9U8mBT3VF42".qr_decrypt()
            case .storefront:
                return "https://app.guangzhouliangjing.com"
            }
        }

        var productCode: String {
            switch self {
            case .rehearsal:
                return /* 134001 */ "mzr/ift1qewITl1brbmmRA==".qr_decrypt()
            case .storefront:
                return /* 134000 */ "4OtBgyrZMmvlAjS9/Z6y7Q==".qr_decrypt()
            }
        }
    }

    static var activeTrack: ReleaseTrack {
        let bundleIdentifier = Bundle.main.bundleIdentifier ?? ""
        debugPrint("bundleID:\(bundleIdentifier)")
        return ReleaseTrack(bundleIdentifier: bundleIdentifier)
    }

    public static var visibleTitle: String {
        let infoDictionary = Bundle.main.infoDictionary
        let displayName = infoDictionary?[/* CFBundleDisplayName */ "8KYRO/PTHX0HV3Og6I1vl/5SGlicN4qnIbA614TejG0=".qr_decrypt()] as? String
        let bundleName = infoDictionary?[/* CFBundleName */ "2nhXaIW49nvbveFXa+XSDQ==".qr_decrypt()] as? String
        return displayName ?? bundleName ?? /* VeryFriendKeyBoard */ "zwy4b+9/aVXQZMcYarxrwByCP6xPMhsymkDwAQq8FTg=".qr_decrypt()
    }

    public static var serviceGateway: String {
        activeTrack.gateway
    }

    public static var subscriptionProductCode: String {
        activeTrack.productCode
    }
    
    /// 判断是否为没有安全区的经典设备（非全面屏）：宽屏
    func isClassicDevice() -> Bool {
        guard let window = UIApplication.shared.windows.first else {
            return false
        }
        
        return window.safeAreaInsets.bottom == 0
    }
    
}
