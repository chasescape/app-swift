//
//  BuryUploadUtil.swift
//  VeryFriendBoard
//
//  Created by xmiles on 29/7/2026.
//

import Foundation
import VeryFriendlyBoardBaseSDK

final class BuryUploadUtil {
    private static let appActivityEventName = "app_activity"
    private static let onboardingActivityName = "引导流程"
    private static let subscriptionActivityName = "订阅页"
    private static let retentionActivityName = "订阅页挽留"
    private static let keyboardPermissionGuideActivityName = "开启键盘权限引导"
    private static let payPageActivityName = "付费页"
    private static let skinTabActivityName = "皮肤tab"
    private static let aiReplyTabActivityName = "AI回复tab"
    private static let personaManagementActivityName = "人设管理"
    private static let personaGuideActivityName = "添加人设引导"
    private static let keyboardTabActivityName = "键盘tab"
    private static let mineTabActivityName = "我的tab"
    private static let readingTrialActivityName = "点读试玩"
    private static var splashShownTimestamp: Date?

    private static func trackAppActivity(
        activityName: String,
        activityState: String,
        objectString1: String? = nil,
        objectString2: String? = nil,
        openEntrance: String? = nil
    ) {
        var params: [String: Any] = [
            "activity_name": activityName,
            "activity_state": activityState
        ]

        if let objectString1 {
            params["object_string1"] = objectString1
        }

        if let objectString2 {
            params["object_string2"] = objectString2
        }

        if let openEntrance {
            params["open_entrance"] = openEntrance
        }

        AngularveinGenusgalax.representMultiplicationKissoflife.renewOverhangDieselelectriclocomotive(
            appActivityEventName,
            reigniteTouchonCaper: params
        )
    }

    static func splashPageShow() {
        splashShownTimestamp = Date()
        trackAppActivity(activityName: onboardingActivityName, activityState: "启动页展示")
    }

    static func newUserPageShow(_ page: Int) {
        let activityState = "引导页\(page)-展示"

        guard page == 1, let splashShownTimestamp else {
            trackAppActivity(activityName: onboardingActivityName, activityState: activityState)
            return
        }

        let stayDuration = Int(Date().timeIntervalSince(splashShownTimestamp))
        trackAppActivity(
            activityName: onboardingActivityName,
            activityState: activityState,
            objectString1: String(stayDuration)
        )
    }

    static func newUserPageClick(_ page: Int) {
        trackAppActivity(activityName: onboardingActivityName, activityState: "引导页\(page)-点击")
    }

    static func featureCustomizationActivity(activityState: String, preference: FBFeaturePreference? = nil) {
        trackAppActivity(
            activityName: onboardingActivityName,
            activityState: activityState,
            objectString2: preference?.analyticsValue
        )
    }

    static func subscriptionActivity(activityState: String, openEntrance: String) {
        trackAppActivity(
            activityName: subscriptionActivityName,
            activityState: activityState,
            objectString1: FBFeaturePreference.saved?.analyticsValue ?? "",
            openEntrance: openEntrance
        )
    }

    static func retentionActivity(activityState: String, objectString1: String? = nil) {
        trackAppActivity(
            activityName: retentionActivityName,
            activityState: activityState,
            objectString1: objectString1
        )
    }

    static func keyboardPermissionGuideActivity(activityState: String, objectString1: String? = nil) {
        trackAppActivity(
            activityName: keyboardPermissionGuideActivityName,
            activityState: activityState,
            objectString1: objectString1
        )
    }

    static func payPageActivity(activityState: String, openEntrance: String) {
        trackAppActivity(
            activityName: payPageActivityName,
            activityState: activityState,
            objectString1: FBFeaturePreference.saved?.analyticsValue ?? "",
            openEntrance: openEntrance
        )
    }

    static func readingTrialActivity(activityState: String) {
        trackAppActivity(activityName: readingTrialActivityName, activityState: activityState)
    }

    static func skinTabActivity(
        activityState: String,
        objectString1: String? = nil,
        objectString2: String? = nil
    ) {
        trackAppActivity(
            activityName: skinTabActivityName,
            activityState: activityState,
            objectString1: objectString1,
            objectString2: objectString2
        )
    }

    static func aiReplyTabActivity(activityState: String, objectString1: String? = nil) {
        trackAppActivity(
            activityName: aiReplyTabActivityName,
            activityState: activityState,
            objectString1: objectString1
        )
    }

    static func personaManagementActivity(
        activityState: String,
        objectString1: String = "",
        objectString2: String = "",
        objectString3: String = "",
        objectString4: String = "",
        objectString5: String = ""
    ) {
        let params: [String: Any] = [
            "activity_name": personaManagementActivityName,
            "activity_state": activityState,
            "object_string1": objectString1,
            "object_string2": objectString2,
            "object_string3": objectString3,
            "object_string4": objectString4,
            "object_string5": objectString5
        ]
        AngularveinGenusgalax.representMultiplicationKissoflife.renewOverhangDieselelectriclocomotive(
            appActivityEventName,
            reigniteTouchonCaper: params
        )
    }

    static func personaGuideActivity(
        activityState: String,
        objectString1: String = "",
        objectString2: String = "",
        objectString3: String = "",
        objectString4: String = "",
        objectString5: String = ""
    ) {
        let params: [String: Any] = [
            "activity_name": personaGuideActivityName,
            "activity_state": activityState,
            "object_string1": objectString1,
            "object_string2": objectString2,
            "object_string3": objectString3,
            "object_string4": objectString4,
            "object_string5": objectString5
        ]
        AngularveinGenusgalax.representMultiplicationKissoflife.renewOverhangDieselelectriclocomotive(
            appActivityEventName,
            reigniteTouchonCaper: params
        )
    }

    static func keyboardTabActivity(activityState: String, objectString1: String? = nil) {
        trackAppActivity(
            activityName: keyboardTabActivityName,
            activityState: activityState,
            objectString1: objectString1
        )
    }

    static func mineTabActivity(activityState: String) {
        trackAppActivity(
            activityName: mineTabActivityName,
            activityState: activityState
        )
    }
}
