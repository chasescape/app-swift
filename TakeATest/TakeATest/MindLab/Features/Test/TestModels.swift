//
//  TestModels.swift
//  MindLab
//

import Foundation

private func psychImageURL(from rawValue: String?) -> URL? {
    guard let value = rawValue?.trimmingCharacters(in: .whitespacesAndNewlines),
          !value.isEmpty else { return nil }
    if value.hasPrefix("//") { return URL(string: "https:\(value)") }
    if let url = URL(string: value), ["http", "https"].contains(url.scheme?.lowercased() ?? "") {
        return url
    }
    guard let baseURL = URL(string: PAConfiguration.dominName) else { return nil }
    return URL(string: value, relativeTo: baseURL)?.absoluteURL
}

struct TestCategory: Codable, Equatable, Identifiable, CategoryItem {
    let id: String
    let name: String
}

struct TestCategoryDTO: Decodable {
    let id: String
    let name: String
    let sortOrder: Int

    var category: TestCategory {
        TestCategory(id: id, name: name)
    }
}

struct TestItem: Codable, Equatable, Identifiable, ContentDetailable {
    let id: String
    let title: String
    let subtitle: String?
    let coverURL: URL?
    let homePageImageURL: URL?
    let categoryIds: [String]
    let estimatedMinutes: Int?
    let descriptionText: String
    let dataFilePath: String?
    let difficulty: String?
    let itemCount: Int?
    let questionCount: Int
    let testedCount: Int?
    let version: String?
    let preNotice: TestPreNotice?
    let matchRule: TestMatchRule?
    let results: [TestOutcome]

    init(
        id: String,
        title: String,
        subtitle: String?,
        coverURL: URL?,
        homePageImageURL: URL? = nil,
        categoryIds: [String],
        estimatedMinutes: Int?,
        descriptionText: String,
        dataFilePath: String? = nil,
        difficulty: String?,
        itemCount: Int?,
        questionCount: Int,
        testedCount: Int? = nil,
        version: String? = nil,
        preNotice: TestPreNotice? = nil,
        matchRule: TestMatchRule? = nil,
        results: [TestOutcome] = []
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.coverURL = coverURL
        self.homePageImageURL = homePageImageURL
        self.categoryIds = categoryIds
        self.estimatedMinutes = estimatedMinutes
        self.descriptionText = descriptionText
        self.dataFilePath = dataFilePath
        self.difficulty = difficulty
        self.itemCount = itemCount
        self.questionCount = questionCount
        self.testedCount = testedCount
        self.version = version
        self.preNotice = preNotice
        self.matchRule = matchRule
        self.results = results
    }
}

struct TestOption: Codable, Equatable, Identifiable {
    let id: String
    let text: String
    let score: Int
    let imageURL: URL?
    let resultId: String?
    let dimensionScores: [String: Int]

    init(
        id: String,
        text: String,
        score: Int,
        imageURL: URL? = nil,
        resultId: String? = nil,
        dimensionScores: [String: Int] = [:]
    ) {
        self.id = id
        self.text = text
        self.score = score
        self.imageURL = imageURL
        self.resultId = resultId
        self.dimensionScores = dimensionScores
    }
}

struct TestQuestion: Codable, Equatable, Identifiable {
    let id: String
    let text: String
    let options: [TestOption]
    let isMultipleChoice: Bool
    let imageURL: URL?

    init(id: String, text: String, options: [TestOption], isMultipleChoice: Bool, imageURL: URL? = nil) {
        self.id = id
        self.text = text
        self.options = options
        self.isMultipleChoice = isMultipleChoice
        self.imageURL = imageURL
    }
}

struct TestPreNotice: Codable, Equatable {
    let titleText: String
    let warmTip: String
}

struct TestDimension: Codable, Equatable, Identifiable {
    let id: String
    let name: String
}

struct TestMatchRule: Codable, Equatable {
    let dimensions: [TestDimension]
    let optionResultMap: [String: String]
    let optionScoreMap: [String: Int]
    let randomOnTie: Bool
    let type: String

    private enum CodingKeys: String, CodingKey {
        case dimensions, optionResultMap, optionScoreMap, randomOnTie, type
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        dimensions = (try? container.decode([TestDimension].self, forKey: .dimensions)) ?? []
        if let results = try? container.decode([String: String].self, forKey: .optionResultMap) {
            optionResultMap = results
        } else if let results = try? container.decode([String: Int].self, forKey: .optionResultMap) {
            optionResultMap = results.mapValues(String.init)
        } else {
            optionResultMap = [:]
        }
        if let scores = try? container.decode([String: Int].self, forKey: .optionScoreMap) {
            optionScoreMap = scores
        } else if let scores = try? container.decode([String: Double].self, forKey: .optionScoreMap) {
            optionScoreMap = scores.mapValues { Int($0) }
        } else if let scores = try? container.decode([String: String].self, forKey: .optionScoreMap) {
            optionScoreMap = scores.compactMapValues(Int.init)
        } else {
            optionScoreMap = [:]
        }
        randomOnTie = (try? container.decode(Bool.self, forKey: .randomOnTie)) ?? false
        type = (try? container.decode(String.self, forKey: .type)) ?? ""
    }
}

struct TestOutcome: Codable, Equatable, Identifiable {
    let id: String
    let title: String
    let detail: String
    let dimensionId: String?
    let dimensionIds: [String]?
    let imageURL: URL?
    let rangeMin: Int
    let rangeMax: Int

    init(
        id: String,
        title: String,
        detail: String,
        dimensionId: String?,
        dimensionIds: [String]? = nil,
        imageURL: URL?,
        rangeMin: Int,
        rangeMax: Int
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.dimensionId = dimensionId
        self.dimensionIds = dimensionIds
        self.imageURL = imageURL
        self.rangeMin = rangeMin
        self.rangeMax = rangeMax
    }

    func matches(dimensionId candidate: String?) -> Bool {
        guard let candidate else { return false }
        if let dimensionIds, !dimensionIds.isEmpty {
            return dimensionIds.contains(candidate)
        }
        return dimensionId == candidate
    }
}

struct PsychDetailDTO: Decodable {
    let categoryIds: [String]
    let coverImage: String?
    let homePageImage: String?
    let dataFilePath: String?
    let description: String?
    let id: Int
    let inputType: String?
    let matchRuleConfig: TestMatchRule?
    let preNotice: TestPreNotice?
    let questions: [PsychQuestionDTO]
    let results: [PsychResultDTO]
    let slogan: String?
    let sortOrder: Int?
    let testedCount: Int?
    let title: String

    private enum CodingKeys: String, CodingKey {
        case categoryIds, coverImage, homePageImage, dataFilePath, description, id, inputType, matchRuleConfig
        case preNotice, questions, results, slogan, sortOrder, testedCount, title
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        categoryIds = container.pa_stringArray(forKey: .categoryIds)
        coverImage = try? container.decode(String.self, forKey: .coverImage)
        homePageImage = try? container.decode(String.self, forKey: .homePageImage)
        dataFilePath = try? container.decode(String.self, forKey: .dataFilePath)
        description = try? container.decode(String.self, forKey: .description)
        id = try container.pa_int(forKey: .id)
        inputType = try? container.decode(String.self, forKey: .inputType)
        matchRuleConfig = try? container.decode(TestMatchRule.self, forKey: .matchRuleConfig)
        preNotice = try? container.decode(TestPreNotice.self, forKey: .preNotice)
        questions = (try? container.decode([PsychQuestionDTO].self, forKey: .questions)) ?? []
        results = (try? container.decode([PsychResultDTO].self, forKey: .results)) ?? []
        slogan = try? container.decode(String.self, forKey: .slogan)
        sortOrder = container.pa_optionalInt(forKey: .sortOrder)
        testedCount = container.pa_optionalInt(forKey: .testedCount)
        title = (try? container.decode(String.self, forKey: .title)) ?? ""
    }

    func item(requestedId: String) -> TestItem {
        TestItem(
            id: requestedId,
            title: title,
            subtitle: slogan,
            coverURL: psychImageURL(from: coverImage),
            homePageImageURL: psychImageURL(from: homePageImage),
            categoryIds: categoryIds,
            estimatedMinutes: nil,
            descriptionText: description ?? "",
            dataFilePath: dataFilePath,
            difficulty: nil,
            itemCount: questions.count,
            questionCount: questions.count,
            testedCount: testedCount,
            preNotice: preNotice,
            matchRule: matchRuleConfig,
            results: results.map(\.outcome)
        )
    }

    var mappedQuestions: [TestQuestion] {
        let normalizedInputType = inputType?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .replacingOccurrences(of: "_", with: "")
            .replacingOccurrences(of: "-", with: "") ?? ""
        let multiple = normalizedInputType.contains("multiple")
            || normalizedInputType.contains("multi")
            || normalizedInputType.contains("checkbox")
            || normalizedInputType.contains("多选")
            || normalizedInputType.contains("复选")
            || normalizedInputType == "2"
        return questions.map { $0.question(isMultipleChoice: multiple) }
    }
}

struct PsychListItemDTO: Decodable {
    let categoryIds: [String]
    let coverImage: String?
    let homePageImage: String?
    let dataFilePath: String?
    let description: String?
    let id: Int
    let inputType: String?
    let matchRuleConfig: TestMatchRule?
    let preNotice: TestPreNotice?
    let slogan: String?
    let sortOrder: Int
    let testedCount: Int?
    let title: String

    private enum CodingKeys: String, CodingKey {
        case categoryIds
        case coverImage
        case homePageImage
        case dataFilePath
        case description
        case id
        case inputType
        case matchRuleConfig
        case preNotice
        case slogan
        case sortOrder
        case testedCount
        case title
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        if let stringIds = try? container.decode([String].self, forKey: .categoryIds) {
            categoryIds = stringIds
        } else if let numberIds = try? container.decode([Int].self, forKey: .categoryIds) {
            categoryIds = numberIds.map(String.init)
        } else {
            categoryIds = []
        }

        coverImage = try? container.decode(String.self, forKey: .coverImage)
        homePageImage = try? container.decode(String.self, forKey: .homePageImage)
        dataFilePath = try? container.decode(String.self, forKey: .dataFilePath)
        description = try? container.decode(String.self, forKey: .description)
        if let numberId = try? container.decode(Int.self, forKey: .id) {
            id = numberId
        } else if let stringId = try? container.decode(String.self, forKey: .id),
                  let numberId = Int(stringId) {
            id = numberId
        } else {
            throw DecodingError.dataCorruptedError(
                forKey: .id,
                in: container,
                debugDescription: "心理测试 id 必须是数字或数字字符串"
            )
        }
        inputType = try? container.decode(String.self, forKey: .inputType)
        matchRuleConfig = try? container.decode(TestMatchRule.self, forKey: .matchRuleConfig)
        preNotice = try? container.decode(TestPreNotice.self, forKey: .preNotice)
        slogan = try? container.decode(String.self, forKey: .slogan)
        if let value = try? container.decode(Int.self, forKey: .sortOrder) {
            sortOrder = value
        } else if let value = try? container.decode(String.self, forKey: .sortOrder) {
            sortOrder = Int(value) ?? 0
        } else {
            sortOrder = 0
        }
        if let value = try? container.decode(Int.self, forKey: .testedCount) {
            testedCount = value
        } else if let value = try? container.decode(String.self, forKey: .testedCount) {
            testedCount = Int(value)
        } else {
            testedCount = nil
        }
        title = (try? container.decode(String.self, forKey: .title)) ?? ""
    }

    var item: TestItem {
        TestItem(
            id: String(id),
            title: title,
            subtitle: slogan,
            coverURL: psychImageURL(from: coverImage),
            homePageImageURL: psychImageURL(from: homePageImage),
            categoryIds: categoryIds,
            estimatedMinutes: nil,
            descriptionText: description ?? "",
            dataFilePath: dataFilePath,
            difficulty: nil,
            itemCount: nil,
            questionCount: 0,
            testedCount: testedCount,
            preNotice: preNotice,
            matchRule: matchRuleConfig
        )
    }
}

struct PsychQuestionDTO: Decodable {
    let id: String
    let image: String?
    let options: [PsychOptionDTO]
    let text: String

    private enum CodingKeys: String, CodingKey { case id, image, options, text }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.pa_string(forKey: .id)
        image = try? container.decode(String.self, forKey: .image)
        options = (try? container.decode([PsychOptionDTO].self, forKey: .options)) ?? []
        text = (try? container.decode(String.self, forKey: .text)) ?? ""
    }

    func question(isMultipleChoice: Bool) -> TestQuestion {
        TestQuestion(
            id: id,
            text: text,
            options: options.map(\.option),
            isMultipleChoice: isMultipleChoice,
            imageURL: image.flatMap(URL.init(string:))
        )
    }
}

struct PsychOptionDTO: Decodable {
    let dimensionScores: [String: Int]
    let id: String
    let image: String?
    let resultId: String?
    let score: Int
    let text: String

    private enum CodingKeys: String, CodingKey {
        case dimensionScores, id, image, resultId, score, text
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let scores = try? container.decode([String: Int].self, forKey: .dimensionScores) {
            dimensionScores = scores
        } else if let scores = try? container.decode([String: Double].self, forKey: .dimensionScores) {
            dimensionScores = scores.mapValues { Int($0) }
        } else {
            dimensionScores = [:]
        }
        id = try container.pa_string(forKey: .id)
        image = try? container.decode(String.self, forKey: .image)
        resultId = container.pa_optionalString(forKey: .resultId)
        score = container.pa_optionalInt(forKey: .score) ?? 0
        text = (try? container.decode(String.self, forKey: .text)) ?? ""
    }

    var option: TestOption {
        TestOption(
            id: id,
            text: text,
            score: score,
            imageURL: image.flatMap(URL.init(string:)),
            resultId: resultId,
            dimensionScores: dimensionScores
        )
    }
}

struct PsychResultDTO: Decodable {
    let desc: String
    let dimensionId: String?
    let dimensionIds: [String]
    let id: String
    let image: String?
    let matchItemList: [PsychJSONValue]
    let rangeMax: Int
    let rangeMin: Int
    let title: String

    private enum CodingKeys: String, CodingKey {
        case desc, dimensionId, dimensionIds, id, image, matchItemList, rangeMax, rangeMin, title
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        desc = (try? container.decode(String.self, forKey: .desc)) ?? ""
        dimensionIds = container.pa_stringArray(forKey: .dimensionIds)
        dimensionId = container.pa_optionalString(forKey: .dimensionId) ?? dimensionIds.first
        id = try container.pa_string(forKey: .id)
        image = try? container.decode(String.self, forKey: .image)
        matchItemList = (try? container.decode([PsychJSONValue].self, forKey: .matchItemList)) ?? []
        rangeMax = container.pa_optionalInt(forKey: .rangeMax) ?? 0
        rangeMin = container.pa_optionalInt(forKey: .rangeMin) ?? 0
        title = (try? container.decode(String.self, forKey: .title)) ?? ""
    }

    var outcome: TestOutcome {
        TestOutcome(
            id: id,
            title: title,
            detail: desc,
            dimensionId: dimensionId,
            dimensionIds: dimensionIds,
            imageURL: image.flatMap(URL.init(string:)),
            rangeMin: rangeMin,
            rangeMax: rangeMax
        )
    }
}

/// `matchItemList` 的元素结构由不同匹配规则决定，先完整保留后端 JSON，
/// 避免字段新增或类型变化导致整个心理测试详情解码失败。
enum PsychJSONValue: Decodable, Equatable {
    case string(String)
    case number(Double)
    case bool(Bool)
    case object([String: PsychJSONValue])
    case array([PsychJSONValue])
    case null

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() { self = .null }
        else if let value = try? container.decode(Bool.self) { self = .bool(value) }
        else if let value = try? container.decode(Double.self) { self = .number(value) }
        else if let value = try? container.decode(String.self) { self = .string(value) }
        else if let value = try? container.decode([String: PsychJSONValue].self) { self = .object(value) }
        else if let value = try? container.decode([PsychJSONValue].self) { self = .array(value) }
        else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "不支持的 matchItemList 数据")
        }
    }
}

private extension KeyedDecodingContainer {
    func pa_string(forKey key: Key) throws -> String {
        if let value = try? decode(String.self, forKey: key) { return value }
        if let value = try? decode(Int.self, forKey: key) { return String(value) }
        throw DecodingError.dataCorruptedError(
            forKey: key,
            in: self,
            debugDescription: "字段必须是字符串或数字"
        )
    }

    func pa_optionalString(forKey key: Key) -> String? {
        if let value = try? decode(String.self, forKey: key) { return value }
        if let value = try? decode(Int.self, forKey: key) { return String(value) }
        return nil
    }

    func pa_int(forKey key: Key) throws -> Int {
        if let value = pa_optionalInt(forKey: key) { return value }
        throw DecodingError.dataCorruptedError(
            forKey: key,
            in: self,
            debugDescription: "字段必须是数字或数字字符串"
        )
    }

    func pa_optionalInt(forKey key: Key) -> Int? {
        if let value = try? decode(Int.self, forKey: key) { return value }
        if let value = try? decode(Double.self, forKey: key) { return Int(value) }
        if let value = try? decode(String.self, forKey: key) { return Int(value) }
        return nil
    }

    func pa_stringArray(forKey key: Key) -> [String] {
        if let values = try? decode([String].self, forKey: key) { return values }
        if let values = try? decode([Int].self, forKey: key) { return values.map(String.init) }
        return []
    }
}

struct TestAnswer: Codable, Equatable {
    let questionId: String
    let optionIds: [String]
}

struct TestResult: Codable, Equatable, Identifiable {
    let id: String
    let testId: String
    let testTitle: String
    let score: Int
    let summary: String
    let detailAnalysis: String
    let recommendedTestIds: [String]
    let finishedAt: Date
    let testVersion: String?
    let scoringVersion: String?
    let answers: [TestAnswer]?
}
