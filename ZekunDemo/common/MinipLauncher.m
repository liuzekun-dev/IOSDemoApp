//
//  MinipLauncher.m
//  ZekunDemo
//

#import "MinipLauncher.h"
#import "MinipDownloader.h"
#import "MinipAPI.h"
#import "ObsProxyAPI.h"
#import "EventReporter.h"
#import "SandboxPaths.h"
#import "AppConfig.h"
#import "ZekunMenuItems.h"
#import <MacleKit/MacleStyle.h>
#import <MacleKit/MacleAppInfo.h>

@interface MinipLauncher () <MacleSdkDelegate>

@property (nonatomic, strong) ZKObsProxyRequest *obsProxyRequest;
@property (nonatomic, copy, nullable) void (^completion)(BOOL, NSString *);

@end

@implementation MinipLauncher

- (instancetype)init {
    if (self = [super init]) {
        _obsProxyRequest = [[ZKObsProxyRequest alloc] init];
    }
    return self;
}

#pragma mark - 启动

- (void)startInViewController:(UIViewController *)presenting
                      isTrial:(BOOL)isTrial
                   completion:(void (^)(BOOL, NSString *))completion {
    self.completion = completion;
    ZKMinipInfo *info = self.info;
    if (!info.appId.length) {
        [self finishWithSuccess:NO message:@"小程序信息不完整"];
        return;
    }
    if (!presenting) {
        [self finishWithSuccess:NO message:@"缺少宿主视图控制器"];
        return;
    }

    // 先记一条"点击"，它是启动耗时统计的起点
    [[EventReporter shared] reportEvent:info.appId
                              eventName:@"clickMiniApp"
                                 params:[self eventParamsForStage:nil]];

    MacleAppInfo *appInfo = [[MacleAppInfo alloc] initWithAppId:info.appId
                                                        appName:info.appName ?: @""
                                                     appVersion:info.version ?: @""
                                                     instanceId:info.instanceId ?: @""];
    // 这些 setter 均为链式调用返回 self 的 builder
    appInfo.setAppLogoUrl(info.appLogo)
           .setUserId([self currentUserId])
           .setAppUrl(info.package.url ?: @"")
           .setIsTrial(isTrial)
           .setStyle([self buildStyle])
           .setLaunchPath([[ZKStore shared] stringForKey:ZKKeyLaunchPath])
           .setPageSetting(@{ @"showHomeButton": @([[ZKStore shared] boolForKey:ZKKeyShowHomeButton]) });

    id<MacleAppProtocol> app = [MacleSdk createMacleApp:appInfo];
    if (!app) {
        [self finishWithSuccess:NO message:@"创建小程序实例失败"];
        return;
    }

    __weak typeof(self) weakSelf = self;
    [app startApp:presenting completion:^(BOOL success, NSString *msg) {
        __strong typeof(weakSelf) self = weakSelf;
        if (!self) { return; }
        if (success) {
            [self rememberLaunchedApp:info];
        }
        [self finishWithSuccess:success message:msg];
    }];
}

- (void)finishWithSuccess:(BOOL)success message:(nullable NSString *)message {
    if (success) {
        NSLog(@"[Zekun] launch succeeded: %@", self.info.appName);
    } else {
        NSLog(@"[Zekun] launch failed: %@ (%@)", self.info.appName, message);
    }
    void (^completion)(BOOL, NSString *) = self.completion;
    self.completion = nil;
    if (completion) {
        completion(success, message);
    }
}

- (NSString *)currentUserId {
    // 真实项目里换成宿主的用户标识；这里留空表示匿名
    return @"";
}

/// 记录到"最近打开"，供首页历史入口读取。
- (void)rememberLaunchedApp:(ZKMinipInfo *)info {
    NSDictionary *stored = [[ZKStore shared] objectForKey:ZKKeyLastLaunchedApps] ?: @{};
    NSMutableDictionary *updated = [stored mutableCopy];
    NSData *data = [NSJSONSerialization dataWithJSONObject:[info dictionaryRepresentation] options:0 error:nil];
    if (data) {
        updated[info.appId] = data;
        [[ZKStore shared] setObject:updated forKey:ZKKeyLastLaunchedApps];
    }
}

#pragma mark - 样式

/// 演示 SDK 的外观定制能力。配色刻意夸张，方便一眼确认配置生效。
- (MacleStyle *)buildStyle {
    MacleStyle *style = [MacleStyle new];

    style.capsuleShow = YES;
    style.capsuleStyle.capsuleMenuIconImage = [UIImage imageNamed:@"menu"];
    style.capsuleStyle.capsuleCloseIconImage = [UIImage imageNamed:@"close"];

    // 按小程序页面主题切换胶囊配色
    MacleCapsuleStyle *light = [MacleCapsuleStyle new];
    light.capsuleMenuIconImage = [UIImage imageNamed:@"menu"];
    light.capsuleCloseIconImage = [UIImage imageNamed:@"close"];
    light.capsuleBorderColor = [UIColor systemGreenColor];
    light.capsuleBackgroundColor = [UIColor systemYellowColor];

    MacleCapsuleStyle *dark = [MacleCapsuleStyle new];
    dark.capsuleMenuIconImage = [UIImage imageNamed:@"scan"];
    dark.capsuleCloseIconImage = [UIImage imageNamed:@"desktop"];
    dark.capsuleBorderColor = [UIColor systemRedColor];
    dark.capsuleBackgroundColor = [UIColor systemBlueColor];

    style.capsuleStyleMap = @{ @"light": light, @"dark": dark };

    // 下拉菜单：宿主可以塞入自己的功能项（见 ZekunMenuCustom / ZekunMenuSettings）
    NSMutableArray *menus = [NSMutableArray array];
    for (NSInteger index = 0; index < 15; index++) {
        if (index == 1) {
            [menus addObject:[ZekunMenuSettings new]];
        } else if (index == 3) {
            [menus addObject:[ZekunMenuCustom new]];
        } else {
            [menus addObject:[ZekunMenuPlaceholder new]];
        }
    }
    style.menus = menus;

    MacleNaviStyle *naviStyle = [MacleNaviStyle new];
    naviStyle.naviBackImage = [UIImage imageNamed:@"scan"];
    style.naviStyle = naviStyle;

    return style;
}

#pragma mark - 事件参数

- (NSDictionary *)eventParamsForStage:(nullable NSString *)path {
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    params[@"appName"] = self.info.appName ?: @"";
    params[@"appVersion"] = self.info.version ?: @"";
    params[@"timestamp"] = @(llround([[NSDate date] timeIntervalSince1970] * 1000.0));
    if (path.length) {
        params[@"path"] = path;
    }
    return params;
}

#pragma mark - <MacleSdkDelegate> 下载

/// SDK 把包地址交给我们，由宿主决定怎么下载。
- (void)download:(NSString *)url resultHandler:(void (^)(BOOL, NSString *))resultHandler {
    if (url.length == 0) {
        resultHandler(NO, nil);
        return;
    }

    [[EventReporter shared] reportEvent:self.info.appId
                              eventName:@"startDownloadPack"
                                 params:[self eventParamsForStage:nil]];

    void (^startDownload)(NSString *) = ^(NSString *downloadUrl) {
        __weak typeof(self) weakSelf = self;
        [[MinipDownloader shared] download:downloadUrl progress:nil success:^(NSString *temporaryPath) {
            __strong typeof(weakSelf) self = weakSelf;
            [[EventReporter shared] reportEvent:self.info.appId
                                      eventName:@"finishDownloadPack"
                                         params:[self eventParamsForStage:nil]];
            resultHandler(YES, temporaryPath);
        } failure:^(NSError *error) {
            NSLog(@"[Zekun] package download failed: %@", error.localizedDescription);
            resultHandler(NO, nil);
        }];
    };

    if ([self shouldUseObsProxy]) {
        __weak typeof(self) weakSelf = self;
        [self.obsProxyRequest proxyResourceUrl:url success:^(NSString *proxiedUrl) {
            startDownload(proxiedUrl);
        } failure:^(NSError *error) {
            __strong typeof(weakSelf) self = weakSelf;
            NSLog(@"[Zekun] obs proxy failed, fallback to direct download: %@", error.localizedDescription);
            startDownload(url);
        }];
    } else {
        startDownload(url);
    }
}

- (BOOL)shouldUseObsProxy {
    return [ZKBackend shared].isPrivateCloud && [[ZKStore shared] boolForKey:ZKKeyUseObsProxy];
}

#pragma mark - <MacleSdkDelegate> 子包

- (void)downloadSubPackage:(NSString *)appInstance
                      name:(NSString *)name
             resultHandler:(void (^)(BOOL, NSString *))resultHandler {
    ZKMinipSubPackageRequest *request = [[ZKMinipSubPackageRequest alloc] init];
    __weak typeof(self) weakSelf = self;
    [request fetchSubPackageWithName:name appInstance:appInstance success:^(NSString *downloadUrl) {
        __strong typeof(weakSelf) self = weakSelf;
        if (!self || downloadUrl.length == 0) {
            resultHandler(NO, nil);
            return;
        }

        // 代理与下载都是异步的，全程链式回调，不在主线程上阻塞等待
        void (^download)(NSString *) = ^(NSString *url) {
            [[MinipDownloader shared] download:url progress:nil success:^(NSString *temporaryPath) {
                // 子包要求返回"已就位"的路径，SDK 会直接解压
                NSString *kept = [SandboxPaths moveDownloadedFile:temporaryPath
                                                       toAppNamed:self.info.appName ?: @"minip"
                                                       instanceId:self.info.instanceId ?: appInstance];
                resultHandler(kept != nil, kept);
            } failure:^(NSError *error) {
                NSLog(@"[Zekun] sub package download failed: %@", error.localizedDescription);
                resultHandler(NO, @"");
            }];
        };

        if (![self shouldUseObsProxy]) {
            download(downloadUrl);
            return;
        }
        [self.obsProxyRequest proxyResourceUrl:downloadUrl success:^(NSString *proxiedUrl) {
            download(proxiedUrl);
        } failure:^(NSError *error) {
            NSLog(@"[Zekun] sub package proxy failed, fallback to direct: %@", error.localizedDescription);
            download(downloadUrl);
        }];
    } failure:^(NSError *error) {
        NSLog(@"[Zekun] query sub package failed: %@", error.localizedDescription);
        resultHandler(NO, @"");
    }];
}

#pragma mark - <MacleSdkDelegate> 更新检查

- (void)checkForUpdate:(NSString *)appId
           appInstance:(NSString *)instanceId
         resultHandler:(void (^)(BOOL, NSString *, NSString *, NSString *))resultHandler {
    ZKMinipLatestVersionRequest *request = [[ZKMinipLatestVersionRequest alloc] init];
    [request fetchLatestVersionWithAppId:appId success:^(ZKMinipInfo *latest) {
        BOOL hasUpdate = latest.instanceId.length
                      && ![latest.instanceId isEqualToString:instanceId ?: @""]
                      && latest.package.url.length > 0;
        if (resultHandler) {
            if (hasUpdate) {
                resultHandler(YES, latest.package.url, latest.version, latest.instanceId);
            } else {
                resultHandler(NO, @"", @"", @"");
            }
        }
    } failure:^(NSError *error) {
        NSLog(@"[Zekun] check update failed: %@", error.localizedDescription);
        if (resultHandler) {
            resultHandler(NO, @"", @"", @"");
        }
    }];
}

#pragma mark - <MacleSdkDelegate> 事件上报

- (void)onEventReport:(NSString *)appId eventName:(NSString *)eventName eventParam:(NSDictionary *)eventParam {
    [[EventReporter shared] reportEvent:appId eventName:eventName params:eventParam];
}

#pragma mark - <MacleSdkDelegate> 权限上报

- (void)reportAuthorityOperation:(NSString *)appId
                            user:(NSString *)userId
                            auth:(NSString *)authId
                        preState:(MacleAuthorityState)preState
                        curState:(MacleAuthorityState)curState {
    NSLog(@"[Zekun] authority %@ for %@: %@ -> %@",
          authId, appId, [self nameForAuthorityState:preState], [self nameForAuthorityState:curState]);
}

- (NSString *)nameForAuthorityState:(MacleAuthorityState)state {
    switch (state) {
        case ALLOW: return @"ALLOW";
        case DENY:  return @"DENY";
        default:    return @"DEFAULT";
    }
}

@end
