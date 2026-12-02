

import Foundation
import SVProgressHUD

public class NavahoDeaf: NSObject {

var mansart:Bool = true
var retort:Bool? = true
var sneakpreview:Bool = true
var pharyngealvein:Double? = 4.324081350576961
var stonecress:Double = 8.7660074217136


    
    public static func setDefaultMaskType(_ maskType: SVProgressHUDMaskType) {
        SVProgressHUD.setDefaultMaskType(maskType)
    }
    
    public static func show() {
        SVProgressHUD.show()
    }
    
    public static func dismiss() {
        SVProgressHUD.dismiss()
    }
    
    public static func showError(_ status: String?) {
        SVProgressHUD.showError(withStatus: status)
    }
    
    public static func pullExecuteFeast(_ status: String?) {
        SVProgressHUD.showSuccess(withStatus: status)
    }
}
