//
//  VideoManager.swift
//  ThirdLandscapeMap
//
//  Created by Auto on 1/9/26.
//

import Foundation
import Alamofire
import CryptoSwift

/// 视频下载管理器
/// 负责视频的下载和缓存管理
class VideoManager {
    
    // MARK: - Properties
    
    /// 单例
    static let shared = VideoManager()
    
    /// 缓存目录路径
    private var cacheDirectory: URL {
        let cacheDir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        let videoCacheDir = cacheDir.appendingPathComponent("VideoCache", isDirectory: true)
        
        // 确保目录存在
        if !FileManager.default.fileExists(atPath: videoCacheDir.path) {
            try? FileManager.default.createDirectory(at: videoCacheDir, withIntermediateDirectories: true)
        }
        
        return videoCacheDir
    }
    
    /// 正在进行的下载任务
    private var activeDownloads: [String: DownloadRequest] = [:]
    
    /// 下载完成回调字典
    private var downloadCompletions: [String: [(Result<String, Error>) -> Void]] = [:]
    
    /// 下载进度回调字典
    private var downloadProgressHandlers: [String: [(Double) -> Void]] = [:]
    
    /// 同步队列
    private let queue = DispatchQueue(label: "com.thirdlandscapemap.videodownload", attributes: .concurrent)
    
    // MARK: - Initialization
    
    private init() {
        // 确保缓存目录存在
        _ = cacheDirectory
    }
    
    // MARK: - Public Methods
    
    /// 获取视频本地缓存路径
    /// - Parameter urlString: 视频 URL 字符串
    /// - Returns: 本地文件路径 URL 字符串，如果不存在则返回 nil
    func getCachedVideoURLString(for urlString: String) -> String? {
        guard let fileName = getFileName(for: urlString) else {
            return nil
        }
        
        let fileURL = cacheDirectory.appendingPathComponent(fileName)
        
        if FileManager.default.fileExists(atPath: fileURL.path) {
            return fileURL.path
        }
        
        return nil
    }
    
    /// 检查视频是否已缓存
    /// - Parameter urlString: 视频 URL 字符串
    /// - Returns: 是否已缓存
    func isVideoCached(for urlString: String) -> Bool {
        return getCachedVideoURLString(for: urlString) != nil
    }
    
    /// 下载视频
    /// - Parameters:
    ///   - urlString: 视频 URL 字符串
    ///   - progressHandler: 进度回调（可选）
    ///   - completion: 完成回调，返回本地文件路径 URL 字符串或错误
    /// - Returns: 如果视频已缓存，立即返回本地路径；否则开始下载
    @discardableResult
    func downloadVideo(urlString: String,
                      progressHandler: ((Double) -> Void)? = nil,
                      completion: @escaping (Result<String, Error>) -> Void) -> String? {
        
        // 检查是否已缓存
        if let cachedPath = getCachedVideoURLString(for: urlString) {
            completion(.success(cachedPath))
            return cachedPath
        }
        
        // 检查 URL 是否有效
        guard let url = URL(string: urlString) else {
            completion(.failure(VideoDownloadError.invalidURL))
            return nil
        }
        
        // 获取文件名
        guard let fileName = getFileName(for: urlString) else {
            completion(.failure(VideoDownloadError.invalidURL))
            return nil
        }
        
        let destinationURL = cacheDirectory.appendingPathComponent(fileName)
        
        // 检查是否正在下载
        queue.async(flags: .barrier) {
            if let existingRequest = self.activeDownloads[urlString] {
                // 如果正在下载，添加回调到现有任务
                if var completions = self.downloadCompletions[urlString] {
                    completions.append(completion)
                    self.downloadCompletions[urlString] = completions
                } else {
                    self.downloadCompletions[urlString] = [completion]
                }
                
                if let progressHandler = progressHandler {
                    if var handlers = self.downloadProgressHandlers[urlString] {
                        handlers.append(progressHandler)
                        self.downloadProgressHandlers[urlString] = handlers
                    } else {
                        self.downloadProgressHandlers[urlString] = [progressHandler]
                    }
                }
                
                return
            }
            
            // 保存回调
            self.downloadCompletions[urlString] = [completion]
            if let progressHandler = progressHandler {
                self.downloadProgressHandlers[urlString] = [progressHandler]
            }
            
            // 创建下载目标
            let destination: DownloadRequest.Destination = { _, _ in
                return (destinationURL, [.removePreviousFile, .createIntermediateDirectories])
            }
            
            // 开始下载
            let downloadRequest = AF.download(url, to: destination)
                .downloadProgress { progress in
                    let progressValue = progress.fractionCompleted
                    DispatchQueue.main.async {
                        self.queue.async {
                            if let handlers = self.downloadProgressHandlers[urlString] {
                                handlers.forEach { $0(progressValue) }
                            }
                        }
                    }
                }
                .response { response in
                    self.queue.async(flags: .barrier) {
                        // 移除下载任务
                        self.activeDownloads.removeValue(forKey: urlString)
                        self.downloadProgressHandlers.removeValue(forKey: urlString)
                        
                        // 处理结果
                        let result: Result<String, Error>
                        switch response.result {
                        case .success(let fileURL):
                            if let fileURL = fileURL, FileManager.default.fileExists(atPath: fileURL.path) {
                                result = .success(fileURL.path)
                            } else {
                                result = .failure(VideoDownloadError.downloadFailed)
                            }
                        case .failure(let error):
                            result = .failure(error)
                        }
                        
                        // 调用所有回调
                        if let completions = self.downloadCompletions[urlString] {
                            DispatchQueue.main.async {
                                completions.forEach { $0(result) }
                            }
                            self.downloadCompletions.removeValue(forKey: urlString)
                        }
                    }
                }
            
            // 保存下载任务
            self.activeDownloads[urlString] = downloadRequest
        }
        
        return nil
    }
    
    /// 取消下载
    /// - Parameter urlString: 视频 URL 字符串
    func cancelDownload(urlString: String) {
        queue.async(flags: .barrier) {
            if let request = self.activeDownloads[urlString] {
                request.cancel()
                self.activeDownloads.removeValue(forKey: urlString)
                self.downloadCompletions.removeValue(forKey: urlString)
                self.downloadProgressHandlers.removeValue(forKey: urlString)
            }
        }
    }
    
    /// 删除缓存的视频
    /// - Parameter urlString: 视频 URL 字符串
    /// - Returns: 是否删除成功
    @discardableResult
    func deleteCachedVideo(for urlString: String) -> Bool {
        guard let fileName = getFileName(for: urlString) else {
            return false
        }
        
        let fileURL = cacheDirectory.appendingPathComponent(fileName)
        
        do {
            if FileManager.default.fileExists(atPath: fileURL.path) {
                try FileManager.default.removeItem(at: fileURL)
                return true
            }
        } catch {
            return false
        }
        
        return false
    }
    
    /// 清空所有缓存
    /// - Returns: 是否清空成功
    @discardableResult
    func clearAllCache() -> Bool {
        do {
            let contents = try FileManager.default.contentsOfDirectory(at: cacheDirectory, includingPropertiesForKeys: nil)
            for fileURL in contents {
                try FileManager.default.removeItem(at: fileURL)
            }
            return true
        } catch {
            return false
        }
    }
    
    /// 获取缓存大小（字节）
    /// - Returns: 缓存大小
    func getCacheSize() -> Int64 {
        var totalSize: Int64 = 0
        
        guard let contents = try? FileManager.default.contentsOfDirectory(at: cacheDirectory, includingPropertiesForKeys: [.fileSizeKey]) else {
            return 0
        }
        
        for fileURL in contents {
            if let attributes = try? fileURL.resourceValues(forKeys: [.fileSizeKey]),
               let fileSize = attributes.fileSize {
                totalSize += Int64(fileSize)
            }
        }
        
        return totalSize
    }
    
    /// 获取缓存文件数量
    /// - Returns: 文件数量
    func getCacheFileCount() -> Int {
        guard let contents = try? FileManager.default.contentsOfDirectory(at: cacheDirectory, includingPropertiesForKeys: nil) else {
            return 0
        }
        return contents.count
    }
    
    // MARK: - Private Methods
    
    /// 获取文件名（使用 URLString 的 MD5）
    /// - Parameter urlString: URL 字符串
    /// - Returns: 文件名（包含扩展名）
    private func getFileName(for urlString: String) -> String? {
        // 计算 MD5（使用 CryptoSwift）
        let md5String = urlString.md5()
        
        // 尝试从 URL 获取文件扩展名
        var fileExtension = "mp4" // 默认扩展名
        if let url = URL(string: urlString),
           !url.pathExtension.isEmpty {
            fileExtension = url.pathExtension
        }
        
        return "\(md5String).\(fileExtension)"
    }
}

// MARK: - VideoDownloadError

/// 视频下载错误
enum VideoDownloadError: LocalizedError {
    case invalidURL
    case downloadFailed
    case fileNotFound
    case cacheError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "无效的视频 URL"
        case .downloadFailed:
            return "视频下载失败"
        case .fileNotFound:
            return "视频文件不存在"
        case .cacheError:
            return "缓存操作失败"
        }
    }
}

// MARK: - Convenience Extension

extension VideoManager {
    
    /// 便捷方法：下载视频（异步）
    /// - Parameters:
    ///   - urlString: 视频 URL 字符串
    ///   - progressHandler: 进度回调
    /// - Returns: 本地文件路径 URL 字符串
    func downloadVideo(urlString: String, progressHandler: ((Double) -> Void)? = nil) async throws -> String {
        return try await withCheckedThrowingContinuation { continuation in
            downloadVideo(urlString: urlString, progressHandler: progressHandler) { result in
                switch result {
                case .success(let path):
                    continuation.resume(returning: path)
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    /// 便捷方法：获取或下载视频
    /// - Parameter urlString: 视频 URL 字符串
    /// - Returns: 本地文件路径 URL 字符串
    func getOrDownloadVideo(urlString: String) async throws -> String {
        // 先检查缓存
        if let cachedPath = getCachedVideoURLString(for: urlString) {
            return cachedPath
        }
        
        // 下载视频
        return try await downloadVideo(urlString: urlString)
    }
}

