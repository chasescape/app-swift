import 'package:ttfluttersdk/pages/module/model/module_template_model.dart';
import 'package:ttfluttersdk/util/blu_tool/blu_tool.dart';

class TraceProcess {
  /*
  app_activity	订阅页	activity_name	活动名称	STRING	订阅页
		activity_state	活动状态	STRING	"1.订阅页展示
2.协议勾选（主动点击勾选，点击订阅后弹出同意的点击都报）
3.点击继续
4.拉起支付
5.付费成功
6.取消支付
7.支付失败
8.返回
9.恢复购买
"
		object_string1	订阅套餐类型	STRING	{传商品名称}
		object_string2	模版id	STRING	「传该素材id」

  */
  static subAciton(
    int stateType,
    String packageName,
    String templateId,
    String entranceName,
    String productId,
    String topID,
  ) async {
    var activity_state = '';

    switch (stateType) {
      case 1:
        activity_state = '订阅页展示';
        break;
      case 2:
        activity_state = '协议勾选';
        break;
      case 3:
        activity_state = '点击继续';
        break;
      case 4:
        activity_state = '拉起支付';
        break;
      case 5:
        activity_state = '付费成功';
        break;
      case 6:
        activity_state = '取消支付';
        break;
      case 7:
        activity_state = '支付失败';
        break;
      case 8:
        activity_state = '返回';
        break;
      case 9:
        activity_state = '恢复购买';
        break;
    }
    final argu = {
      'activity_name': '订阅页',
      'activity_state': activity_state,
      'object_string1': packageName,
      'object_string2': templateId,
      'open_entrance': entranceName,
      'object_string4': productId,
      'object_string5': topID,
    };
    print('activity_name: 订阅页, argu: $argu');
    BluTool.track('app_activity', argu);
  }
  /*
  app_activity	付费页	activity_name	活动名称	STRING	付费页
		activity_state	活动状态	STRING	"
    1.付费页展示
2.协议勾选（主动点击勾选，点击订阅后弹出同意的点击都报）
3.点击继续
4.拉起支付
5.付费成功
6.取消支付
7.支付失败
8.返回
9.恢复购买
"
		object_string1	订阅套餐类型	STRING	{传商品名称}
		activity_money	金额	NUMBER	订阅金额
	
  */

  static payAciton(
    int stateType,
    String packageName,
    double payMoney,
    String entranceName,
  ) async {
    var activity_state = '';
    switch (stateType) {
      case 1:
        activity_state = '付费页展示';
        break;
      case 2:
        activity_state = '协议勾选';
        break;
      case 3:
        activity_state = '点击继续';
        break;
      case 4:
        activity_state = '拉起支付';
        break;
      case 5:
        activity_state = '付费成功';
        break;
      case 6:
        activity_state = '取消支付';
        break;
      case 7:
        activity_state = '支付失败';
        break;
      case 8:
        activity_state = '返回';
        break;
      case 9:
        activity_state = '恢复购买';
        break;
    }
    final argu = {
      'activity_name': '付费页',
      'activity_state': activity_state,
      'object_string1': packageName,
      'activity_money': payMoney,
      'open_entrance': entranceName,
    };
    print('activity_name: 付费页, argu: $argu');
    BluTool.track('app_activity', argu);
  }

  /*
  素材列表展示
  */
  static temShowListTrace(ModuleRecord model, String cateStr) {
    final map = model.getCombinResult(cateStr);
    final argu = {...map, 'activity_name': '素材列表展示'};
    print('activity_name: 素材列表展示, argu: $argu');
    BluTool.track('app_activity', argu);
  }

  /*
  app_activity	美颜	activity_name	活动名称	STRING	美颜
		activity_state	活动状态	STRING	"上传图片
切换分类
选择功能
调节效果
应用效果
保存照片
返回首页"
		object_string1	参数名	STRING	"ai美颜、美白、磨皮、瘦脸、唇色
滤镜、亮度、对比度、饱和度、 高清化 抠图 ai擦除"
		object_string2	参数值	STRING	
  */
   /// entranceName 来源
  static beautyAciton(
    int stateType,
    int fcType,
    String paramValue,
    String entranceName,
  ) async {
    var activity_state = '';
    switch (stateType) {
      case 1:
        activity_state = '上传图片';
        break;
      case 2:
        activity_state = '切换分类';
        break;
      case 3:
        activity_state = '选择功能';
        break;
      case 4:
        activity_state = '调节效果';
        break;
      case 5:
        activity_state = '应用效果';
        break;
      case 6:
        activity_state = '保存照片';
        break;
      case 7:
        activity_state = '返回首页';
        break;
    }

    var fcString = "";
    switch (fcType) {
      case 1:
        fcString = 'ai美颜';
        break;
      case 2:
        fcString = '美白';
        break;
      case 3:
        fcString = '磨皮';
        break;
      case 4:
        fcString = '瘦脸';
        break;
      case 5:
        fcString = '唇色';
        break;
      case 6:
        fcString = '滤镜';
        break;
      case 7:
        fcString = '亮度';
        break;
      case 8:
        fcString = '对比度';
        break;
      case 9:
        fcString = '饱和度';
        break;
      case 10:
        fcString = '高清化';
        break;
      case 11:
        fcString = '抠图';
        break;
      case 12:
        fcString = '擦除';
        break;
      default:
        fcString = '';
        break;
    }
    final argu = {
      'activity_name': '美颜',
      'activity_state': activity_state,
      'object_string1': fcString,
      'object_string2': paramValue,
      'open_entrance' : entranceName,
    };
    print('activity_name: 美颜, argu: $argu');
    BluTool.track('app_activity', argu);
  }

  /*
  app_activity	微信视频美颜	activity_name	活动名称	STRING	微信视频美颜
		activity_state	活动状态	STRING	"入口点击
拉起订阅页
进入微信视频页面"
  */
  static wechatBeautyAction(int stateType) {
    var activityState = '';
    switch (stateType) {
      case 1:
        activityState = '入口点击';
        break;
      case 2:
        activityState = '拉起订阅页';
        break;
      case 3:
        activityState = '进入微信视频页面';
        break;
    }
    final argu = {
      'activity_name': '微信视频美颜',
      'activity_state': activityState,
    };
    print('activity_name: 微信视频美颜, argu: $argu');
    BluTool.track('app_activity', argu);
  }
}
