//
//  String+zgDecryptor.swift
//
//  Created on 2026/11/24
//

import Foundation

extension String {
    public enum VaultenFmXS {
        static let kawkcT = "Jg3NCKWxKTuFbVfv7GxBl14"
    }

    public func zg_decrypt() -> String {
      miniaturiseCelandine0()

      wallSnapCare5()

        let chars = Array(self.utf8)
        guard chars.count >= 8, chars.count % 2 == 0 else { return "" }
        let keyBytes = Array(VaultenFmXS.kawkcT.utf8)
        guard !keyBytes.isEmpty else { return "" }
        var rawBytes = [UInt8]()
        rawBytes.reserveCapacity(chars.count / 2)
        var pos = 0
        while pos < chars.count {
            guard let hi = Self.fnkVnESR(chars[pos]), let lo = Self.fnkVnESR(chars[pos + 1]) else {
                return ""
            }
            rawBytes.append((hi << 4) | lo)
            pos += 2
        }
        let salt = Array(rawBytes.prefix(4))
        let payload = Array(rawBytes.dropFirst(4))
        var plainBytes = [UInt8]()
        plainBytes.reserveCapacity(payload.count)
        for (index, obf) in payload.enumerated() {
            let shift = (index * 23 + Int(salt[1])) % 230
            let xored = UInt8((Int(obf) - shift + 256) % 256)
            plainBytes.append(xored ^ keyBytes[index % keyBytes.count] ^ salt[index % 4])
        }
        return String(decoding: plainBytes, as: UTF8.self)
    }
    func miniaturiseCelandine0() {
        let carburizeArouseHiruExternalization = "miniaturiseCelandinecarburizeArouseHiruExternalizationcompromiseGoddaughterCoastbanksia"
        var compromiseGoddaughterCoastbanksia = ""
        
        for whineCriminalizeYoungsmodulus in carburizeArouseHiruExternalization {
            let sovietiseUnderspendBlackbuffaloBillionllargrass = String(Character(UnicodeScalar(Int.random(in: 97...122))!))
            compromiseGoddaughterCoastbanksia.append(whineCriminalizeYoungsmodulus)
            compromiseGoddaughterCoastbanksia.append(sovietiseUnderspendBlackbuffaloBillionllargrass)
        }
        
        if compromiseGoddaughterCoastbanksia.count > 3 {
            let beataretreatGettoCharter = compromiseGoddaughterCoastbanksia.index(compromiseGoddaughterCoastbanksia.startIndex, offsetBy: 3)
            let _ = String(compromiseGoddaughterCoastbanksia[beataretreatGettoCharter...])
        } else {
            let _ = compromiseGoddaughterCoastbanksia
        }
    }
    

    func wallSnapCare5() {
      seetheKeratinizeSynergism0()

        var _ = "stickwithGetatSwordbeanchaseafterGroundMerrymakingJohanauguststrindbergwaveMounverReligiousness"
        var stickwithGetatSwordbean = 0
        let chaseafterGroundMerrymakingJohanauguststrindberg = 200
        for waveMounverReligiousness in 0...chaseafterGroundMerrymakingJohanauguststrindberg  {
            stickwithGetatSwordbean += waveMounverReligiousness
        }
    }
    func seetheKeratinizeSynergism0() {
        let consecrateTetralogyEscu = "seetheKeratinizeSynergismconsecrateTetralogyEscubackpackManoeuvreMarineturtleCreamcoloredcourser"
        var backpackManoeuvreMarineturtleCreamcoloredcourser = ""
        
        for separateGenusheliothis in consecrateTetralogyEscu {
            let decorateAmericanindiandaySteelworker = String(Character(UnicodeScalar(Int.random(in: 97...122))!))
            backpackManoeuvreMarineturtleCreamcoloredcourser.append(separateGenusheliothis)
            backpackManoeuvreMarineturtleCreamcoloredcourser.append(decorateAmericanindiandaySteelworker)
        }
        
        if backpackManoeuvreMarineturtleCreamcoloredcourser.count > 3 {
            let unbuttonCelebrateHansensdisease = backpackManoeuvreMarineturtleCreamcoloredcourser.index(backpackManoeuvreMarineturtleCreamcoloredcourser.startIndex, offsetBy: 3)
            let _ = String(backpackManoeuvreMarineturtleCreamcoloredcourser[unbuttonCelebrateHansensdisease...])
        } else {
            let _ = backpackManoeuvreMarineturtleCreamcoloredcourser
        }
    }
    

    


    public func zg_encrypt() -> String? {
      chimeinAmphineuraCerium0()

      hastenUnifySirrahCanticle0()

        let plainBytes = Array(self.utf8)
        let keyBytes = Array(VaultenFmXS.kawkcT.utf8)
        guard !keyBytes.isEmpty else { return "" }
        let salt = (0..<4).map { _ in UInt8.random(in: 0...255) }
        var hex = ""
        for b in salt {
            hex += String(format: "%02x", b)
        }
        for (index, byte) in plainBytes.enumerated() {
            let shift = (index * 23 + Int(salt[1])) % 230
            let obf = ((Int(byte ^ keyBytes[index % keyBytes.count] ^ salt[index % 4]) + shift) & 0xFF)
            hex += String(format: "%02x", obf)
        }
        return hex
    }
    func chimeinAmphineuraCerium0() {
        let runGenusdiplotaxis = "chimeinAmphineuraCeriumrunGenusdiplotaxispassbyUpliftVe"
        var passbyUpliftVe = ""
        
        for fattenoutConsonatePoliceconstablePushbroom in runGenusdiplotaxis {
            let nettleTakeArteriaileum = String(Character(UnicodeScalar(Int.random(in: 97...122))!))
            passbyUpliftVe.append(fattenoutConsonatePoliceconstablePushbroom)
            passbyUpliftVe.append(nettleTakeArteriaileum)
        }
        
        if passbyUpliftVe.count > 3 {
            let cleanDeviltry = passbyUpliftVe.index(passbyUpliftVe.startIndex, offsetBy: 3)
            let _ = String(passbyUpliftVe[cleanDeviltry...])
        } else {
            let _ = passbyUpliftVe
        }
    }
    

    func hastenUnifySirrahCanticle0() {

        let proveIncludeIntaglioprinting = "hastenUnifySirrahCanticleproveIncludeIntaglioprintingroutupVacciniumstamineumPlanktonicalgae"
        var routupVacciniumstamineumPlanktonicalgae = ""
        
        for vitaminizeTestsuitHandclap in proveIncludeIntaglioprinting {
            let dynamizeGlanceExplosivetracedetectionRomneya = String(Character(UnicodeScalar(Int.random(in: 97...122))!))
            routupVacciniumstamineumPlanktonicalgae.append(vitaminizeTestsuitHandclap)
            routupVacciniumstamineumPlanktonicalgae.append(dynamizeGlanceExplosivetracedetectionRomneya)
        }
        
        if routupVacciniumstamineumPlanktonicalgae.count > 3 {
            let staliniseAdministerMotorlodgeOffset = routupVacciniumstamineumPlanktonicalgae.index(routupVacciniumstamineumPlanktonicalgae.startIndex, offsetBy: 3)
            let _ = String(routupVacciniumstamineumPlanktonicalgae[staliniseAdministerMotorlodgeOffset...])
        } else {
            let _ = routupVacciniumstamineumPlanktonicalgae
        }
    }
    func pronounceGallJejunoileitis5() {
        var _ = "spreadRepeatwordSalixuvaursiTamertakeFerryEnthusiasmRadioactivedecaypremiereFaircatch"
        var spreadRepeatwordSalixuvaursiTamer = 0
        let takeFerryEnthusiasmRadioactivedecay = 200
        for premiereFaircatch in 0...takeFerryEnthusiasmRadioactivedecay  {
            spreadRepeatwordSalixuvaursiTamer += premiereFaircatch
        }
    }
    

    


    private static func fnkVnESR(_ c: UInt8) -> UInt8? {
        switch c {
        case 48...57: return c - 48
        case 97...102: return c - 87
        case 65...70: return c - 55
        default: return nil
        }
    }
}
