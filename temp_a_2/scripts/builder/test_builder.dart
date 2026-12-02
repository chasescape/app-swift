import './template/index.dart';
import 'template/base_op_common.dart';

String fileContent = '''
import 'dart:async';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:game_linkin/custom_services/user/user_info_service.dart';
import 'package:get/get.dart';

import '../../../cache/list_cache_provider.dart';
import '../../../l10n/intl_keys.dart';
import '../../../entities/user/broad_caster_entity.dart';
import '../../../entities/wall_page_request_param.dart';
import '../../../networks/api_config.dart';
import '../../../networks/url_data_request.dart';
import '../../../custom_services/app_config_service.dart';
import '../../../custom_services/user/user_status_service.dart';
import '../../../utilities/log_util.dart';
import '../../base_widgets/lu_base_list/lu_base_list_logic.dart';
import 'broadcaster_item_card.dart';




String dependencyWallTagFor(String category, String subTag) =>

class BroadcasterListLogic extends LuBaseListLogic {
  final String category;
  final String subTag;
  final bool isFirstFlag;

  bool hadAttached = false;

  final broadcasters = <BroadCasterEntity>[].obs;
  int currentPage = 0;
  TaggedListCacheProvider<BroadCasterEntity>? _listCache;

  late StreamSubscription _statusSubscription;
  late StreamSubscription _followSubscription;

  BroadcasterListLogic(
      {this.category = "Popular",
      this.subTag = "All",
      this.isFirstFlag = false});

  @override
  String get dependencyTag => dependencyWallTagFor(category, subTag);

  @override
  void onInit() {
    _statusSubscription = UserStatusService.listenUserStatus((statusList) {
      for (var status in statusList) {
        final item = broadcasters
            .firstWhereOrNull((element) => element.userId == status.userId);

        item?.status = status.status;
      }
    });
    _followSubscription = UserStatusService.listenFollowEvent((followStates) {
      for (var state in followStates) {
        final isFollowed = state.isFollowed;
        if (isFollowed == null) continue;

        final item = broadcasters
            .firstWhereOrNull((element) => element.userId == state.userId);
        item?.isFriend = isFollowed;
      }
    });
    super.onInit();
  }

  @override
  void onClose() {
    _followSubscription.cancel();
    _statusSubscription.cancel();
    UserStatusService.uncheckingUserStatusByTag(BroadcasterItemCard.statusTag);
    super.onClose();
  }

  @override
  void refreshData() {

    isLoadingMore = false;
    currentPage = 0;

    // var stReq = UrlDataRequest();
    // var stRes = await stReq.get('/global_config/getStrategy');
    /// 显示loading
    loadNextPage().whenComplete(() {
      /// 结束loading
    });
  }

  @override
  void loadMore() {
    isLoadingMore = true;
    loadNextPage().whenComplete(() {
    });
  }

  /// *** auto gen by confuse, start ***
  List<int> BroadcasterListLogicKeyRhzbdsih = [];
  int BroadcasterListLogicExceptionHtlj = 0;
  String BroadcasterListLogicFrameChwuryl = '';
  String BroadcasterListLogicValueSmayf = '';
  String BroadcasterListLogicBlockModuleResponse() {
    BroadcasterListLogicKeyRhzbdsih.add(
        'BroadcasterListLogicBlockModuleResponse'.length);
    return 'BroadcasterListLogicBlockModuleResponse';
  }

  String BroadcasterListLogicLiteralSocket() {
    String w = 'BroadcasterListLogicBlockModuleResponse';
    String w2 = 'BroadcasterListLogicLiteralSocket';
    return (w.length > w2.length) ? w : w2;
  }

  void BroadcasterListLogicCoroutinePool() {
    String showStr = BroadcasterListLogicBlockModuleResponse() +
        BroadcasterListLogicLiteralSocket();
    for (int i = 0; i < showStr.length; i++) {
      BroadcasterListLogicKeyRhzbdsih.add(showStr.codeUnitAt(i));
    }
    BroadcasterListLogicExceptionHtlj = BroadcasterListLogicKeyRhzbdsih.length;
  }

  /// *** auto gen by confuse, end ***

  @override
  void onResumed({bool forceRefresh = false}) {
    UserStatusService.resumeStatusChecking(BroadcasterItemCard.statusTag);
    // if (forceRefresh) {
    //   _showIndexList.clear();
    //   refreshData();
    // } else {
    //   _getUserListOnlineStatus();
    //   _startUpdateStateTimer();
    // }
  }

  @override
  void onPaused() {
    UserStatusService.pauseStatusChecking(BroadcasterItemCard.statusTag);
    // _updateStateTimer?.cancel();
  }

  TaggedListCacheProvider<BroadCasterEntity> get listCacheSafe {
    return _listCache ??= TaggedListCacheProvider<BroadCasterEntity>(
      dependencyTag,
      modelFromJson: (json) => BroadCasterEntity.fromJson(json),
      modelToJson: (model) => model.toJson(),
    );
  }

  void releaseListCache() {
    _listCache = null;
  }

  bool get needsLoadCache => _listCache == null;

  Future<void> loadNextPage() async {
    final userService = Get.find<UserInfoService>();
    if (userService.needsSignIn) {
      /// 理论上不会出现这个路径，非登录状态全局会自动切换到登录页
      instanceLog('invalid user token in BroadcasterListLogic');
      return;
    }

    final pageNo = nextPageNo();
    final pageParam =
        WallPageRequestParam(category: category, tag: subTag, page: pageNo);

    fetchFromRemote() async {
      if (isClosed) {
        return;
      }

      final wallReq = UrlDataRequest(LUAPIConfig.apiBroadcasterWallList);
      var listRes = await wallReq.postJson(pageParam.toJson());
      if (listRes.isSuccess) {
        if (listRes.data is! List) {
          return;
        }

        var list = (listRes.data as List).cast<Map<String, dynamic>>();
        var entities = list.map((e) => BroadCasterEntity.fromJson(e)).toList();
        if (entities.isNotEmpty) {
          if (pageNo == 1) {
            ///只缓存第一页数据
            listCacheSafe.assignList(broadcasters);
            broadcasters.clear();
          }

          currentPage = pageNo;
        }

        if (_appendPageDataList(entities, pageNo)) {
          loadComplete();
        } else {
          if (entities.isEmpty && broadcasters.isEmpty) {
            loadNothing();
          } else {
            if (pageNo == 1 && broadcasters.isNotEmpty) {
              instanceLog(
              loadComplete();
            } else {
              loadNoMoreData();
            }
          }
        }
      } else {
        SmartDialog.showToast(IntlStrings.netFailedToast,
            alignment: Alignment.center);
        loadFailed();
      }
    }

    final config = Get.find<AppConfigService>();
    if (pageNo == 1 && needsLoadCache && !config.didChangedIsReviewPkg) {
      final cachedItems = await listCacheSafe.loadPage(0, pageParam.limit);
      instanceLog(
      if (cachedItems.isNotEmpty) {
        final cachedEntities = cachedItems
            .map((e) => BroadCasterEntity.fromJson(jsonDecode(e.content)))
            .toList();
        _appendPageDataList(cachedEntities, pageNo);
        loadComplete();

        ///缓存数据过期，重新从网络获取
        final lastUpdateTime =
            DateTime.fromMillisecondsSinceEpoch(cachedItems.last.time);
        const listCacheExpireDuration = Duration(minutes: 30);
        if (DateTime.now().difference(lastUpdateTime) >
            listCacheExpireDuration) {
          instanceLog(
          fetchFromRemote();
        }
      } else {
        fetchFromRemote();
      }
    } else {
      fetchFromRemote();
    }
  }

  bool _appendPageDataList(List<BroadCasterEntity> entities, int pageNo) {
    /// 去重逻辑，会重复么？
    var result = <BroadCasterEntity>[];
    for (var element in entities) {
      int index = pageNo == 1
          ? -1
          : result.indexWhere((existEle) => element.userId == existEle.userId);
      if (index == -1) {
        result.add(element);
      } else {
      }
    }

    if (result.isNotEmpty) {
      broadcasters.addAll(result);
      final followMap = <String, bool>{};
      for (final broadcaster in result) {
        followMap[broadcaster.userId] = broadcaster.isFriend;
      }
      UserStatusService.updateUsersFollowed(followMap);
      UserStatusService.checkUsersStatus(result.map((e) => e.userId).toSet());
      if (pageNo == 1) {
        UserStatusService.uncheckingUserStatusByTag(
            BroadcasterItemCard.statusTag);
        for (final broadcaster in result) {
          UserStatusService.checkingUserStatus(
            broadcaster.userId,
            BroadcasterItemCard.statusTag,
          );
        }
      }
      return true;
    }

    return false;
  }

  int nextPageNo() {
    return (broadcasters.isEmpty || currentPage == 0) ? 1 : currentPage + 1;
  }
}

''';

void main2(List<String> args) async {
  final confuseFlagRegex = RegExp(r'^import .*?\n', multiLine: true, dotAll: true);
  Iterable<Match> matches = confuseFlagRegex.allMatches(fileContent);
  int lastImportEnd = 0;
  for (Match match in matches) {
    // 使用 group(1) 获取匹配到的内容
    String content = match.group(0)!;
    // print('match: ');
    // print(content);
    lastImportEnd = match.end;
  }
  fileContent = fileContent.replaceRange(lastImportEnd+1, lastImportEnd+1, '''
      part 'state_props_conversation.confuse.dart';
     part 'state_props_conversation.confuse.dart'; 
  ''');
  print(fileContent);
}

void main3(List<String> args) async {
  const confuseCodeStartFlag = '''/// *** auto gen by confuse, start ***''';
  const confuseCodeEndFlag = '''/// *** auto gen by confuse, end ***''';
  final confuseFlagRegex = RegExp(
      r'/// \*\*\* auto gen by confuse, start.*?auto gen by confuse, end.*?$',
      multiLine: true,
      dotAll: true);
  Iterable<Match> matches = confuseFlagRegex.allMatches(fileContent);
  if (matches.isEmpty) print('empty');
  for (Match match in matches) {
    // 使用 group(1) 获取匹配到的内容
    String content = match.group(0)!;
    print(content);
    fileContent = fileContent.replaceFirst(content, '');
  }
}

void main() async {
  // String addStr = getRandomWord();
  bool str = false;
  List<int> intList = [];
  intList.addAll([2, 3]);
  // String str = 'fileContent.replaceFirst';
  // print(str.split('T',));
  // print(str.toLowerCase());
  print(generateCodeWithTarget('count', 'int', 'List<int>'));
  // print(generateCodeWithRetType('str', 'String'));

}