//
//  DemoContent.swift
//  MindLab
//
//  Local demo data so Home / List can render before API is ready.
//

import Foundation
import UIKit

enum DemoContent {
    static let psychCategories: [(id: String, name: String, emoji: String, color: UIColor)] = [
        ("all", "自我探索", "✨", UIColor(hex: 0xBEEAF3)),
        ("eq", "情感", "💗", UIColor(hex: 0xFFE7A7)),
        ("relation", "人际", "💞", UIColor(hex: 0xFFB8C9)),
        ("career", "职业", "💼", UIColor(hex: 0xBDEBFF)),
        ("personality", "其他", "🪞", UIColor(hex: 0xFFBFA3))
    ]

    static let gameCategories: [(id: String, name: String, emoji: String, color: UIColor)] = [
        ("all", "全部", "🎯", AppTheme.Color.softCoral),
        ("memory", "记忆", "🧩", AppTheme.Color.softBlue),
        ("speed", "反应", "⚡", AppTheme.Color.softYellow),
        ("logic", "逻辑", "🧮", AppTheme.Color.softGreen),
        ("focus", "专注", "🎯", AppTheme.Color.moodBlue.withAlphaComponent(0.35))
    ]

    static let banners: [BannerItem] = [
        BannerItem(id: "b1", imageURL: nil, title: "本周热门：MBTI 快速版", destination: .testDetail(id: "t1")),
        BannerItem(id: "b2", imageURL: nil, title: "挑战反应力极限", destination: .gameDetail(id: "g1")),
        BannerItem(id: "b3", imageURL: nil, title: "情绪自测精选", destination: .testDetail(id: "t2"))
    ]

    static let tests: [TestItem] = [
        TestItem(
            id: "t1", title: "MBTI 十六型人格", subtitle: "了解你的能量来源",
            coverURL: nil, categoryIds: ["personality"], estimatedMinutes: 8,
            descriptionText: "通过一系列情境选择题，快速了解你的性格倾向。",
            difficulty: "简单", itemCount: 20, questionCount: 20
        ),
        TestItem(
            id: "t2", title: "情绪稳定指数", subtitle: "看看你的情绪波动",
            coverURL: nil, categoryIds: ["eq"], estimatedMinutes: 5,
            descriptionText: "评估近期情绪稳定程度，并给出改善建议。",
            difficulty: "简单", itemCount: 12, questionCount: 12
        ),
        TestItem(
            id: "t3", title: "职业优势地图", subtitle: "找到适合你的方向",
            coverURL: nil, categoryIds: ["career"], estimatedMinutes: 10,
            descriptionText: "结合兴趣与能力，描绘你的职业优势。",
            difficulty: "中等", itemCount: 24, questionCount: 24
        ),
        TestItem(
            id: "t4", title: "亲密关系依恋", subtitle: "读懂你的爱的方式",
            coverURL: nil, categoryIds: ["relation"], estimatedMinutes: 7,
            descriptionText: "识别依恋类型，改善亲密关系沟通。",
            difficulty: "简单", itemCount: 16, questionCount: 16
        )
    ]

    static let games: [GameItem] = [
        GameItem(
            id: "g1", title: "动态追踪", subtitle: "锁定目标球",
            coverURL: nil, categoryIds: ["speed"], estimatedMinutes: 1,
            descriptionText: "观察小球运动轨迹，在结束后选出指定编号，训练注意分配与动态视觉追踪。",
            difficulty: "中等", itemCount: 1, rules: "游戏开始后请盯住目标小球。动画结束后，根据记忆选择目标小球的编号。越快越准，得分越高。"
        ),
        GameItem(
            id: "g2", title: "短时记忆", subtitle: "记住紫色方块",
            coverURL: nil, categoryIds: ["memory"], estimatedMinutes: 2,
            descriptionText: "短暂观察高亮方块的位置，随后在空白网格中复原它们，训练视觉工作记忆。",
            difficulty: "简单", itemCount: 10, rules: "请记住紫色方块出现的位置。倒计时结束后，点击对应方格并确认答案。"
        ),
        GameItem(
            id: "g3", title: "舒尔特方格", subtitle: "依次找到数字",
            coverURL: nil, categoryIds: ["focus"], estimatedMinutes: 2,
            descriptionText: "按顺序找出方格中的数字，训练注意力与视觉搜索。",
            difficulty: "中等", itemCount: 10, rules: "请按从1到最大的顺序，依次点击方格中的数字。尽量保持专注，越快完成越好。"
        ),
        GameItem(
            id: "g4", title: "颜色干扰", subtitle: "说出字的颜色",
            coverURL: nil, categoryIds: ["focus"], estimatedMinutes: 2,
            descriptionText: "忽略文字内容，快速辨认文字颜色。",
            difficulty: "中等", itemCount: 10, rules: "屏幕显示文字时，请选择文字的颜色，而不是文字的意思。答得越快越准确，得分越高。"
        ),
        GameItem(
            id: "g5", title: "找不同", subtitle: "找出两张图的差异",
            coverURL: nil, categoryIds: ["focus"], estimatedMinutes: 2,
            descriptionText: "观察上下两张图片，找出不同的位置。",
            difficulty: "简单", itemCount: 10, rules: "对比两张图片，点击不同的位置。找到全部差异后即可通关。"
        ),
        GameItem(
            id: "g6", title: "轨迹记忆", subtitle: "记住刚才的内容",
            coverURL: nil, categoryIds: ["memory"], estimatedMinutes: 2,
            descriptionText: "短暂观察图像或数字，随后回答记忆问题。",
            difficulty: "中等", itemCount: 10, rules: "先记住屏幕上的内容，内容消失后选出或输入刚才看到的答案。"
        )
    ]

    static let gameFeatureCards: [(title: String, subtitle: String, emoji: String, color: UIColor)] = [
        ("每日挑战", "刷新反应纪录", "⚡", AppTheme.Color.softYellow),
        ("脑力工具箱", "记忆·逻辑·专注", "🧰", AppTheme.Color.softBlue)
    ]

    static let demoReports: [HistoryRecord] = {
        let date = Calendar(identifier: .gregorian).date(from: DateComponents(timeZone: TimeZone(identifier: "Asia/Shanghai"), year: 2026, month: 9, day: 18)) ?? Date()
        return (0..<5).map { index in
            HistoryRecord(
                id: "demo-report-\(index)",
                kind: .test,
                contentId: tests[index % tests.count].id,
                title: "现在的ta真的适合你吗?",
                resultSummary: "已完成",
                score: 80,
                finishedAt: date,
                payload: nil
            )
        }
    }()
}
