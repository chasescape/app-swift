//
//  ThreadSafeArray.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation

// MARK: - 线程安全集合协议

/// 线程安全集合协议
protocol ThreadSafeCollection {
    associatedtype Element
    
    /// 元素数量
    var count: Int { get }
    
    /// 是否为空
    var isEmpty: Bool { get }
    
    /// 追加元素
    func append(_ element: Element)
    
    /// 清空集合
    func clear()
}

// MARK: - 线程安全配置

/// 线程安全配置
struct ThreadSafeConfiguration {
    /// 队列标签
    let queueLabel: String
    /// 队列服务质量
    let qos: DispatchQoS
    /// 是否启用调试日志
    let enableDebugLog: Bool
    
    /// 默认配置
    static let `default` = ThreadSafeConfiguration(
        queueLabel: "com.sdk.threadsafe.array",
        qos: .default,
        enableDebugLog: false
    )
}

// MARK: - 线程安全数组

/// 线程安全数组
/// 使用读写锁（Concurrent Queue + Barrier）实现的线程安全数组
///
/// 特性：
/// - 支持多线程并发读取
/// - 写操作互斥
/// - 类型安全
/// - 支持高阶函数（map、filter、reduce等）
/// - 支持下标访问
///
/// 使用示例：
/// ```swift
/// let array = ThreadSafeArray<Int>()
/// array.append(1)
/// array.append(2)
/// print(array.count) // 2
/// ```
class ThreadSafeArray<Element>: ThreadSafeCollection {
    
    // MARK: - 私有属性
    
    /// 内部数组存储
    private var storage: [Element] = []
    
    /// 并发队列（支持多读单写）
    private let queue: DispatchQueue
    
    /// 配置信息
    private let configuration: ThreadSafeConfiguration
    
    // MARK: - 公开属性
    
    /// 数组元素数量
    var count: Int {
        return queue.sync { storage.count }
    }
    
    /// 数组是否为空
    var isEmpty: Bool {
        return queue.sync { storage.isEmpty }
    }
    
    /// 数组第一个元素
    var first: Element? {
        return queue.sync { storage.first }
    }
    
    /// 数组最后一个元素
    var last: Element? {
        return queue.sync { storage.last }
    }
    
    /// 数组容量
    var capacity: Int {
        return queue.sync { storage.capacity }
    }
    
    // MARK: - 初始化
    
    /// 默认初始化
    convenience init() {
        self.init(configuration: .default)
    }
    
    /// 使用队列标签初始化
    /// - Parameter queueLabel: 队列标签
    convenience init(queueLabel: String) {
        let config = ThreadSafeConfiguration(
            queueLabel: queueLabel,
            qos: .default,
            enableDebugLog: false
        )
        self.init(configuration: config)
    }
    
    /// 使用配置初始化
    /// - Parameter configuration: 线程安全配置
    init(configuration: ThreadSafeConfiguration = .default) {
        self.configuration = configuration
        self.queue = DispatchQueue(
            label: configuration.queueLabel,
            qos: configuration.qos,
            attributes: .concurrent
        )
    }
    
    /// 使用数组初始化
    /// - Parameter elements: 初始元素数组
    convenience init(_ elements: [Element]) {
        self.init()
        self.storage = elements
    }
    
    // MARK: - 公开方法 - 基础操作
    
    /// 获取数组副本
    /// - Returns: 数组副本
    func getAll() -> [Element] {
        return queue.sync { storage }
    }
    
    /// 获取数组并清空
    /// - Returns: 数组副本
    func removeAll() -> [Element] {
        return queue.sync(flags: .barrier) {
            let result = storage
            storage.removeAll()
            logDebug("已清空数组，返回 \(result.count) 个元素")
            return result
        }
    }
    
    /// 追加元素
    /// - Parameter element: 要追加的元素
    func append(_ element: Element) {
        queue.async(flags: .barrier) {
            self.storage.append(element)
            self.logDebug("已追加元素，当前数量: \(self.storage.count)")
        }
    }
    
    /// 同步追加元素（等待完成）
    /// - Parameter element: 要追加的元素
    func appendSync(_ element: Element) {
        queue.sync(flags: .barrier) {
            self.storage.append(element)
            self.logDebug("已同步追加元素，当前数量: \(self.storage.count)")
        }
    }
    
    /// 追加多个元素
    /// - Parameter elements: 要追加的元素数组
    func append(contentsOf elements: [Element]) {
        guard !elements.isEmpty else { return }
        
        queue.async(flags: .barrier) {
            self.storage.append(contentsOf: elements)
            self.logDebug("已追加 \(elements.count) 个元素，当前数量: \(self.storage.count)")
        }
    }
    
    /// 插入元素到指定位置
    /// - Parameters:
    ///   - element: 要插入的元素
    ///   - index: 插入位置
    func insert(_ element: Element, at index: Int) {
        queue.async(flags: .barrier) {
            guard self.storage.indices.contains(index) else {
                self.logDebug("⚠️ 索引 \(index) 越界，追加到末尾")
                self.storage.append(element)
                return
            }
            self.storage.insert(element, at: index)
            self.logDebug("已在索引 \(index) 插入元素")
        }
    }
    
    /// 设置数组
    /// - Parameter newArray: 新的数组
    func set(_ newArray: [Element]) {
        queue.async(flags: .barrier) {
            self.storage = newArray
            self.logDebug("已设置新数组，数量: \(newArray.count)")
        }
    }
    
    /// 清空数组
    func clear() {
        queue.async(flags: .barrier) {
            let oldCount = self.storage.count
            self.storage.removeAll()
            self.logDebug("已清空数组，移除了 \(oldCount) 个元素")
        }
    }
    
    /// 同步清空数组（等待完成）
    func clearSync() {
        queue.sync(flags: .barrier) {
            let oldCount = self.storage.count
            self.storage.removeAll()
            self.logDebug("已同步清空数组，移除了 \(oldCount) 个元素")
        }
    }
    
    // MARK: - 公开方法 - 元素访问
    
    /// 获取指定索引的元素
    /// - Parameter index: 索引
    /// - Returns: 元素，如果索引无效则返回nil
    func element(at index: Int) -> Element? {
        return queue.sync {
            guard storage.indices.contains(index) else { return nil }
            return storage[index]
        }
    }
    
    /// 下标访问（安全）
    /// - Parameter index: 索引
    /// - Returns: 元素，如果索引无效则返回nil
    subscript(safe index: Int) -> Element? {
        return element(at: index)
    }
    
    /// 更新指定索引的元素
    /// - Parameters:
    ///   - index: 索引
    ///   - element: 新元素
    /// - Returns: 是否更新成功
    @discardableResult
    func update(at index: Int, with element: Element) -> Bool {
        return queue.sync(flags: .barrier) {
            guard storage.indices.contains(index) else { return false }
            storage[index] = element
            logDebug("已更新索引 \(index) 的元素")
            return true
        }
    }
    
    // MARK: - 公开方法 - 元素移除
    
    /// 移除指定索引的元素
    /// - Parameter index: 索引
    /// - Returns: 被移除的元素，如果索引无效则返回nil
    @discardableResult
    func remove(at index: Int) -> Element? {
        return queue.sync(flags: .barrier) {
            guard storage.indices.contains(index) else { return nil }
            let element = storage.remove(at: index)
            logDebug("已移除索引 \(index) 的元素，剩余: \(storage.count)")
            return element
        }
    }
    
    /// 移除第一个元素
    /// - Returns: 被移除的元素，如果数组为空则返回nil
    @discardableResult
    func removeFirst() -> Element? {
        return queue.sync(flags: .barrier) {
            guard !storage.isEmpty else { return nil }
            let element = storage.removeFirst()
            logDebug("已移除第一个元素，剩余: \(storage.count)")
            return element
        }
    }
    
    /// 移除最后一个元素
    /// - Returns: 被移除的元素，如果数组为空则返回nil
    @discardableResult
    func removeLast() -> Element? {
        return queue.sync(flags: .barrier) {
            guard !storage.isEmpty else { return nil }
            let element = storage.removeLast()
            logDebug("已移除最后一个元素，剩余: \(storage.count)")
            return element
        }
    }
    
    /// 移除前N个元素
    /// - Parameter count: 要移除的数量
    /// - Returns: 被移除的元素数组
    func removeFirst(_ count: Int) -> [Element] {
        return queue.sync(flags: .barrier) {
            let removeCount = Swift.min(count, storage.count)
            guard removeCount > 0 else { return [] }
            
            let removed = Array(storage.prefix(removeCount))
            storage.removeFirst(removeCount)
            logDebug("已移除前 \(removeCount) 个元素，剩余: \(storage.count)")
            return removed
        }
    }
    
    /// 移除满足条件的所有元素
    /// - Parameter predicate: 条件判断
    /// - Returns: 被移除的元素数组
    func removeAll(where predicate: (Element) -> Bool) -> [Element] {
        return queue.sync(flags: .barrier) {
            var removed: [Element] = []
            storage.removeAll { element in
                let shouldRemove = predicate(element)
                if shouldRemove {
                    removed.append(element)
                }
                return shouldRemove
            }
            logDebug("已移除 \(removed.count) 个元素，剩余: \(storage.count)")
            return removed
        }
    }
    
    // MARK: - 公开方法 - 查询操作
    
    /// 检查是否包含指定元素
    /// - Parameter element: 要检查的元素
    /// - Returns: 是否包含
    func contains(_ element: Element) -> Bool where Element: Equatable {
        return queue.sync { storage.contains(element) }
    }
    
    /// 检查是否满足条件
    /// - Parameter predicate: 条件判断
    /// - Returns: 是否满足
    func contains(where predicate: (Element) -> Bool) -> Bool {
        return queue.sync { storage.contains(where: predicate) }
    }
    
    /// 查找第一个满足条件的元素
    /// - Parameter predicate: 条件判断
    /// - Returns: 找到的元素
    func first(where predicate: (Element) -> Bool) -> Element? {
        return queue.sync { storage.first(where: predicate) }
    }
    
    /// 查找第一个满足条件的元素的索引
    /// - Parameter predicate: 条件判断
    /// - Returns: 元素索引
    func firstIndex(where predicate: (Element) -> Bool) -> Int? {
        return queue.sync { storage.firstIndex(where: predicate) }
    }
    
    // MARK: - 公开方法 - 高阶函数
    
    /// 过滤数组
    /// - Parameter predicate: 过滤条件
    /// - Returns: 过滤后的数组
    func filter(_ predicate: (Element) -> Bool) -> [Element] {
        return queue.sync { storage.filter(predicate) }
    }
    
    /// 映射数组
    /// - Parameter transform: 转换函数
    /// - Returns: 转换后的数组
    func map<U>(_ transform: (Element) -> U) -> [U] {
        return queue.sync { storage.map(transform) }
    }
    
    /// 压缩映射数组
    /// - Parameter transform: 转换函数
    /// - Returns: 转换后的非nil数组
    func compactMap<U>(_ transform: (Element) -> U?) -> [U] {
        return queue.sync { storage.compactMap(transform) }
    }
    
    /// 扁平化映射数组
    /// - Parameter transform: 转换函数
    /// - Returns: 扁平化后的数组
    func flatMap<U>(_ transform: (Element) -> [U]) -> [U] {
        return queue.sync { storage.flatMap(transform) }
    }
    
    /// 归约数组
    /// - Parameters:
    ///   - initialResult: 初始值
    ///   - nextPartialResult: 归约函数
    /// - Returns: 归约结果
    func reduce<Result>(_ initialResult: Result, _ nextPartialResult: (Result, Element) -> Result) -> Result {
        return queue.sync { storage.reduce(initialResult, nextPartialResult) }
    }
    
    /// 遍历数组
    /// - Parameter body: 遍历操作
    func forEach(_ body: (Element) -> Void) {
        queue.sync { storage.forEach(body) }
    }
    
    /// 排序数组
    /// - Parameter areInIncreasingOrder: 排序规则
    /// - Returns: 排序后的数组
    func sorted(by areInIncreasingOrder: (Element, Element) -> Bool) -> [Element] {
        return queue.sync { storage.sorted(by: areInIncreasingOrder) }
    }
    
    // MARK: - 公开方法 - 批量操作
    
    /// 批量操作（线程安全）
    /// - Parameter operations: 操作闭包
    func performBatch(_ operations: (inout [Element]) -> Void) {
        queue.sync(flags: .barrier) {
            operations(&storage)
            logDebug("批量操作完成，当前数量: \(storage.count)")
        }
    }
    
    /// 批量读取操作
    /// - Parameter operations: 读取操作闭包
    /// - Returns: 操作结果
    func performRead<T>(_ operations: ([Element]) -> T) -> T {
        return queue.sync {
            operations(storage)
        }
    }
    
    // MARK: - 私有方法
    
    /// 调试日志
    /// - Parameter message: 日志消息
    private func logDebug(_ message: String) {
        #if DEBUG
        if configuration.enableDebugLog {
            print("🔒 ThreadSafeArray: \(message)")
        }
        #endif
    }
}

// MARK: - Equatable 扩展

extension ThreadSafeArray where Element: Equatable {
    
    /// 移除指定元素的第一个匹配项
    /// - Parameter element: 要移除的元素
    /// - Returns: 是否移除成功
    @discardableResult
    func removeFirst(_ element: Element) -> Bool {
        return queue.sync(flags: .barrier) {
            guard let index = storage.firstIndex(of: element) else { return false }
            storage.remove(at: index)
            logDebug("已移除元素，剩余: \(storage.count)")
            return true
        }
    }
    
    /// 移除指定元素的所有匹配项
    /// - Parameter element: 要移除的元素
    /// - Returns: 移除的数量
    @discardableResult
    func removeAll(_ element: Element) -> Int {
        return queue.sync(flags: .barrier) {
            let originalCount = storage.count
            storage.removeAll { $0 == element }
            let removedCount = originalCount - storage.count
            logDebug("已移除 \(removedCount) 个元素，剩余: \(storage.count)")
            return removedCount
        }
    }
}

// MARK: - 事件专用扩展

extension ThreadSafeArray where Element == [String: Any] {
    
    /// 获取事件数量
    var eventCount: Int {
        return count
    }
    
    /// 检查是否达到阈值
    /// - Parameter threshold: 阈值
    /// - Returns: 是否达到阈值
    func reachedThreshold(_ threshold: Int) -> Bool {
        return count >= threshold
    }
    
    /// 批量获取并移除
    /// - Parameter batchSize: 批次大小
    /// - Returns: 事件批次
    func removeBatch(_ batchSize: Int) -> [[String: Any]] {
        return queue.sync(flags: .barrier) {
            let actualSize = Swift.min(batchSize, storage.count)
            guard actualSize > 0 else { return [] }
            
            let batch = Array(storage.prefix(actualSize))
            storage.removeFirst(actualSize)
            logDebug("已移除批次 \(actualSize) 个事件，剩余: \(storage.count)")
            return batch
        }
    }
}

// MARK: - 序列协议

extension ThreadSafeArray: Sequence {
    
    /// 创建迭代器
    func makeIterator() -> Array<Element>.Iterator {
        return getAll().makeIterator()
    }
}

// MARK: - 集合协议

extension ThreadSafeArray: Collection {
    
    typealias Index = Int
    
    var startIndex: Int {
        return queue.sync { storage.startIndex }
    }
    
    var endIndex: Int {
        return queue.sync { storage.endIndex }
    }
    
    func index(after i: Int) -> Int {
        return i + 1
    }
    
    subscript(position: Int) -> Element {
        return queue.sync { storage[position] }
    }
}

// MARK: - 调试支持

#if DEBUG
extension ThreadSafeArray: CustomStringConvertible {
    var description: String {
        return queue.sync {
            return "ThreadSafeArray(count: \(storage.count), elements: \(storage))"
        }
    }
    
    /// 打印数组状态
    func printStatus() {
        queue.sync {
            print("""
            🔒 ThreadSafeArray 状态:
            - 元素数量: \(storage.count)
            - 是否为空: \(storage.isEmpty)
            - 容量: \(storage.capacity)
            - 第一个元素: \(storage.first.map { "\($0)" } ?? "无")
            - 最后一个元素: \(storage.last.map { "\($0)" } ?? "无")
            """)
        }
    }
}
#endif
