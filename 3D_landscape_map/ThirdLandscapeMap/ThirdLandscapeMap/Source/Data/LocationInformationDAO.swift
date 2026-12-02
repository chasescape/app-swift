//
//  LocationInformationDAO.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/4/26.
//

import Foundation
import GRDB

/// 位置信息数据库操作类
/// 提供LocationInformationModel的增删改查功能
class LocationInformationDAO {
    
    // MARK: - Singleton
    
    static let shared = LocationInformationDAO()
    
    // MARK: - Properties
    
    /// 数据库队列
    private var dbQueue: DatabaseQueue?
    
    // MARK: - Initialization
    
    private init() {
        setupDatabase()
    }
    
    // MARK: - Setup
    
    private func setupDatabase() {
        do {
            let fileManager = FileManager.default
            let dbPath = try fileManager
                .url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
                .appendingPathComponent("location_information.db")
                .path
            
            dbQueue = try DatabaseQueue(path: dbPath)
            
            // 创建表
            try dbQueue?.write { db in
                try LocationInformationCache.createTable(in: db)
            }
        } catch {
            print("数据库初始化失败: \(error)")
        }
    }
    
    // MARK: - Public Methods - Insert
    
    /// 插入位置信息
    /// - Parameter model: 位置信息模型
    /// - Returns: 是否成功
    @discardableResult
    func insert(_ model: LocationInformationModel) throws -> Bool {
        guard let dbQueue = dbQueue else {
            throw DatabaseError.databaseNotInitialized
        }
        
        let cache = LocationInformationCache(from: model)
        
        return try dbQueue.write { db in
            try cache.insert(db)
            return true
        }
    }
    
    /// 批量插入位置信息
    /// - Parameter models: 位置信息模型数组
    /// - Returns: 成功插入的数量
    func insertBatch(_ models: [LocationInformationModel]) throws -> Int {
        guard let dbQueue = dbQueue else {
            throw DatabaseError.databaseNotInitialized
        }
        
        let caches = models.map { LocationInformationCache(from: $0) }
        
        return try dbQueue.write { db in
            var count = 0
            for cache in caches {
                try cache.insert(db)
                count += 1
            }
            return count
        }
    }
    
    // MARK: - Public Methods - Update
    
    /// 更新位置信息
    /// - Parameter model: 位置信息模型
    /// - Returns: 是否成功
    func update(_ model: LocationInformationModel) throws -> Bool {
        guard let dbQueue = dbQueue else {
            throw DatabaseError.databaseNotInitialized
        }
        
        var cache = LocationInformationCache(from: model)
        cache.updatedAt = Date()
        
        return try dbQueue.write { db in
            try cache.update(db)
            return true
        }
    }
    
    /// 根据ID更新位置信息
    /// - Parameters:
    ///   - id: 位置ID
    ///   - model: 位置信息模型
    /// - Returns: 是否成功
    func update(id: String, with model: LocationInformationModel) throws -> Bool {
        guard let dbQueue = dbQueue else {
            throw DatabaseError.databaseNotInitialized
        }
        
        var cache = LocationInformationCache(from: model)
        cache.id = id
        cache.updatedAt = Date()
        
        return try dbQueue.write { db in
            try cache.update(db)
            return true
        }
    }
    
    // MARK: - Public Methods - Delete
    
    /// 根据ID删除位置信息
    /// - Parameter id: 位置ID
    /// - Returns: 是否成功
    func delete(id: String) throws -> Bool {
        guard let dbQueue = dbQueue else {
            throw DatabaseError.databaseNotInitialized
        }
        
        return try dbQueue.write { db in
            try LocationInformationCache.deleteOne(db, key: id)
            return true
        }
    }
    
    /// 批量删除位置信息
    /// - Parameter ids: 位置ID数组
    /// - Returns: 成功删除的数量
    func deleteBatch(ids: [String]) throws -> Int {
        guard let dbQueue = dbQueue else {
            throw DatabaseError.databaseNotInitialized
        }
        
        return try dbQueue.write { db in
            var count = 0
            for id in ids {
                if try LocationInformationCache.deleteOne(db, key: id) {
                    count += 1
                }
            }
            return count
        }
    }
    
    /// 删除所有位置信息
    /// - Returns: 删除的数量
    func deleteAll() throws -> Int {
        guard let dbQueue = dbQueue else {
            throw DatabaseError.databaseNotInitialized
        }
        
        return try dbQueue.write { db in
            try LocationInformationCache.deleteAll(db)
        }
    }
    
    /// 根据关键词删除位置信息
    /// - Parameter keyword: 搜索关键词
    /// - Returns: 删除的数量
    func deleteByKeyword(_ keyword: String) throws -> Int {
        guard let dbQueue = dbQueue else {
            throw DatabaseError.databaseNotInitialized
        }
        
        return try dbQueue.write { db in
            try LocationInformationCache
                .filter(Column(/*keyword*/"0xaGuJyLMLVYVFra33tHIA==".dm_decrypt()) == keyword)
                .deleteAll(db)
        }
    }
    
    // MARK: - Public Methods - Query
    
    /// 根据ID查询位置信息
    /// - Parameter id: 位置ID
    /// - Returns: 位置信息模型，如果不存在返回nil
    func query(id: String) throws -> LocationInformationModel? {
        guard let dbQueue = dbQueue else {
            throw DatabaseError.databaseNotInitialized
        }
        
        return try dbQueue.read { db in
            guard let cache = try LocationInformationCache.fetchOne(db, key: id) else {
                return nil
            }
            return cache.toLocationInformationModel()
        }
    }
    
    /// 查询所有位置信息
    /// - Returns: 位置信息模型数组
    func queryAll() throws -> [LocationInformationModel] {
        guard let dbQueue = dbQueue else {
            throw DatabaseError.databaseNotInitialized
        }
        
        return try dbQueue.read { db in
            let caches = try LocationInformationCache.fetchAll(db)
            return caches.map { $0.toLocationInformationModel() }
        }
    }
    
    /// 根据关键词查询位置信息
    /// - Parameter keyword: 搜索关键词
    /// - Returns: 位置信息模型数组
    func queryByKeyword(_ keyword: String) throws -> [LocationInformationModel] {
        guard let dbQueue = dbQueue else {
            throw DatabaseError.databaseNotInitialized
        }
        
        return try dbQueue.read { db in
            let caches = try LocationInformationCache
                .filter(Column(/*keyword*/"0xaGuJyLMLVYVFra33tHIA==".dm_decrypt()) == keyword)
                .order(Column("createdAt").desc)
                .fetchAll(db)
            return caches.map { $0.toLocationInformationModel() }
        }
    }
    
    /// 根据关键词查询位置信息
    /// - Parameter keyword: 搜索关键词
    /// - Returns: 位置信息模型数组
    func queryByName(_ name: String) throws -> [LocationInformationModel] {
        guard let dbQueue = dbQueue else {
            throw DatabaseError.databaseNotInitialized
        }
        
        return try dbQueue.read { db in
            let caches = try LocationInformationCache
                .filter(Column(/*name*/"+sYAHKVbZPNzrKC7jMmNqg==".dm_decrypt()) == name)
                .order(Column("createdAt").desc)
                .fetchAll(db)
            return caches.map { $0.toLocationInformationModel() }
        }
    }
    
    /// 根据关键词模糊查询位置信息
    /// - Parameter keyword: 搜索关键词
    /// - Returns: 位置信息模型数组
    func queryByKeywordLike(_ keyword: String) throws -> [LocationInformationModel] {
        guard let dbQueue = dbQueue else {
            throw DatabaseError.databaseNotInitialized
        }
        
        return try dbQueue.read { db in
            let pattern = "%\(keyword)%"
            let caches = try LocationInformationCache
                .filter(Column(/*keyword*/"0xaGuJyLMLVYVFra33tHIA==".dm_decrypt()).like(pattern) || Column(/*name*/"+sYAHKVbZPNzrKC7jMmNqg==".dm_decrypt()).like(pattern) || Column(/*address*/"kiwBvigT9AyPOvxBuI8f7A==".dm_decrypt()).like(pattern))
                .order(Column("createdAt").desc)
                .fetchAll(db)
            return caches.map { $0.toLocationInformationModel() }
        }
    }
    
    /// 分页查询位置信息
    /// - Parameters:
    ///   - page: 页码（从1开始）
    ///   - pageSize: 每页数量
    /// - Returns: 位置信息模型数组
    func queryPaged(page: Int, pageSize: Int) throws -> [LocationInformationModel] {
        guard let dbQueue = dbQueue else {
            throw DatabaseError.databaseNotInitialized
        }
        
        let offset = (page - 1) * pageSize
        
        return try dbQueue.read { db in
            let caches = try LocationInformationCache
                .order(Column("createdAt").desc)
                .limit(pageSize, offset: offset)
                .fetchAll(db)
            return caches.map { $0.toLocationInformationModel() }
        }
    }
    
    /// 查询最近的位置信息
    /// - Parameter limit: 返回数量限制
    /// - Returns: 位置信息模型数组
    func queryRecent(limit: Int = 10) throws -> [LocationInformationModel] {
        guard let dbQueue = dbQueue else {
            throw DatabaseError.databaseNotInitialized
        }
        
        return try dbQueue.read { db in
            let caches = try LocationInformationCache
                .order(Column("createdAt").desc)
                .limit(limit)
                .fetchAll(db)
            return caches.map { $0.toLocationInformationModel() }
        }
    }
    
    /// 统计位置信息数量
    /// - Returns: 总数量
    func count() throws -> Int {
        guard let dbQueue = dbQueue else {
            throw DatabaseError.databaseNotInitialized
        }
        
        return try dbQueue.read { db in
            try LocationInformationCache.fetchCount(db)
        }
    }
    
    /// 根据关键词统计数量
    /// - Parameter keyword: 搜索关键词
    /// - Returns: 数量
    func countByKeyword(_ keyword: String) throws -> Int {
        guard let dbQueue = dbQueue else {
            throw DatabaseError.databaseNotInitialized
        }
        
        return try dbQueue.read { db in
            try LocationInformationCache
                .filter(Column(/*keyword*/"0xaGuJyLMLVYVFra33tHIA==".dm_decrypt()) == keyword)
                .fetchCount(db)
        }
    }
    
    /// 检查位置信息是否存在
    /// - Parameter id: 位置ID
    /// - Returns: 是否存在
    func exists(id: String) throws -> Bool {
        guard let dbQueue = dbQueue else {
            throw DatabaseError.databaseNotInitialized
        }
        
        return try dbQueue.read { db in
            try LocationInformationCache.exists(db, key: id)
        }
    }
}

// MARK: - DatabaseError

enum DatabaseError: LocalizedError {
    case databaseNotInitialized
    case insertFailed
    case updateFailed
    case deleteFailed
    case queryFailed
    
    var errorDescription: String? {
        switch self {
        case .databaseNotInitialized:
            return "数据库未初始化"
        case .insertFailed:
            return "插入数据失败"
        case .updateFailed:
            return "更新数据失败"
        case .deleteFailed:
            return "删除数据失败"
        case .queryFailed:
            return "查询数据失败"
        }
    }
}

