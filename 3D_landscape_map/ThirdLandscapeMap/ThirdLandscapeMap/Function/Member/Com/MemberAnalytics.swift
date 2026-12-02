//
//  MemberAnalytics.swift
//  ThirdLandscapeMap
//
//  v106 新增页面/卡片埋点（app_activity）
//

import Foundation

enum MemberAnalytics {

    // MARK: - 订阅页挽留

    static func trackSubscriptionStayShow() {
        track(
            activityName: /*订阅页挽留*/"Cc6XV5aN6XAEs8ckBDBsHw==".dm_decrypt(),
            activityStatus: /*展示*/"e3N/0aKNsGNMGDeq1DrlXQ==".dm_decrypt()
        )
    }

    static func trackSubscriptionStayClose() {
        track(
            activityName: /*订阅页挽留*/"Cc6XV5aN6XAEs8ckBDBsHw==".dm_decrypt(),
            activityStatus: /*点击关闭*/"yPuXiRfiJak2DYN7Kj/fng==".dm_decrypt()
        )
    }

    static func trackSubscriptionStayClaim() {
        track(
            activityName: /*订阅页挽留*/"Cc6XV5aN6XAEs8ckBDBsHw==".dm_decrypt(),
            activityStatus: /*点击开通*/"MLnwsiIC/Y7xmQs1NdrgXg==".dm_decrypt()
        )
    }

    static func trackSubscriptionStayPaySuccess() {
        track(
            activityName: /*订阅页挽留*/"Cc6XV5aN6XAEs8ckBDBsHw==".dm_decrypt(),
            activityStatus: /*付费成功*/"1j8/Kt4HH1IbruQWl53K6Q==".dm_decrypt()
        )
    }

    // MARK: - 首页 banner

    static func trackHomeBannerShow() {
        track(
            activityName: /*首页banner*/"kyh73RUbZnORNcl9cS/Qfw==".dm_decrypt(),
            activityStatus: /*展示*/"e3N/0aKNsGNMGDeq1DrlXQ==".dm_decrypt()
        )
    }

    static func trackHomeBannerClose() {
        track(
            activityName: /*首页banner*/"kyh73RUbZnORNcl9cS/Qfw==".dm_decrypt(),
            activityStatus: /*点击关闭*/"yPuXiRfiJak2DYN7Kj/fng==".dm_decrypt()
        )
    }

    static func trackHomeBannerClaim() {
        track(
            activityName: /*首页banner*/"kyh73RUbZnORNcl9cS/Qfw==".dm_decrypt(),
            activityStatus: /*点击开通*/"MLnwsiIC/Y7xmQs1NdrgXg==".dm_decrypt()
        )
    }

    static func trackHomeBannerPaySuccess() {
        track(
            activityName: /*首页banner*/"kyh73RUbZnORNcl9cS/Qfw==".dm_decrypt(),
            activityStatus: /*付费成功*/"1j8/Kt4HH1IbruQWl53K6Q==".dm_decrypt()
        )
    }

    // MARK: - 付费页前-折扣弹窗

    static func trackPrepayDiscountShow() {
        track(
            activityName: /*付费页前-折扣弹窗*/"+FH4RVajK91q6diFCMjYH6UuldTE+a2jU2tPW331VuU=".dm_decrypt(),
            activityStatus: /*展示*/"e3N/0aKNsGNMGDeq1DrlXQ==".dm_decrypt()
        )
    }

    static func trackPrepayDiscountClose() {
        track(
            activityName: /*付费页前-折扣弹窗*/"+FH4RVajK91q6diFCMjYH6UuldTE+a2jU2tPW331VuU=".dm_decrypt(),
            activityStatus: /*点击关闭*/"yPuXiRfiJak2DYN7Kj/fng==".dm_decrypt()
        )
    }

    static func trackPrepayDiscountClaim() {
        track(
            activityName: /*付费页前-折扣弹窗*/"+FH4RVajK91q6diFCMjYH6UuldTE+a2jU2tPW331VuU=".dm_decrypt(),
            activityStatus: /*点击开通*/"MLnwsiIC/Y7xmQs1NdrgXg==".dm_decrypt()
        )
    }

    static func trackPrepayDiscountPaySuccess(entryPoint: String) {
        track(
            activityName: /*付费页前-折扣弹窗*/"+FH4RVajK91q6diFCMjYH6UuldTE+a2jU2tPW331VuU=".dm_decrypt(),
            activityStatus: /*付费成功*/"1j8/Kt4HH1IbruQWl53K6Q==".dm_decrypt(),
            entryPoint: entryPoint
        )
    }

    // MARK: - 付费页后-折扣弹窗

    static func trackPostpayDiscountShow(entryPoint: String) {
        track(
            activityName: /*付费页后-折扣弹窗*/"S6pwj9oCVPeCTbTVv1pTuIsED73JhM8qUNJsJ6O1c30=".dm_decrypt(),
            activityStatus: /*展示*/"e3N/0aKNsGNMGDeq1DrlXQ==".dm_decrypt(),
            entryPoint: entryPoint
        )
    }

    static func trackPostpayDiscountClose(entryPoint: String) {
        track(
            activityName: /*付费页后-折扣弹窗*/"S6pwj9oCVPeCTbTVv1pTuIsED73JhM8qUNJsJ6O1c30=".dm_decrypt(),
            activityStatus: /*点击关闭*/"yPuXiRfiJak2DYN7Kj/fng==".dm_decrypt(),
            entryPoint: entryPoint
        )
    }

    static func trackPostpayDiscountClaim(entryPoint: String, price: String = "") {
        track(
            activityName: /*付费页后-折扣弹窗*/"S6pwj9oCVPeCTbTVv1pTuIsED73JhM8qUNJsJ6O1c30=".dm_decrypt(),
            activityStatus: /*点击开通*/"MLnwsiIC/Y7xmQs1NdrgXg==".dm_decrypt(),
            entryPoint: entryPoint,
            price: price
        )
    }

    static func trackPostpayDiscountPaySuccess(entryPoint: String, price: String = "") {
        track(
            activityName: /*付费页后-折扣弹窗*/"S6pwj9oCVPeCTbTVv1pTuIsED73JhM8qUNJsJ6O1c30=".dm_decrypt(),
            activityStatus: /*付费成功*/"1j8/Kt4HH1IbruQWl53K6Q==".dm_decrypt(),
            entryPoint: entryPoint,
            price: price
        )
    }

    // MARK: - Private

    private static func track(
        activityName: String,
        activityStatus: String,
        entryPoint: String? = nil,
        price: String = ""
    ) {
        AnalyticsManager.track { builder in
            builder.withActivityTitle(activityName)
            builder.withActivityStatus(activityStatus)
            if let entryPoint, !entryPoint.isEmpty {
                builder.withEntryPoint(entryPoint)
            }
            if !price.isEmpty {
                builder.withActivityPrice(price)
            }
        }
    }
}
