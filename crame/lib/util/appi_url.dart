class AppiUrl {
  /// 分类
  static const String categoryUrl =
      "/tool-wallpaper-service/api/ai/craft/new/enc/template/category";

  static const String bannerListUrl =
      '/tool-wallpaper-service/api/ai/craft/module/listModuleItem/v2';

  /// 模板列表
  static const String templteDetailList =
      "/tool-wallpaper-service/api/ai/craft/new/enc/template/page";

  /// 模板详情
  static const String templteDetail =
      "/tool-wallpaper-service/api/ai/craft/new/enc/template/detail";

  // 上传oss
  static const String MLOssInfo = "/tool-ai-service/api/oss/getSignUrlCom";

  // 图片人脸检测
  static const String MLPhotoCheck =
      "/tool-wallpaper-service/api/ai/craft/common/pic/check/v2";

  //素材审核（违规）- 接口加密
  static const photoAuth =
      "/tool-wallpaper-service/api/ai/craft/common/pic/check/v2";

  // 抠图
  static String MLMatting =
      '/tool-wallpaper-service/api/ai/craft/common/enc/img/matting';

  static String MLMergeByVideo =
      '/tool-wallpaper-service/api/ai/craft/common/video/swap/put/v2';

  static String MLMergeByPic =
      '/tool-wallpaper-service/api/ai/craft/common/pic/upload/v2';

  // 合成结果
  static String mergeResult =
      '/tool-wallpaper-service/api/ai/craft/common/pic/comp/v2';

  /// 滤镜
  static String filter_result =
      '/tool-ai-service/api/faceBeauty/v2/styleImagePro';

  // 合成记录
  static String mlRecord =
      '/tool-wallpaper-service/api/ai/craft/common/comp/record/v2';

  // 记录删除  current:[], requestId:[]
  static String mlDelRecord =
      '/tool-wallpaper-service/api/ai/craft/common/enc/del/record';

  //判断是否展示弹窗
  static const isShowLoginDialog =
      "/tool-appbase-service/api/action/config/get/v2?serviceCode=MLXJ_PHONE";

  //判断是否绑定后才能合成
  static const mustBindCanMerge =
      "/tool-appbase-service/api/action/config/get/v2?serviceCode=MLXJ_MERGE";

        static const tabC =
      "/tool-appbase-service/api/action/config/get/v2?serviceCode=MLXJ_TAB";

  //检测设备是否绑定手机号
  static const checkPhoneBind =
      "/tool-user-service/api/login/v1/app/checkPhoneBind";

  //发送验证码
  static const sendCode = "/tool-user-service/api/login/v1/app/sendCode";

  //手机号登录 - 加密接口
  static const login = "/tool-user-service/api/login/v1/app/phone";

  //水印配置
  static const wm = "/tool-wallpaper-service/api/ai/config/enc/wm";

  // 新合成接口：可多人脸
  static const MLMultipleMerge =
      "/tool-wallpaper-service/api/ai/craft/common/enc/video/tx/effects";

        static String tck = '/tool-wallpaper-service/api/ai/craft/common/enc/img/create';


  // 美颜接口
  static const faceBeauty = "/tool-ai-service/api/faceBeauty/v2/beautifyPic";

  /// 唇色
  static const facePlay = "/tool-ai-service/api/faceBeauty/v2/tryLipstickPic";

  /// v2 模板详情
  static const singleTemplateDetailUrl =
      "/tool-wallpaper-service/api/ai/craft/new/enc/template/detail/v2";
  
  /// dingidng
  static String obsLpFindBook = '/tool-appbase-service/api/ios/rb/findBook/v2';


  //用户行为配置
  static const userBehaviorConfig = "/tool-appbase-service/api/action/config/get/v3";
}
