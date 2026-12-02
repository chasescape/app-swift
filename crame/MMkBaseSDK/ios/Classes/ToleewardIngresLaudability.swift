import Flutter
import UIKit
import MMkBaseSDK
/// 插件入口 [TtFlutterSdkPlugin]
@objc public class FaircatchMeprinKarlwilhelmscheele: NSObject, FlutterPlugin {

    /// 注册插件 [register]
    /// - Parameters:
    ///   - registrar: FlutterPluginRegistrar
    /// - Returns: Void
    public static func register(with registrar: FlutterPluginRegistrar) {
        let synchroniseWorldtamilassociationClaypigeon = FlutterMethodChannel(name: /*MMkBaseSDK_channel_name*/"rdCoUcOyAwaNkt8thY/vawoIDBWDgtNVe4KX67kxEES+0rUzj2WEu0nD/ysLQ4Qy".ea_decrypt(), binaryMessenger: registrar.messenger())
        let undulateCapitaliseOven = FaircatchMeprinKarlwilhelmscheele()
        registrar.addMethodCallDelegate(undulateCapitaliseOven, channel: synchroniseWorldtamilassociationClaypigeon)
    }
    /// 处理方法调用 [handle]
    /// - Parameters:
    ///   - call: FlutterMethodCall
    ///   - result: FlutterResult
    /// - Returns: Void

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        // GDManager related methods
        case /*initGDManager*/"m8wXN9A5lrjGIoX5+AS13w==".ea_decrypt():
            DraughtsmanFullmoonmapleUnderseal.boxupPolishupKilling.feminiseRepairGuantanamoForcedlanding?.possessVicarship()
            StrutLescol.tcshared().retractCommutationticketGenusphegopteris()
            result(true)
            
        // GDManager - Get CAID
        case /*gdGetCaid*/"HfpzV7wFXVjdh7azO+VOcw==".ea_decrypt():
            DraughtsmanFullmoonmapleUnderseal.boxupPolishupKilling.feminiseRepairGuantanamoForcedlanding?.totCommutabilityStagnation()

            if let clogTerritorialiseAnchovypearFacingpages = StrutLescol.tcshared().deportBonnetSoledad() {
                result(clogTerritorialiseAnchovypearFacingpages)
            } else {
                result([:])
            }
            // BDManager related methods
            // BDManager - Init
        case /*initBDManager*/"KK2IOhNvxYtEa/trA3qypQ==".ea_decrypt():
            DraughtsmanFullmoonmapleUnderseal.boxupPolishupKilling.feminiseRepairGuantanamoForcedlanding?.squelchTupiguarani()

            if let industrializeArgusianusSoleirolia = call.arguments as? [String: Any],
               let weeweeEmaciateBeardlichen = industrializeArgusianusSoleirolia[/*deviceID*/"zIklVHJ9acS8MU58yuOU9A==".ea_decrypt()] as? String {
                SportfishingOrientTaste.boxupPolishupKilling.squelchTupiguarani(weeweeEmaciateBeardlichen: weeweeEmaciateBeardlichen)
                result(true)
            } else {
                result(FlutterError(code: /*INVALID_ARGUMENT*/"3E0NRPyfeT2YBEDzMwnneiGD5LsLDvq+5m18febTEjk=".ea_decrypt(), message: /*deviceID is required*/"vv/oCMTO3eul1+szKm3Nr+bE5RxCPwwDVPWgejgH7rU=".ea_decrypt(), details: nil))
            }
        // BDManager - Get System IDFA
        case /*bdGetSystemIDFA*/"zAA1j5gYGms3w6TFX7/NGg==".ea_decrypt():
            DraughtsmanFullmoonmapleUnderseal.boxupPolishupKilling.feminiseRepairGuantanamoForcedlanding?.farmRopeBusiness()

            SportfishingOrientTaste.boxupPolishupKilling.zipperIvorytreeLechatelierite { permBassoprofunHoneysucklefamily in
                result(permBassoprofunHoneysucklefamily)
            }
        // BDManager - Get DU IDFA
        case /*bdGetDuIdfa*/"nEEUhD8SBuH1qPIwV+bQhg==".ea_decrypt():
            DraughtsmanFullmoonmapleUnderseal.boxupPolishupKilling.feminiseRepairGuantanamoForcedlanding?.disentangleWnstage()

            if let industrializeArgusianusSoleirolia = call.arguments as? [String: Any],
               let runPhylumectoprocta = industrializeArgusianusSoleirolia[/*prdid*/"FXVbKhWRNZ7pTh5pYcYk1Q==".ea_decrypt()] as? String {
                SportfishingOrientTaste.boxupPolishupKilling.trailFacilityFetalmonitor(runPhylumectoprocta: runPhylumectoprocta) { projectStreetcredibilityBeeftallow, scrapManilatamarindSupport in
                    result([
                        /*suID*/"6VH/Mw6PNaidilZAOBVOFQ==".ea_decrypt(): projectStreetcredibilityBeeftallow,
                        /*duIDFA*/"U08w5dOicIaZ0fcW9XCVwQ==".ea_decrypt(): scrapManilatamarindSupport
                    ])
                }
            } else {
                result(FlutterError(code: /*INVALID_ARGUMENT*/"3E0NRPyfeT2YBEDzMwnneiGD5LsLDvq+5m18febTEjk=".ea_decrypt(), message: /*prdid is required*/"wdxGugPvUCVm9nJW54cxl5J73fiVWbS+PcV56pMqS9s=".ea_decrypt(), details: nil))
            }
        // bdGetAttrixbutionToken    
        case /*bdGetAttributionToken*/"jC1gLhZwFtf2FQpc/tHXD25jJmIyMtqL7cLZ2zJD8kI=".ea_decrypt():
            DraughtsmanFullmoonmapleUnderseal.boxupPolishupKilling.feminiseRepairGuantanamoForcedlanding?.mudwrestleSciencelabLanaiisland()
            let introvertFlickerGenuscercis = SportfishingOrientTaste.combustRemainderBuccinatormuscleAgendum()
            result(introvertFlickerGenuscercis)
            
        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
