//
//  AIExpressSearchViewModel.swift
//  VeryFriendBoard
//
//  Created by xmiles on 16/7/2026.
//

import Foundation
import VeryFriendlyBoardBaseSDK

final class AIExpressSearchViewModel {

    typealias Completion = (Result<AIExpressSearchResultModel, Error>) -> Void


    func search(query rawQuery: String, completion: @escaping Completion) {
        let query = rawQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            completion(.failure(AIReplySearchError.emptyQuery))
            return
        }

        let requestBody: [String: Any] = [
            /* appName */ "hXBI/0mZhz7w91lWxRJhmg==".qr_decrypt(): BoardRuntimePalette.visibleTitle,
            /* enableCitation */ "p7UiUWQW/irhUeaZABlDpg==".qr_decrypt(): true,
            /* enableSystemMemory */ "twNI0eNkc7Am//qf5BgQoURk9nby6a0VnB1aPTPIerQ=".qr_decrypt(): true,
            /* enableWebSearch */ "EjfWv+hRUiVzweLxU8+ekA==".qr_decrypt(): true,
            /* multiChat */ "Z80A8iiZQ6F88ovimEeBFg==".qr_decrypt(): true,
            /* prdId */ "aCqYE1NwYTgEkHshD0Iq7A==".qr_decrypt(): BoardRuntimePalette.subscriptionProductCode,  //134001
            /* saveChatHistory */ "cDpiDT3zyS8MRzuUzUZ9QA==".qr_decrypt(): false,
            /* sessionId */ "Tu7EuyRWb8amVDSHYLz73w==".qr_decrypt(): makeRecognitionSessionID(),
            /* theme */ "3h262rPtx1H8i+uqkbZxCw==".qr_decrypt(): /* haoyongjianpan */ "F5M6BDMFXGl6TcNVnRcdFw==".qr_decrypt(),
            /* usrMsg */ "prBs9/EYS15FIWxE1NoVMg==".qr_decrypt(): makeStructuredMessage(from: query)
        ]

        AngularveinGenusgalax.representMultiplicationKissoflife.deflateOutfaceInterlocutor(
            RequestPath.aiReply,
            shackAwakenCulvert: [/* data */ "xeO8eHiBaoXxHvPdIM82vA==".qr_decrypt(): requestBody]
        ) { [weak self] response in
            guard let self else { return }
            do {
                let content = try self.extractContent(from: response)
                completion(.success(self.makeResultModel(query: query, content: content)))
            } catch {
                completion(.failure(error))
            }
        } blockJawboneMorphology: { code, message in
            completion(.failure(AIReplySearchError.requestFailed(code: code, message: message)))
        }
    }


    
    private func makeRecognitionSessionID() -> String {
        let deviceID = AngularveinGenusgalax.representMultiplicationKissoflife.unstapleSlipBodylotion
        let timestamp = Int64(Date().timeIntervalSince1970 * 1000)
        return "\(deviceID)-\(timestamp)"
    }

    private func makeStructuredMessage(from query: String) -> String {
        let profile = PersonaProfileStore.shared.currentProfile
        let persona: [String: String] = [
            "name": profile?.nickname ?? "",
            "gender": profile.map { $0.gender == .male ? "男" : "女" } ?? "",
            "age": profile?.age.map(String.init) ?? "",
            "hobby": profile?.hobbies.joined(separator: "、") ?? "",
            "usageScenario": profile?.places.joined(separator: "、") ?? "",
            "toneFeature": profile?.chatStyles.joined(separator: "、") ?? ""
        ]
        let payload: [String: Any] = [
            /* originalText */ "NgZDYIuMBkCBrA6YtGonCg==".qr_decrypt(): query,
            /* demandType */ "QdIxuGibwQCBaKXWswXABA==".qr_decrypt(): /* express */ "Odcif7oNq9aEuPfs8f4SKQ==".qr_decrypt(),
            "persona": persona
        ]

        guard
            let data = try? JSONSerialization.data(withJSONObject: payload, options: []),
            let jsonString = String(data: data, encoding: .utf8)
        else {
            return query
        }

        return jsonString
    }

    private func extractContent(from response: Any) throws -> String {
        if let content = response as? String {
            return try nonEmptyContent(content)
        }

        guard let responseDictionary = response as? [String: Any] else {
            throw AIReplySearchError.invalidResponse
        }

        let dataDictionary = responseDictionary[/* data */ "xeO8eHiBaoXxHvPdIM82vA==".qr_decrypt()] as? [String: Any] ?? responseDictionary
        if let responseModel = SaiboAiChatDataResponse(dictionary: dataDictionary) {
            return try nonEmptyContent(responseModel.message.content)
        }

        if let content = dataDictionary[/* content */ "wgSJXNeq4dVFUQeKTlNBiw==".qr_decrypt()] as? String {
            return try nonEmptyContent(content)
        }

        throw AIReplySearchError.invalidResponse
    }

    private func nonEmptyContent(_ content: String) throws -> String {
        let trimmedContent = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedContent.isEmpty else {
            throw AIReplySearchError.emptyContent
        }
        return trimmedContent
    }

    private func makeResultModel(query: String, content: String) -> AIExpressSearchResultModel {
        let options = optionTexts(from: content).map(AIReplyExpressOptionModel.init)
        return AIExpressSearchResultModel(
            navigationTitle: /* 高情商表达 */ "49S9ZmyprZ8oNJHuGcPQpw==".qr_decrypt(),
            query: query,
            highlightedReply: query,
            title: "“\(PersonaProfileStore.shared.currentProfile?.nickname ?? "\(query)")”的表达",
            options: options
        )
    }

    private func optionTexts(from content: String) -> [String] {
        if let resultList = parseResultList(from: content), !resultList.isEmpty {
            return resultList
        }

        let lines = content
            .components(separatedBy: .newlines)
            .map { cleanOptionPrefix($0.trimmingCharacters(in: .whitespacesAndNewlines)) }
            .filter { !$0.isEmpty }

        return lines.isEmpty ? [content] : lines
    }

    private func parseResultList(from content: String) -> [String]? {
        guard
            let data = content.data(using: .utf8),
            let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []),
            let dictionary = jsonObject as? [String: Any]
        else {
            return nil
        }

        if let resultList = dictionary[/* resultList */ "RFnqrCGx1D5bLURBuNsAjA==".qr_decrypt()] as? [String] {
            let cleanedList = resultList
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
            return cleanedList
        }

        if let message = dictionary[/* msg */ "sc/Oa0IjY25iKnmnporGwA==".qr_decrypt()] as? String {
            let trimmedMessage = message.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmedMessage.isEmpty ? nil : [trimmedMessage]
        }

        return nil
    }

    private func cleanOptionPrefix(_ text: String) -> String {
        let pattern = #"^\s*(?:[\d一二三四五六七八九十]+[\.、)]|[-*•])\s*"#
        return text.replacingOccurrences(of: pattern, with: "", options: .regularExpression)
    }
}

enum AIExpressSearchError: LocalizedError {
    case emptyQuery
    case emptyContent
    case invalidResponse
    case requestFailed(code: Int?, message: String)

    var errorDescription: String? {
        switch self {
        case .emptyQuery:
            return /* 请输入要生成的内容 */ "nkLaJhpxIoNgOVmQGNtWMSJI33Kixd8sMuZLXBXqL8M=".qr_decrypt()
        case .emptyContent:
            return /* 接口返回内容为空 */ "F7lUvLOhxxD5at4fTq0HRcpHFh5sg87rjltiVd6Zffo=".qr_decrypt()
        case .invalidResponse:
            return /* 接口返回数据格式异常 */ "PDULuEec5924J+dEf8dMh9t/voWSbBgGYhOluqz/HCU=".qr_decrypt()
        case .requestFailed(_, let message):
            return message.isEmpty ? /* 请求失败，请稍后再试 */ "qJHBJIJnxNb44ghQ4hTPbzQCt4s0vEbS8FRkkjJ0Cak=".qr_decrypt() : message
        }
    }
}
