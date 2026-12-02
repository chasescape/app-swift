//
//  log1.swift
//  VeryFriendBoard
//
//  Created by may on 2026/7/20.
//

import Foundation
import VeryFriendlyBoardBaseSDK
/// 全局打印日志封装 日志跟踪
func FFPrinter(_ payload: Any,
                filePath: String = #file,
                caller: String = #function,
               rowMarker: Int = #line) {
    #if DEBUG
    let leafFileName = (filePath as NSString).lastPathComponent
    let clockFormatter = DateFormatter()
    clockFormatter.dateFormat = /* HH:mm:ss.SSS */ "9w/5y8TLhK7wOEAMIgOjDA==".qr_decrypt()
    let traceStamp = clockFormatter.string(from: Date())
    print("[FFPrinter] \(traceStamp) [\(leafFileName):\(rowMarker)] \(caller) -> \(payload)")
    #endif
}
