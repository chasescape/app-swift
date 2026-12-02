//
//  File.swift
//
//
//  Created by morse on 2023/9/5.
//

import Foundation

/// 符号分类
enum SymbolCategory: String, CaseIterable, Codable, SymbolProvider, Identifiable, Hashable {
  // 常用符号
  case frequent
  
  // 英文符号
  case ascii
  
  // 中文符号
  case cn
  
  // 数学符号
  case math
  
  // 特殊符号
  case special
  
  // 单位
  case unit
  
  // 列表
  case list
  
  // 拼音
  case pinyin
  
  // 注音
  case bopomofo
  
  // 部首
  case radical
  
  // 希腊
  case grease
  
  // 俄语
  case rusa
  
  // 拉丁
  case lation
  
  // 韩文
  case korea
  
  // 音标
  case phonetic
  
  // 颜文字
//  case kaomoji
  
  // 假名
  case jp
  
  static var frequentSymbolProvider: FrequentSymbolProvider = MostRecentSymbolProvider()
}

extension SymbolCategory {
  static var all: [SymbolCategory] { allCases }
}

extension SymbolCategory {
  var id: String { rawValue }
  
  var string: String {
    switch self {
    case .frequent: return "常用"
    case .ascii: return "英文"
    case .cn: return "中文"
    case .math: return "数学"
    case .special: return "特殊"
    case .unit: return "单位"
    case .list: return "列表"
    case .pinyin: return "拼音"
    case .bopomofo: return "注音"
    case .radical: return "部首"
    case .grease: return "希腊"
    case .rusa: return "俄语"
    case .lation: return "拉丁"
    case .korea: return "韩文"
    case .phonetic: return "音标"
//    case .kaomoji: return "颜文字"
    case .jp: return "假名"
    }
  }
  
  var symbols: [Symbol] {
    symbolsString
      .compactMap { Symbol(char: String($0)) }
  }
  
  var symbolsString: [String] {
    switch self {
    case .frequent:
      return Self.frequentSymbolProvider.symbols.map { $0.char }
      
    // 英文符号
    case .ascii: return ",.?!:;/\\|*-+=^$`'\"^~@#%&()[]{}_¡£€¿¢฿♀♂".chars
      
    // 中文符号
    case .cn:
      return [/* ， */ "Uqseek01xQ0Vw13PdNEq+A==".qr_decrypt(), /* 。 */ "YqMpb25zcr9ec539HsapLg==".qr_decrypt(), /* ？ */ "8xJfQNRfZ02uOA7XhdBBAw==".qr_decrypt(), /* ！ */ "yaC78PppPEpizw0m9+PWRg==".qr_decrypt(), /* 、 */ "rGPgwAGN0aWJ/DbDba4zJQ==".qr_decrypt(), /* ： */ "WwGPt5PxDcfHh3MSR+nNPQ==".qr_decrypt(), /* ； */ "ty0v8Z8jJMvcjq6uTjWM9A==".qr_decrypt(), /* “ */ "/kRRaIB6bkit6CLWizGmJg==".qr_decrypt(), /* ” */ "VtIbqHCB4lGUStFLi/csrg==".qr_decrypt(), /* ‘ */ "N3YeWijXxMBBBAWIYXvntA==".qr_decrypt(), /* ’ */ "c2tM/uASu5HxpWXSYnw0Iw==".qr_decrypt(), /* ··· */ "EtbLCNzmB/mbFlj2nOKZdg==".qr_decrypt(), /* …… */ "uNpJpB78BvfkaUzmKwTP9w==".qr_decrypt(), /* - */ "mzDFA4AwSDUhqDl43wgoOg==".qr_decrypt(), /* —— */ "fMDWY+NWkUynHxadFLdBgg==".qr_decrypt(), /* （ */ "a52GdNhQ8q+xPaYxcmE4Fw==".qr_decrypt(), /*  ） */ "i7amyU1hlIx4B6evEt3ptw==".qr_decrypt(), /* 【 */ "LNsnznkH/B25xAzi1nC6Ig==".qr_decrypt(), /* 】 */ "f3jJrpGhhaBdAlDIImQv8w==".qr_decrypt(), /* 〖 */ "dkXJYjXkWnhIxLUHriCGMg==".qr_decrypt(), /* 〗 */ "cqUCiaXJdHTndL5cKYmTCg==".qr_decrypt(), /* 《 */ "DW6icFRlNqQnQyvzaStt2Q==".qr_decrypt(), /*  》 */ "klYwSrSaYsXr9/cvoYTtQA==".qr_decrypt(), /* ［ */ "MTbIAzu+i971BVtLjAwJ4Q==".qr_decrypt(), /* ］ */ "oBOmn4yzQccJe+KoYfxkXg==".qr_decrypt(), /* ' */ "enXOq2ocVsCXNWHlLNXqKg==".qr_decrypt(), /* ｛ */ "HYay0XNiTYvuKrwOq2bkFA==".qr_decrypt(), /* ｝ */ "V/myVJrrlJ5+e3W0lRz6+A==".qr_decrypt(), /* 「 */ "Kg8bBcQjF15ENCAzqcIhiw==".qr_decrypt(), /* 」 */ "Krw5t/gVF2UMm5q4djgRPw==".qr_decrypt(), /* 『 */ "JUYuqKSg28MVW1gN1JJD6g==".qr_decrypt(), /* 』 */ "r84b/1P7TnYESeN52uyt/A==".qr_decrypt(), /* 〈 */ "2qEF5vSsmCmN+hKLxc17aQ==".qr_decrypt(), /* 〉 */ "zoQSMVFle8KjilLsNHjTIA==".qr_decrypt(), /* ～ */ "nVp8tLaUF6fYTSYzmim6tg==".qr_decrypt(), /* · */ "rECu7ee4Ut3hexS0ZAu8Fg==".qr_decrypt(), /* ＃ */ "6W7lgERz/NEmwcfYvTmpFQ==".qr_decrypt(), /* ＊ */ "9gA1VyvkfJYeRX5AsO9FqA==".qr_decrypt(), /* | */ "rX4HcMSVikvBXAHq5h8E5A==".qr_decrypt(), /* ￥ */ "6cUhgU15usLhVNNjfvFH5g==".qr_decrypt(), /* & */ "c5YgDalgi52R3VHFNKWZRQ==".qr_decrypt(), /* ‖ */ "AbeW8KKf1xs5nAeFpsV79Q==".qr_decrypt(), /* 〈 */ "2qEF5vSsmCmN+hKLxc17aQ==".qr_decrypt(), /* 〉 */ "zoQSMVFle8KjilLsNHjTIA==".qr_decrypt(), /* « */ "dO+7ghmvbr/lohXmJjNgBw==".qr_decrypt(), /* » */ "nTwqZs2zpbCskKX2SoyYLw==".qr_decrypt()]
      
    case .math:
      return /* ≈＝≠≌<>≤≥≡()[]{}-+±×÷&∥%‰‱°′″∫∮∯∬∭∰∞∑∧∏∈∵∴⊥∝∨∪•√〒∝∽∈∩∧⊙⌒∥∟∣∂∆∞≌∉∪∨⊕⊿⊥∠∫∬∭ */ "DTCK4uvIOalZJ0oo6wexrWR+Id+Z42Gc8/el1BvVMYb8tY+BbDa/LYK2BSaafIpJQ30fNtvsLRNaUKnAyEsyKnxtd0+HZZAKse2RHCYWjfVbv8ZyR/fjReWpw15fx6AdqQOT9V3HQ7/8gcfc6zp7TVIlBNtNVubx/dO9QR3Z2t4DCvRnz7d677qYOWy2BT1XzL5X9W3O//gbgirw6x9JLttbqRPMtE2GqOsZ8iBF6FGvRyb3WNu27T6/wkXre2K5".qr_decrypt().chars + [/* ℃ */ "vmF6+HD+a+HSmsumE2Kk4A==".qr_decrypt(), /* ℉ */ "zZW4P0qQafHoc3vz0LX2wA==".qr_decrypt(), /* ㎎ */ "XNqPErRWp6KPSS/7IYBV2A==".qr_decrypt(), /* ㎏ */ "RJIB/ljGtFhT7tpLJ+Tw4Q==".qr_decrypt(), /* μm */ "ZiIYuhEr3T7rcuOY59Iacw==".qr_decrypt(), /* ㎜ */ "HfPpZfn5+9tgVhhZW67BQw==".qr_decrypt(), /* ㎝ */ "nb2MGJZsVY0I+VyF9U4ekw==".qr_decrypt(), /* ㎞ */ "dlky781spOYCSxBVBumKSg==".qr_decrypt(), /* ㎡ */ "7C5NnQFb514SOE3KHXIRVA==".qr_decrypt(), /* m³ */ "/KtOkBLms0+oMVBoGrecUw==".qr_decrypt(), /* ㏄ */ "rWL7pQgJbnRJ0CpoyMmyzA==".qr_decrypt(), /* ml */ "bYJf2Z7Kd+/W51EP2rn92Q==".qr_decrypt(), /* mol */ "CG+McZAwpZSDtAs3PR+f4A==".qr_decrypt(), /* ㏕ */ "7m1Dh1DF0pyK56DCCMnTFA==".qr_decrypt(), /* sin */ "CFwa3TkwSUgIAKJlU5cgEg==".qr_decrypt(), /* cos */ "XuWsX6GPptMHVzLzfOJP1w==".qr_decrypt(), /* tan */ "MV7ESeCosEbd3MGY0OfgfQ==".qr_decrypt(), /* cot */ "i73d0KYbIggBCcNhQ9EaqA==".qr_decrypt(), /* lim */ "Srmpsyx0Db1uxOon3DDPxg==".qr_decrypt()]
      
    // 特殊符号
    case .special:
      return /* △▽○◇□☆▲▼●◆■★▷◁▶◀♻♲†⚝✡⚹✦✸✹�×⌫☑☒✅❎✔✘✓✗☼☽♀☻◐㏂☀☾♂☹◑㏘☜☝☞☚☟☛▪•‥…∷※♩♪♫♬§°♭♯♮‖¶№◎¤۞℗®©卍卐℡™㏇Φ↖↑↗◤㊤◥←↔→㊧㊥㊨↙↓↘◣㊦◢⇄⇅⇆⇤↩⇥❏❐◲〼▢▣⇦⇧⇨⇩⇪↶▸◂▴▾✁↷✍⏍ϟ📝✎✆☱☰☴⚿⛮⚙☲☯☵⛶☩☐☳☷☶💬🗨⟲ღ✈☂🎤🌐🔍 */ "48BpRmGpN6I2C3slOan3PksJeJCLFck8PIC/YwOksAh/VDVLNEG9qbYKfxv0aAZBL6RHeVxo2sFIvNBNxl4ayKV6OrYHJpTnDiyn6xdAK9ZLX8bRLR2gNyA9YQEGKdzdjmrUkpcsD6bnfmsvxCS4j27Z1ncOFKVtADhH/wYaTK1ldLa209x2Sdpy/m2NVRevCDc0cGEWSNCzcmzyGG6CHRKppS0MmimBVfAVr8wRJHKzy9OIksIvA63T1x7Rj3IctCk4hJOC1owrSY5vZcICiuMFiWvb/DY44B4fLNghcfm8P3aM9TU6OCuplhUORNNeaXUXwysZWvRriWguNz5KrBNN6cwLyhd31nlkvphzVVxkMOW5aiIt+IjpHo8Ud9T4FpHXZ5DPzhrx285cVIKoAGpEDvPX9130ApMQRlKcAOe3162TOiOnMw2x4jcOwx9hWg155A/SliiOpkuV9FIvLBU1iKDjnb+AVvsDhuIHFVg2rLUksC6hhqKp55sukf1gozHSyl//Irdpd8dBkbdpyBAz0Src36QkvFVOEbAKLM6Ct57JDUNfg/ZlasZ6bEa14fFkMcOGPuIlLaNJyDU5dK+AbP6225312r1J0ijKvJhec4OJ3gjWvoKybVwJTCOD".qr_decrypt().chars
      
    // 单位
    case .unit:
      return /* ℃¥$€฿￡㎡m³℉￥£￠₠¹²³⁴⁵ⁿ⁶⁷⁸⁹⁰ˣ⁺⁻⁼⁽⁾½⅓¼⅔¾₁₂₃₄₅ₙ₆₇₈₉₀ₓ₊₋₌₍₎℅ */ "+hNzwI9jaBUTFAGKcZkRalphThSl/Ace7lw5j8e7Hm9ZghTiTGym2Yzfuj6u1gXwheW3PGUzKcETnQ/NeYQ3gsYGYvImTNbQKUb4BSchZf8qd3lc9nuBwUyYQYbrtr9DLnUbgUpmn+DMrpLDNzxuheREIDIWw7nT7wxa770cKKjojJyyrHa0YCbvRu/XX6nU8BVLFtRYC9tsBArRre8qgw==".qr_decrypt().chars
      
    // 列表
    case .list:
      return /* ①②③④⑤⑥⑦⑧⑨⑩⒈⒉⒊⒋⒌⒍⒎⒏⒐⒑⒒⒓⒔⒕⒖⒗⒘⒙⒚⒛⑴⑵⑶⑷⑸⑹⑺⑻⑼⑽⑾⑿⒀⒁⒂⒃⒄⒅⒆⒇㈠㈡㈢㈣㈤㈥㈦㈧㈨㈩➊➋➌➍➎➏➐➑➒➓㊀㊁㊂㊃㊄㊅㊆㊇㊈㊉ⅰⅱⅲⅳⅴⅵⅶⅷⅸⅹⅠⅡⅢⅣⅤⅥⅦⅧⅨⅩ */ "d16m3UF1jPnlDG4z1ksCtsnfnSGNp6uZi4aFEv5zhP1LXNlYLs4ZuCkZ5fMaeplDp/ZVUDUfmUZLDumn2DW3xIJnodEcc59A8rFrpjtRZE8UPZVneP43hIAS1UabAy9sSu1mOFYxwz0wtLumQhPrSekg98+uJKTU3mq7f+2o5fNr2ZQ6GcbUmtbeqat6R0Nd/PbaT7CHgZfyksje5/kyu/akJlzz2CjLeW9U8S79hn9XbuTVDXyaiKAcXR7srkbtgbnpG1JKgPd9pifKBcJgLus8rPeiyIeov8DNGWTd8zqms2z0X573W4gnlpuhpkdMwIAV2jGX5vBXbt0+7es4f+URrdsQxNa9B2n5tUWzB9CggqoKzxGvwdh/3U+wBZanSHJq4fbnmfEvji/xYtA/9w==".qr_decrypt()
        .chars
      
    // 拼音
    case .pinyin:
      return /* āáǎàōóǒòēéěèīíǐìūúǔùǖǘǚǜüńň */ "/xpcbMUj95Lf02pECM54WMnPE1ewxLERlyP6XahYWMb1Cr/vCZl2ZQ5ic5EZslDMVE+K9Tbf3DHEAv+JWfGHzw==".qr_decrypt().chars
      
    // 注音
    case .bopomofo:
      return /* ㄚㄛㄜㄧㄨㄩㄝㄞㄟㄠㄡㄢㄣㄤㄥㄦㄅㄆㄇㄈㄉㄊㄋㄌㄍㄎㄏㄐㄑㄒㄓㄔㄕㄖㄗㄘㄙ */ "jXiVClkJqBBlan98iOuRfW8NaYM/nmsjZyXn6XsdjXttuC+xprWLq/X/QhtEmQ+ZtAhX2UbRDqK75/9lsMPDJuzlsQPR7emtEyJZy55Gq+k5EtZlGtbNpnfEuCofbvAPWzuP2tTRFegg96/tTMcn8g==".qr_decrypt()
        .chars
      
    // 部首
    case .radical:
      return /* 丨亅丿乛一乙乚丶八勹匕冫卜厂刀刂儿二匚阝丷几卩冂力冖凵人亻入十厶亠匸讠廴又艹屮彳巛川辶寸大飞干工弓廾广己彐彑巾口马门宀女犭山彡尸饣士扌氵纟巳土囗兀夕小忄幺弋尢夂子贝比灬长车歹斗厄方风父戈卝户火旡见斤耂毛木肀牛牜爿片攴攵气欠犬日氏礻手殳水瓦尣王韦文毋心牙爻曰月爫支止爪白癶歺甘瓜禾钅立龙矛皿母目疒鸟皮生石矢示罒田玄穴疋业衤用玉耒艸臣虫而耳缶艮虍臼米齐肉色舌覀页先行血羊聿至舟衣竹自羽糸糹貝采镸車辰赤辵豆谷見角克里卤麦身豕辛言邑酉豸走足青靑雨齿長非阜金釒隶門靣飠鱼隹風革骨鬼韭面首韋香頁音髟鬯鬥高鬲馬黄鹵鹿麻麥鳥魚鼎黑黽黍黹鼓鼠鼻齊齒龍龠 */ "Pb27eljYNJX1fMDfx5pPpXRExz8805LYxrGe3zpTneCd5zDa8anr8a7Dcbzst98PBWBfQ5njbGnokTvc0aGhnzJt3g5yjovho5TJKMrEvC7MrLG7LAC4lR6Ky0x6mYgJ7Y9Inms3KXCvU80SdOKQEdmA7trhAicHK54t7V3hYpsgnRcwsj99NYpa9n5MlaBXr4HQmS3FD1Emk88s1mFPdqwxnflSQ/F+ARFS5mR1uC3OJwAKU4Z0c0H4ffF+6nh15y09EgUttT2QUZQ7Cb9Al0qJf4Oyc5ewAnvvq4Jy/fagfR5jrcdXiVbwP1YHD0YtTzwOSHrCnJcNsbS9OIzAiWf39po6l7ffzJY1GaBaET9uZ61hbCEl0l7tcsebWnfqcC3x2i2x55jAqacG7ouauj28GGoRP7h7nQGdxSZj2zAeOSnbizkRBprUDHYd+gWRdvO+2NbivT4Y1kg9gkUmOHBSrwQg4r2Ik6N1EP1EmcVCQ67Qgw6WnX1TBAZ4g6nrDThRWulPkDyfHQT6T0m35MZBPjJusNGYnM6227TYVUc6XcRxW0PYN5OW0r553waDGm4c+qalu69DmSyQLbDkqOEukP4EXJqcZuYvlA7bEu/ASXdXfP+U7KACdCWncb/CMsyF7/ScPUxs+VA9dUpZFGUq4urfQSRTfiH/HJtpvlJWwgQVBxhwE6n+N8r13kP5xo8qdhpQMjhSPLxwhjQYQBvTC5IQ0kCykXErDcVyU9MYCSzbulLjJ2FsxRE/LWHFWRZ3EVQAcs4k0DbwoJiNLLQOJHM+GyomhlPfgLu9MX41fnhNj6XewRZE9qLKDQjIhg8FfwgXg29KvYhJovQMezKXxG5Td1dGPebCBcIrIE/5EQSn8wTk1qO99EavEq3MUQn+wLC+/KDnEV20FSuradAs0IRsZjsqxWocv4liAg6hKO2NGWEJ7uCmut7OsNAcBhW/epleM+M3dahmg1pHAG6W6Qy/VsixNSI6PkMFk43eqzaPD/mso0rTzjXS9Oej8CxhzvPC1qEUoT61leGsWwAEB6/uiJtrIr9Meo82j+MUljKbE4fNVYo8DUHcK61o".qr_decrypt()
        .chars
      
    // 希腊
    case .grease: return "ΑΒΓΔΕΖΗΘΙΚΛΜΝΞΟΠΡΣΤΥΦΧΨΩαβγδεζηθικλμνξοπρστυφχψω"
      .chars
      
    // 俄语
    case .rusa: return "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯабвгдеёжзийклмнопрстуфхцчшщъыьэюя"
      .chars
      
    // 拉丁
    case .lation: return "ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖØÙÚÛÜÝÞŠŸŒàáâãäåæçèéêëìíîïðñòóõôöøùúûüýþšÿœ"
      .chars
      
    // 韩文
    case .korea: return "dㅏㅑㅓㅕㅗㅛㅜㅠㅡㅣㅐㅒㅔㅖㅘㅙㅚㅝㅞㅟㅢㄱㄴㄷㄹㅁㅂㅅㅇㅈㅊㅋㅌㅍㅎㄲㄸㅚㅆㅉ㉠㉡㉢㉣㉤㉥㉦㉧㉨㉩㉪㉫㉬㉭㉮㉯㉰㉱㉲㉳㉴㉵㉶㉷㉸㉹㉺㉻㈀㈁㈂㈃㈄㈅㈆㈇㈈㈉㈊㈋㈌㈍㈎㈏㈐㈑㈒㈓㈔㈕㈖㈗㈘㈙㈚㈛"
      .chars
      
    // 音标
    case .phonetic:
      return [/* a: */ "2rg+DyQaOkL4NhZ+v8zN7w==".qr_decrypt(), /* ɔ: */ "WHKA2WWygin9/YZ0lmh8Ig==".qr_decrypt(), /* ɜː */ "A784RVuTBUSvDlss854jGA==".qr_decrypt(), /* i: */ "L+6cav6bbFo20EiBjnAxaw==".qr_decrypt(), /* u: */ "BqaCbDAwBcFmHReA7xrgsw==".qr_decrypt(), /* ʌ */ "UMslpOmFbu0fIeqVwp6cEQ==".qr_decrypt(), /* ɒ */ "F5pw0AUJE3WwWVFXcR0gjQ==".qr_decrypt(), /* ə */ "sf60mIBXxzJ1SzGepm2y2A==".qr_decrypt(), /* ɪ */ "76BRHyz1FbmjEl2pQdaUWA==".qr_decrypt(), /* ʊ */ "ER7aj6lO77oKymqFsNXDYA==".qr_decrypt(), /* e */ "FpUnRI9MBljKnNaXZe6RLQ==".qr_decrypt(), /* æ */ "6CEzIlu1EjIkRsYZXcHYew==".qr_decrypt(), /* eɪ */ "wOHUSyPfyVfU0zrK3/CYzA==".qr_decrypt(), /* aɪ */ "154Bq2W78rYceczONZXyeA==".qr_decrypt(), /* ɔɪ */ "inWioziQQ1Tn+XHs0G63ww==".qr_decrypt(), /* ɪə */ "SapNRjeax9aSO8w6Ha0K7Q==".qr_decrypt(), /* eə */ "wNEeLx7VLyNXzEV88KkfLg==".qr_decrypt(), /* ʊə */ "Q0SKgIYtNI+wVwTnoSezmQ==".qr_decrypt(), /* əʊ */ "QIREHF88Nsjc0uVJ0kDmzQ==".qr_decrypt(), /* aʊ */ "d9D0xbBcri2qLJqIzJv22A==".qr_decrypt(), /* p */ "d+zwyrPhm8Nkb6FkIyXG8g==".qr_decrypt(), /* t */ "7A/R+LamW2Dw4s9hmP5k8w==".qr_decrypt(), /* k */ "FI+3dkRznXdjMIdIwaUppA==".qr_decrypt(), /* f */ "ea/CMEP/Deyk1GzM0V8KDw==".qr_decrypt(), /* θ */ "J0YZq+td+zXzVyfI62n5UA==".qr_decrypt(), /* s */ "lHCqydYvGnBXhGe5RJJuxw==".qr_decrypt(), /* b */ "K7koMhZSIy4hSw3bUDA/jw==".qr_decrypt(), /* d */ "EJ29jqnBgUlB0Z7hvkdQ8w==".qr_decrypt(), /* g */ "/3Z+K1wCa6q4buq072gADw==".qr_decrypt(), /* v */ "GDqicb0GRom8B/mO2P2Wjg==".qr_decrypt(), /* ð */ "/SVQqW7RVoNZNNxk1SFkuA==".qr_decrypt(), /* z */ "0hOYIH4wOZbLz3WWMCvNBQ==".qr_decrypt(), /* ʃ */ "QODr6v5Vo2OwMhvTE3X6lA==".qr_decrypt(), /* h */ "DWkJxBU3Y/TyfTZMKQOK7w==".qr_decrypt(), /* ts */ "PSolXW93m7PnoxaxCTNrvw==".qr_decrypt(), /* tʃ */ "soXQXoJ+HHcreq9MRn25Ng==".qr_decrypt(), /* j */ "rOsAGn4avbrHOzLVh50elQ==".qr_decrypt(), /* tr */ "4eqZtht1kjozt5gyJ9hP8Q==".qr_decrypt(), /* ʒ */ "8WQw/Y4f+DAyUyAK2P24RQ==".qr_decrypt(), /* r */ "+1xO8PDzd3WVElwQharSQA==".qr_decrypt(), /* dz */ "VJAhkwBS73Vbqkcl5JGQbA==".qr_decrypt(), /* dʒ */ "KfveJDtDGwE6hpgfz4K4xw==".qr_decrypt(), /* dr */ "QlMtkIqQYj33fEzbgLObVw==".qr_decrypt(), /* w */ "Dm9FzfGWq1JveLCXnC0WNw==".qr_decrypt(), /* m */ "AmqZXjIi+AWi3ixVpD7F/A==".qr_decrypt(), /* n */ "17XFHo73xMaEl3xtLUWYxA==".qr_decrypt(), /* ŋ */ "klFzpquK28f18QTs8pll8Q==".qr_decrypt(), /* l */ "kqaJ7TnjryJX3LZguSW30Q==".qr_decrypt()]
      
    // 颜文字
    // 来源：https://home.gamer.com.tw/creationDetail.php?sn=3123042
//    case .kaomoji:
//      return ["(*ﾟ∀ﾟ*)", "(శωశ)", "(*´∀`)~♥", "σ`∀´)σ", "(〃∀〃)", "(^_っ^)", "(｡◕∀◕｡)", "ヽ(✿ﾟ▽ﾟ)ノ", "ε٩(๑> ₃ <)۶з", "(σ′▽‵)′▽‵)σ", "σ ﾟ∀ ﾟ) ﾟ∀ﾟ)σ", "｡:.ﾟヽ(*´∀`)ﾉﾟ.:｡", "(✪ω✪)", "(∂ω∂)", "─=≡Σ((( つ•̀ω•́)つ", "(๑´ڡ`๑)", "(´▽`ʃ♡ƪ)", "(❛◡❛✿)", "(灬ºωº灬)", "(￣▽￣)/", "╰(*°▽°*)╯   ", "(๑•̀ㅂ•́)و✧", "( ^ω^)", "٩(｡・ω・｡)و", "( ～'ω')～", "(๑ơ ₃ ơ)♥", "(ﾉ◕ヮ◕)ﾉ*:･ﾟ✧", "o(☆Ф∇Ф☆)o", "(￫ܫ￩)", "(♥д♥)", "✧◝(⁰▿⁰)◜✧", "(ᗒᗨᗕ)/", "(=´ω`=)", "(｢･ω･)｢", "(*´д`)", "Σ>―(〃°ω°〃)♡→", "(▰˘◡˘▰)", "ヾ(´ε`ヾ)", "(っ●ω●)っ", "◥(ฅº￦ºฅ)◤", "ヽ( ° ▽°)ノ", "(　ﾟ∀ﾟ) ﾉ♡", "✧*｡٩(ˊᗜˋ*)و✧*｡", "⁽⁽◟(∗ ˊωˋ ∗)◞ ⁾⁾", "ヾ(´︶`*)ﾉ♬", "ヾ(*´∀ ˋ*)ﾉ", "(๑•̀ω•́)ノ", "ヾ (o ° ω ° O ) ノ゙  ", "╮(╯_╰)╭", "(๑•́ ₃ •̀๑)", "(´･_･`)", "(ㆆᴗㆆ)", "┐(´д`)┌", "( ˘･з･)", "( ´•︵•` )", "(｡ŏ_ŏ)", "(◞‸◟)", "( ˘•ω•˘ )", "(눈‸눈)", "(´･ω･`)", "(*´艸`*)", "(〃∀〃)", "(つд⊂)", "(๑´ㅂ`๑)", "ε٩(๑> ₃ <)۶з", "(๑´ڡ`๑)", "(灬ºωº灬)", "(๑• . •๑)", "(๑ơ ₃ ơ)♥", "(●｀ 艸´)", ",,Ծ‸Ծ,,", "(〃ﾟдﾟ〃)", "(๑´ㅁ`)", "(๑¯∀¯๑)", "(〃´∀｀)", "(⋟﹏⋞)", "(ノдT)", "(;´༎ຶД༎ຶ`)", "：ﾟ(｡ﾉω＼｡)ﾟ･｡", "(TдT)", "(☍﹏⁰)", "(╥﹏╥)", "｡ﾟ(ﾟ´ω`ﾟ)ﾟ｡", "இдஇ", "｡ﾟヽ(ﾟ´Д`)ﾉﾟ｡", "。･ﾟ･(つд`ﾟ)･ﾟ･", "・゜・(PД`q｡)・゜・", "(ﾟд⊙)", "(‘⊙д-)", "Σ(*ﾟдﾟﾉ)ﾉ", "(((ﾟДﾟ;)))", "(((ﾟдﾟ)))", "(☉д⊙)", "(|||ﾟдﾟ)", "(´⊙ω⊙`)", "ฅ(๑*д*๑)ฅ!!", "(゜ロ゜)", "(✘﹏✘ა)", "(✘Д✘๑ )", "(╬☉д⊙)", "(／‵Д′)／~ ╧╧", "(╯‵□′)╯︵┴─┴", "(◓Д◒)✄╰⋃╯", "(ﾒﾟДﾟ)ﾒ", "(`へ´≠)", "(#ﾟ⊿`)凸", "(╬▼дﾟ)", "(ᗒᗣᗕ)՞", "( ิ◕㉨◕ ิ)", "(❍ᴥ❍ʋ)", "(◕ܫ◕)", "(ΦωΦ)", "ก็ʕ•͡ᴥ•ʔ ก้", "(=´ω`=)", "(⁰⊖⁰)", "(=´ᴥ`)", "ฅ●ω●ฅ", "(っ^_^)っ", "（¯﹃¯）", "m(__)m", "( ͡ ͡° ͜ ʖ ͡ ͡°)", "( ° ͜ʖ͡°)╭∩╮", "(⌐▀͡ ̯ʖ▀)"]
      
    // 假名
    case .jp:
      return /* あいうえおかがきぎくぐけげこごさざしじすずせぜそぞただちぢつづてでとどなにぬねのはばぱひびぴふぶぷへべぺほぼぽまみむめもゃやゅゆょよらりるれろわをんアィイウェエオカガキギクグケゲコゴサザシジスズセゼソゾタダチヂツヅテデトドナニヌネノハバパヒビピフブプヘベペホボポマミムメモャヤュユョヨラリルレロワヲン */ "YU7CTwUypPwI3FQxn4JRUWd/SgpDnv4WOgK9u/Pe0o1b0u+TqVavXHq1+r+eqRZYC/q4tYzMq5PbQQPkC2ZBr+BcVbjLzSjRrf+EV5NYLz9ptRokzN7IddUBN8qfCuhCSmDWuzB/oBh5lCbzp2TM95SPVswG5qvsMfgpPxPLqaO+2CDtCT32HZ2y+DGg3HePZrv1DVAgQISGV4CeHSG05PeW5iWZjMfATDAKCEdNqqNgdBMS0fSx5h10SGXu3E8Ni3/8I1GJPg6Szu1DBKjGxjMFn+5+MavYpRuFVwzPy1Uiz1QZg0xKGmYZcf7LK5fz8/aIzMq5gYQqcigtRxu9yDhO7b0bsZNnklx2LZB87dTNkWbh5gzChJckyxS57J8k94imu+pBnTaN0cWddGbkA3eZIaNe8zdLzc6A5fq9VLeyomdNnLwiP5sT81JOftCq7lRIUdVMFU6KX6FRwQHd2FG4pF/nHMBX5Qgm1i+xcInAqz2iAC20m1b3Ysm6kFWadk1dNJSZX0nEnd/shsT/0gHE30o4FvGSNofDGXTa2vdcmzmN7ifVMv0rr55SiqwGtwQ36Hi2j3Ps5iy2fGilKlyR0XVtTHXPoHYIr8T4ALM=".qr_decrypt()
        .chars
    }
  }
}
