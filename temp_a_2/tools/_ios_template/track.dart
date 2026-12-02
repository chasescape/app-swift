import 'do_app_delegate.dart';
import 'util.dart';

void main(List<String> args) async {
  await generateTrackCode();
}


Future<void> generateTrackCode() async {

  final importCode = 'import AppTrackingTransparency';
  // 0 如果已经存在代表已经加入隐私追踪代码 不再做处理
  if (isCodeExistAppDelegate(importCode)) {
    print('已经存在隐私追踪的代码');
    return;
  }

  // 1 添加引用
  addImportCodeToAppDelegate(importCode);

  // 2 AppDelegate 添加变量
  final trackingTimeVar = '${getVar2(2, 'Tracking')}Timer';
  String code = 'private var $trackingTimeVar: TimeInterval = 0';
  addVarToAppDelegate(code);

  final methodName = getVar2(3, 'Tracking');
  final nowTime = getVar(3);
  final trackingAuthorizationStatus = getSentence('status');
  String elsePrint = '';
  if (getTure(40)) {
    elsePrint = 'print("${getSentence('lower ios 14')}")';
  }
  String print1Code = '';
  if (getTure(40)) {
    final max = getNum(10) + 1;
    final randWord = getWord(2).join(' ');
    // 40%概率有print1Code
    print1Code = ''' 
for _ in 0..<$max {
           print("$randWord")
        }
    ''';
  }

  final methodT = '''
    func $methodName() {
        let $nowTime: TimeInterval = Date.timeIntervalSinceReferenceDate
        if($nowTime - $trackingTimeVar < 30*61) {
            return;
        }
        
        $trackingTimeVar = $nowTime
        
        $print1Code
        
        ATTrackingManager.requestTrackingAuthorization { (status: ATTrackingManager.AuthorizationStatus) in
            print("$trackingAuthorizationStatus: \\(status)")
        }
    }
  ''';

  // 3. 添加隐私追踪函数
  addMethodToAppDelegate(methodT);

  // 4. 添加调用代码
  final callT = '$methodName()';
  addCallCodeToApplicationDidBecomeActive(callT);

}