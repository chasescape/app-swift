//
//  MostRecentSymbolProvider.swift
//  Hamster
//
//  Created by morse on 2023/5/30.
//

import Foundation
import BoardCoreKit

public class MostRecentSymbolProvider: FrequentSymbolProvider {
  public init(
    maxCount: Int = 30,
    defaults: UserDefaults = .hamster
  ) {
    self.maxCount = maxCount
    self.defaults = defaults
  }
  
  private let defaults: UserDefaults
  private let maxCount: Int
  public static let key = /* com.ihsiao.app.hamster.keyboard.mostRecentSymbolProvider.symbol */ "CVirBdzH5hzXhlFwRbnHQJo38nHSrtZt7dP6TwDRuT2Nc64apYYc0jHHHMr8i2lgTEP5HFKkxqjfQ1TT0FE2gA==".qr_decrypt()
  private static let common = [/* ， */ "Uqseek01xQ0Vw13PdNEq+A==".qr_decrypt(), /* 。 */ "YqMpb25zcr9ec539HsapLg==".qr_decrypt(), /* ？ */ "8xJfQNRfZ02uOA7XhdBBAw==".qr_decrypt(), /* ！ */ "yaC78PppPEpizw0m9+PWRg==".qr_decrypt()]
  
  var symbols: [Symbol] {
    symbolChars.map { Symbol(char: $0) }
  }
  
  var symbolChars: [String] {
    defaults.stringArray(forKey: Self.key) ?? Self.common
  }
  
  func registerSymbol(_ symbol: Symbol) {
    var symbols = self.symbols.filter { $0.char != symbol.char }
    symbols.insert(symbol, at: 0)
    let result = Array(symbols.prefix(maxCount))
    let chars = result.map { $0.char }
    defaults.set(chars, forKey: Self.key)
  }
  
  public func reset() {
    defaults.set(Self.common, forKey: Self.key)
  }
}
