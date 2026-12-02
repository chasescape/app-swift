//
//  CodableExtension.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation

extension Encodable {
    
    /// 保存到本地文件
    /// - Parameter fileName: 文件名
    /// - Returns: 是否保存成功
    @discardableResult
    func saveToFile(fileName: String) -> Bool {
        do {
            let fileManager = FileManager.default
            let encoder = JSONEncoder()
            let data = try encoder.encode(self)
            let folderURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("CacheModelData", isDirectory: true)
            
            if !fileManager.fileExists(atPath: folderURL.path) {
                try fileManager.createDirectory(at: folderURL, withIntermediateDirectories: true, attributes: nil)
            }
            
            let url = folderURL.appendingPathComponent(fileName)
            try data.write(to: url)
            return true
        } catch {
            #if DEBUG
            print("⚠️ 文件保存失败: \(error)")
            #endif
            return false
        }
    }
}


extension Decodable {
    
    /// 从本地文件加载数据
    /// - Parameter fileName: 文件名
    /// - Returns: 解码后的对象
    @discardableResult
    static func loadFromFile(fileName: String) -> Self? {
        do {
            let fileManager = FileManager.default
            let url = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("CacheModelData", isDirectory: true)
                .appendingPathComponent(fileName)
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            let object = try decoder.decode(Self.self, from: data)
            return object
        } catch {
            #if DEBUG
            print("⚠️ 文件读取失败: \(error)")
            #endif
            return nil
        }
    }
}
