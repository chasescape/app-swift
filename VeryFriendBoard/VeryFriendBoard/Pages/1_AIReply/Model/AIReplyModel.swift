//
//  AIReplyModel.swift
//  Demo
//
//  Created by xmiles on 13/7/2026.
//

import Foundation
import VeryFriendlyBoardBaseSDK

enum AIReplyTab {
    case reply
    case express

    var title: String {
        switch self {
        case .reply:
            return /* 高情商回复 */ "B63h+YZi2wOIMSfoKO1Q0w==".qr_decrypt()
        case .express:
            return /* 高情商表达 */ "49S9ZmyprZ8oNJHuGcPQpw==".qr_decrypt()
        }
    }
}

struct AIReplyPageModel {
    let replyPlaceholder: String
    let expressPlaceholder: String

    func placeholder(for tab: AIReplyTab) -> String {
        switch tab {
        case .reply:
            return replyPlaceholder
        case .express:
            return expressPlaceholder
        }
    }
}

struct AIReplyChatBubbleModel {
    let text: String
    let isIncoming: Bool
    let avatarName: String
}

struct AIReplyReplyModel {
    let messages: [AIReplyChatBubbleModel]
}

struct AIReplyExpressOptionModel {
    let text: String
}

struct AIReplyExpressModel {
    let title: String
    let leadingMessage: AIReplyChatBubbleModel
    let options: [AIReplyExpressOptionModel]
}

struct AIReplySearchResultModel {
    let navigationTitle: String
    let query: String
    let highlightedReply: String
    let title: String
    let options: [AIReplyExpressOptionModel]

    static func loading(query: String) -> AIReplySearchResultModel {
        AIReplySearchResultModel(
            navigationTitle: /* 高情商回复 */ "B63h+YZi2wOIMSfoKO1Q0w==".qr_decrypt(),
            query: query,
            highlightedReply: query,
            title: /* 正在生成回复 */ "u2NjB++Ns7frAC8Hp+dBg2T1e1oo9MLNrgq0taWXr6M=".qr_decrypt(),
            options: []
        )
    }
}

struct AIExpressSearchResultModel {
    let navigationTitle: String
    let query: String
    let highlightedReply: String
    let title: String
    let options: [AIReplyExpressOptionModel]

    static func loading(query: String) -> AIExpressSearchResultModel {
        AIExpressSearchResultModel(
            navigationTitle: /* 高情商表达 */ "49S9ZmyprZ8oNJHuGcPQpw==".qr_decrypt(),
            query: query,
            highlightedReply: query,
            title: /* 正在生成表达 */ "agox0BzdVWTlRVeKvGDpmowrT87zo5IfdkcD2Ku9eRQ=".qr_decrypt(),
            options: []
        )
    }
}


struct SaiboAiChatDataResponse {
    let created: Int64
    let id: String
    let message: SaiboAiChatMessage

    init?(dictionary: [String: Any]) {
        guard let messageDictionary = dictionary[/* message */ "Q6hwwwHj4mdiJu0uFpeWpQ==".qr_decrypt()] as? [String: Any],
              let message = SaiboAiChatMessage(dictionary: messageDictionary) else {
            return nil
        }

        self.created = dictionary[/* created */ "GBTaUVRUrt7aVVe3L+2kVw==".qr_decrypt()] as? Int64
            ?? Int64(dictionary[/* created */ "GBTaUVRUrt7aVVe3L+2kVw==".qr_decrypt()] as? Int ?? 0)
        self.id = dictionary[/* id */ "bqhgockb2Ewv2je8ubWsMQ==".qr_decrypt()] as? String ?? ""
        self.message = message
    }
}

struct SaiboAiChatMessage {
    let content: String

    init?(dictionary: [String: Any]) {
        guard let content = dictionary[/* content */ "wgSJXNeq4dVFUQeKTlNBiw==".qr_decrypt()] as? String else {
            return nil
        }
        self.content = content
    }
}

enum AIReplyMockData {
    static let page = AIReplyPageModel(
        replyPlaceholder: /* 输入对方说的话，生成智能回复 */ "ydBq7UzFAC379VGSlHdJLYkdQjdYalnYis9evJHX9cCKqWCbSXHlNcFlR24KCkxF".qr_decrypt(),
        expressPlaceholder: /* 输入你想说的话，生成高情商表达 */ "6eNR2ceP1sPHjhIjN6gmIXBKSUkVhaX4s6xIDHpn5xVQ54O8FKNxPqK8WwBxLvc4".qr_decrypt()
    )

    static let reply = AIReplyReplyModel(
        messages: [
            AIReplyChatBubbleModel(text: /* 在干嘛呢 */ "uJ9XvHCpcDWQjBtdBfse+Q==".qr_decrypt(), isIncoming: true, avatarName: /* 她 */ "ETMWtuJLCpZ0auvxN6FfHA==".qr_decrypt()),
            AIReplyChatBubbleModel(text: "正在偷偷想你，差点被抓包😝", isIncoming: false, avatarName: /* 他 */ "S/b/uR6xuvffVp0Z7dVl+w==".qr_decrypt()),
            AIReplyChatBubbleModel(text: "少贫嘴", isIncoming: true, avatarName: /* 她 */ "ETMWtuJLCpZ0auvxN6FfHA==".qr_decrypt()),
            AIReplyChatBubbleModel(text: "这哪里是贫嘴，全是心里话，没想到这么快就被你给发现啦🤣🤣", isIncoming: false, avatarName: /* 他 */ "S/b/uR6xuvffVp0Z7dVl+w==".qr_decrypt())
        ]
    )

    static let express = AIReplyExpressModel(
        title: "“高情商暖男”的表达",
        leadingMessage: AIReplyChatBubbleModel(text: /* 吃饭了吗 */ "kXRdJjY+NLyTXAISyBT81A==".qr_decrypt(), isIncoming: true, avatarName: /* 她 */ "ETMWtuJLCpZ0auvxN6FfHA==".qr_decrypt()),
        options: [
            AIReplyExpressOptionModel(text: /* 吃过了，你也按时吃饭呀 */ "z22Ptr8ZcD4x7+N8rsbuhWpZ55+ta0EVrEr0GJHc3nYbuUkwS80TBPKaiipz+2mD".qr_decrypt()),
            AIReplyExpressOptionModel(text: /* 没呢，等会儿随便吃点 */ "FIFGfFpXMHM1WmL0fkegN5bT4rlQqGunS/KWMkLAzRk=".qr_decrypt()),
            AIReplyExpressOptionModel(text: "还没，肚子已经开始抗议了😂")
        ]
    )

}
