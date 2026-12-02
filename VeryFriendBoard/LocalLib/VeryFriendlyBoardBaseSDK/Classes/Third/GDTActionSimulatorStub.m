#if TARGET_OS_SIMULATOR

#import "GDTAction.h"
#import "GDTAction+convenience.h"

NSString *const GDTSDKActionNameStartApp = @"START_APP";
NSString *const GDTSDKActionNamePageView = @"PAGE_VIEW";
NSString *const GDTSDKActionNameRegister = @"REGISTER";
NSString *const GDTSDKActionNameViewContent = @"VIEW_CONTENT";
NSString *const GDTSDKActionNameConsult = @"CONSULT";
NSString *const GDTSDKActionNameAddToCart = @"ADD_TO_CART";
NSString *const GDTSDKActionNamePurchase = @"PURCHASE";
NSString *const GDTSDKActionNameSearch = @"SEARCH";
NSString *const GDTSDKActionNameAddToWishList = @"ADD_TO_WISH_LIST";
NSString *const GDTSDKActionNameInitiateCheckOut = @"INITIATE_CHECK_OUT";
NSString *const GDTSDKActionNameCompleteOrder = @"COMPLETE_ORDER";
NSString *const GDTSDKActionNameDownloadApp = @"DOWNLOAD_APP";
NSString *const GDTSDKActionNameRate = @"RATE";
NSString *const GDTSDKActionNameReservation = @"RESERVATION";
NSString *const GDTSDKActionNameShare = @"SHARE";
NSString *const GDTSDKActionNameApply = @"APPLY";
NSString *const GDTSDKActionNameClaimOffer = @"CLAIM_OFFER";
NSString *const GDTSDKActionNameNavigate = @"NAVIGATE";
NSString *const GDTSDKActionNameProductRecommend = @"PRODUCT_RECOMMEND";
NSString *const GDTSDKActionParamKeyOpenUrl = @"OPEN_URL";

@implementation GDTAction

+ (void)init:(NSString *)actionSetId secretKey:(NSString *)secretKey {
}

+ (void)start {
}

+ (void)logAction:(NSString *)actionName actionParam:(NSDictionary *)actionParam {
}

+ (void)registerYLHAppId:(NSString *)ylhAppID YLHVersion:(NSString *)ylhVersion {
}

+ (NSDictionary *)getCaid {
    return @{};
}

@end

@implementation GDTAction (convenience)

+ (void)reportRegisterActionWithMethod:(NSString *)method isSuccess:(BOOL)isSuccess {
}

+ (void)reportLoginActionWithMethod:(NSString *)method isSuccess:(BOOL)isSuccess {
}

+ (void)reportBindSocialAccountActionWithType:(NSString *)type isSuccess:(BOOL)isSuccess {
}

+ (void)reportFinishQuestActionWithQuestID:(NSString *)questID
                                 questType:(NSString *)type
                                 questName:(NSString *)name
                                questNumer:(NSUInteger)number
                               description:(NSString *)desc
                                 isSuccess:(BOOL)isSuccess {
}

+ (void)reportCreateRoleActionWithRole:(NSString *)role {
}

+ (void)reportUpgradeLevelActionWithLevel:(NSUInteger)level {
}

+ (void)reportViewContentActionWithContentType:(NSString *)type
                                   contentName:(NSString *)name
                                     contentID:(NSString *)contentID {
}

+ (void)reportAddingToCartActionWithContentType:(NSString *)type
                                    contentName:(NSString *)name
                                      contentID:(NSString *)contentID
                                  contentNumber:(NSUInteger)number
                                      isSuccess:(BOOL)isSuccess {
}

+ (void)reportCheckoutActionWithContentType:(NSString *)type
                                contentName:(NSString *)name
                                  contentID:(NSString *)contentID
                              contentNumber:(NSUInteger)number
                          isVirtualCurrency:(BOOL)isVirtualCurrency
                        virtualCurrencyType:(NSString *)virtualCurrencyType
                           realCurrencyType:(NSString *)realCurrencyType
                                  isSuccess:(BOOL)isSuccess {
}

+ (void)reportPurchaseActionWithContentType:(NSString *)type
                                contentName:(NSString *)name
                                  contentID:(NSString *)contentID
                              contentNumber:(NSUInteger)number
                             paymentChannel:(NSString *)channel
                               realCurrency:(NSString *)realCurrency
                             currencyAmount:(unsigned long long)amount
                                  isSuccess:(BOOL)isSuccess {
}

+ (void)reportAddPaymentChannelActionWithChannel:(NSString *)channel isSuccess:(BOOL)isSuccess {
}

+ (void)reportRateActionWithRate:(CGFloat)rate {
}

+ (void)reportShareActionWithChannel:(NSString *)channel isSuccess:(BOOL)isSuccess {
}

@end

#endif
