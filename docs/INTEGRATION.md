# 接入指南：把小程序运行时嵌入你的 App

本文说明如何在自己的 iOS 工程中接入小程序运行时，并实现一个可用的启动器（Launcher）。
内容从 `ZekunDemo` 抽象而来，但**不依赖 Demo 的任何界面代码**，可直接用于生产工程。

---

## 1. 你需要实现什么

把小程序跑起来，宿主至少要实现 5 件事：

```
┌─────────────────────────────────────────────────────────┐
│ 1. SDK 初始化      一次性配置运行参数                     │
│ 2. 注册扩展能力    把宿主能力暴露给小程序（可选但常见）    │
│ 3. 实现 Delegate   下载 / 子包 / 更新 / 事件 / 权限        │
│ 4. 组装并启动      构造 MacleAppInfo + MacleStyle         │
│ 5. 生命周期管理    运行中实例、停止、清数据               │
└─────────────────────────────────────────────────────────┘
```

---

## 2. 准备 SDK

SDK 以 framework 形式分发。把产物放在工程根目录：

```
YourApp/
├── Vendor/
│   └── MacleKit/
│       ├── MacleKit.podspec
│       └── MacleKit.framework/
└── Podfile
```

`Podfile`：

```ruby
target 'YourApp' do
  use_frameworks!
  pod 'MacleKit', :path => 'Vendor/MacleKit'
end
```

> **真机限制**：SDK 含 arm64 设备切片，模拟器无法链接。请直接真机调试。

---

## 3. Step 1 — 初始化 SDK

**必须早于任何 SDK 调用，且全局只执行一次。**

```objc
static dispatch_once_t onceToken;
dispatch_once(&onceToken, ^{
    NSMutableDictionary *options = [NSMutableDictionary dictionary];
    options[@"maxRunningAppsNum"]  = @(10);          // 同时运行的小程序上限
    options[@"allowInvalidSSLCert"] = @(NO);         // 生产必须为 NO
    options[@"enableLog"]           = @(NO);
    options[@"serviceOrigin"]       = @"https://your-server.example.com";

    [MacleSdk initSdkEnvironmentWithOptions:options];
});
```

| 参数 | 建议值 | 说明 |
|---|---|---|
| `maxRunningAppsNum` | 5–10 | 越大内存占用越高，按设备档次调 |
| `allowInvalidSSLCert` | `NO` | 放开等于关闭 HTTPS 校验，仅在封闭内网调试期临时开启 |
| `enableLog` | Debug `YES` / Release `NO` | 日志会显著影响启动性能 |
| `serviceOrigin` | 你的后端 | 小程序内部网络请求的基准地址 |

---

## 4. Step 2 — 注册扩展能力（可选）

宿主能力不能被小程序直接访问，需要通过「扩展 API」和「扩展权限」暴露。

### 4.1 扩展权限

用于需要用户授权的敏感操作（支付、位置、通讯录等）。

```objc
MacleAuthorityScope *payment =
    [[MacleAuthorityScope alloc] initAuthWithId:@"Payment"
                                           name:@"支付权限"
                                           type:PERMISSION
                                    description:@"用于在小程序内完成下单支付"];
[MacleSdk registerExternAuthority:payment];
```

### 4.2 扩展 API

```objc
[MacleSdk registerExternApi:@"getServerUrl"
                    handler:^(id dataParam, UIViewController *VC, MacleApiReqCallback callback) {
    if (callback) {
        callback(0, @{ @"url": @"https://api.your-server.com" });
    }
}];
```

**在扩展 API 中同时校验权限**：

```objc
[MacleSdk registerExternApi:@"startPay"
                    handler:^(id dataParam, UIViewController *VC, MacleApiReqCallback callback) {
    [MacleSdk checkAuthority:@"Payment" allowHandler:^{
        // 宿主自己的支付流程，完成后把结果回给小程序
        callback(0, @{ @"token": @"...", @"tradeType": @"..." });
    } denyHandler:^{
        callback(-1, @{ @"res": @"用户未授予支付权限" });
    }];
}];
```

### 4.3 安全红线

| 禁止 | 原因 |
|---|---|
| 在扩展 API 中回传用户明文凭证 | 小程序侧可被逆向 |
| 在扩展 API 中返回硬编码 token | 等同于把密钥发布出去 |
| 用扩展 API 绕过宿主的鉴权 | 小程序沙箱的边界就失去意义了 |

正确做法：**扩展 API 只返回短期、最小权限的令牌**，由宿主服务端签发。

---

## 5. Step 3 — 实现 Delegate

启动器需要实现 `MacleSdkDelegate`。各方法都是**宿主必须回调 `resultHandler`**，否则小程序会卡在加载态。

```objc
@interface YourLauncher () <MacleSdkDelegate>
@property (nonatomic, strong) YourMinipInfo *info;
@end
```

### 5.1 下载小程序包

SDK 把包地址交给你，由宿主决定怎么下（是否走代理、是否重试、是否断点续传）。

```objc
- (void)download:(NSString *)url resultHandler:(void (^)(BOOL, NSString *))resultHandler {
    // 1. URL 修正：服务端对路径做了转义会导致 404
    NSString *fixed = [url stringByReplacingOccurrencesOfString:@"%2F" withString:@"/"];
    fixed = [fixed stringByReplacingOccurrencesOfString:@"%2f" withString:@"/"];

    // 2. 以代理方式下载，成功后把临时文件路径交给 SDK
    [[YourDownloader shared] download:fixed success:^(NSString *temporaryPath) {
        resultHandler(YES, temporaryPath);
    } failure:^(NSError *error) {
        resultHandler(NO, nil);
    }];
}
```

**两个必须注意的坑**

1. `NSURLSessionDownloadTask` 的 `didFinishDownloadingToURL:` 返回后**系统会立刻删除**那个临时文件。必须在回调内同步 `moveItemAtURL` 到自己的临时目录，再把新路径返回给 SDK。
2. 不要在这里自己解压。SDK 拿到路径后会走自己的解压、校验、落盘流程。宿主只需要交出一个**存在的 zip 文件路径**。

### 5.2 子包

```objc
- (void)downloadSubPackage:(NSString *)appInstance
                      name:(NSString *)name
             resultHandler:(void (^)(BOOL, NSString *))resultHandler {
    // 1. 先向服务端查询子包地址
    [[YourAPI shared] querySubPackage:name instance:appInstance success:^(NSString *url) {
        // 2. 下载
        [[YourDownloader shared] download:url success:^(NSString *temporaryPath) {
            // 3. 搬到稳定位置（SDK 会直接解压这个文件）
            NSString *kept = [YourPaths move:temporaryPath toApp:appInstance];
            resultHandler(kept != nil, kept);
        } failure:^(NSError *error) {
            resultHandler(NO, @"");
        }];
    } failure:^(NSError *error) {
        resultHandler(NO, @"");
    }];
}
```

`resultHandler` 的第二个参数是**文件路径**，不是 URL，也不是错误描述。

### 5.3 检查更新

```objc
- (void)checkForUpdate:(NSString *)appId
           appInstance:(NSString *)instanceId
         resultHandler:(void (^)(BOOL, NSString *, NSString *, NSString *))resultHandler {
    [[YourAPI shared] latestVersion:appId success:^(YourMinipInfo *latest) {
        BOOL hasUpdate = ![latest.instanceId isEqualToString:instanceId];
        if (hasUpdate) {
            resultHandler(YES, latest.package.url, latest.version, latest.instanceId);
        } else {
            resultHandler(NO, @"", @"", @"");
        }
    } failure:^(NSError *error) {
        // 检查失败不能阻断启动，按"无更新"处理
        resultHandler(NO, @"", @"", @"");
    }];
}
```

> 网络异常时务必返回 `NO`，否则用户会卡在更新检查上无法进入小程序。

### 5.4 事件上报

```objc
- (void)onEventReport:(NSString *)appId
            eventName:(NSString *)eventName
           eventParam:(NSDictionary *)eventParam {
    [[YourEventReporter shared] reportEvent:appId eventName:eventName params:eventParam];
}
```

事件名与指标口径见 [SEQUENCE.md](./SEQUENCE.md) 第 6 节。

### 5.5 权限变更上报

```objc
- (void)reportAuthorityOperation:(NSString *)appId
                            user:(NSString *)userId
                            auth:(NSString *)authId
                        preState:(MacleAuthorityState)preState
                        curState:(MacleAuthorityState)curState {
    // 用于合规审计：谁、在什么时候、把哪个权限从什么状态改成了什么
}
```

---

## 6. Step 4 — 组装并启动

```objc
- (void)startInViewController:(UIViewController *)presenting
                         info:(YourMinipInfo *)info
                      isTrial:(BOOL)isTrial
                   completion:(void (^)(BOOL, NSString *))completion {

    MacleAppInfo *appInfo = [[MacleAppInfo alloc] initWithAppId:info.appId
                                                        appName:info.appName
                                                     appVersion:info.version
                                                     instanceId:info.instanceId];
    appInfo.setAppLogoUrl(info.logoUrl)
           .setUserId([YourSession currentUserId])
           .setAppUrl(info.packageUrl)
           .setIsTrial(isTrial)
           .setStyle([self buildStyle])
           .setLaunchPath(nil)                              // nil = 打开首页
           .setPageSetting(@{ @"showHomeButton": @YES });

    id<MacleAppProtocol> app = [MacleSdk createMacleApp:appInfo];
    [app startApp:presenting completion:^(BOOL success, NSString *msg) {
        completion(success, msg);
    }];
}
```

### 字段含义

| 字段 | 必填 | 说明 |
|---|---|---|
| `appId` | ✅ | 小程序唯一标识 |
| `appName` | ✅ | 用于沙箱目录隔离，换名字等于换存储空间 |
| `appVersion` | ✅ | 展示用版本号 |
| `instanceId` | ✅ | **版本唯一标识**，更新检查依赖它 |
| `appLogoUrl` | | 胶囊菜单等处展示 |
| `userId` | | 同一小程序多用户数据隔离的依据，不填视为匿名 |
| `appUrl` | | 包地址；本地已有包时不用于下载 |
| `isTrial` | | 体验版标记，影响缓存目录与统计 |
| `launchPath` | | 启动时直接跳转的页面路径，正常启动传 `nil` |
| `pageSetting` | | 如 `showHomeButton`：跳转后是否显示回首页按钮 |

### 样式定制

```objc
- (MacleStyle *)buildStyle {
    MacleStyle *style = [MacleStyle new];

    // 胶囊按钮
    style.capsuleShow = YES;
    style.capsuleStyle.capsuleMenuIconImage  = [UIImage imageNamed:@"menu"];
    style.capsuleStyle.capsuleCloseIconImage = [UIImage imageNamed:@"close"];

    // 按小程序页面主题切换两套胶囊样式
    style.capsuleStyleMap = @{
        @"light": lightCapsuleStyle,
        @"dark":  darkCapsuleStyle,
    };

    // 下拉菜单：宿主可注入自己的功能项
    style.menus = @[ [YourMenuSettings new], [YourMenuFeedback new] ];

    // 导航栏
    MacleNaviStyle *navi = [MacleNaviStyle new];
    navi.naviBackImage = [UIImage systemImageNamed:@"chevron.backward"];
    style.naviStyle = navi;

    return style;
}
```

自定义菜单项只要实现 `MacleMenuItemProtocol`：

```objc
@interface YourMenuSettings : NSObject <MacleMenuItemProtocol>
@end

@implementation YourMenuSettings
- (void)macleMenuItem:(id<MacleMenuItemProtocol>)menu
   didClickWithAppId:(NSString *)appId
     presentAction:(void (^)(UIViewController *))present {
    present([[YourSettingsVC alloc] init]);   // SDK 负责把它推入小程序栈
}
- (UIImage *)macleMenuItemIcon  { return [UIImage imageNamed:@"settings"]; }
- (NSString *)macleMenuItemTitle { return @"设置"; }
@end
```

---

## 7. Step 5 — 生命周期管理

```objc
// 查询运行中的实例
NSArray<MacleAppSnapshot *> *running = [MacleSdk getRunningApps];

// 停止指定小程序（needClearData: YES 会清空其本地存储）
[MacleSdk stopAppWithAppIdList:@[ appId ] needClearData:NO];

// 停止全部
[MacleSdk stopAllApps:NO];

// 判断本地是否已有某个版本的包（用于跳过下载）
BOOL exists = [MacleSdk isExsitApp:appId appInstance:instanceId];

// 屏幕方向：交给 SDK，小程序可自行锁定横屏
- (UIInterfaceOrientationMask)application:(UIApplication *)application
    supportedInterfaceOrientationsForWindow:(UIWindow *)window {
    return [MacleSdk supportOrientation];
}
```

---

## 8. 上线前检查清单

- [ ] `allowInvalidSSLCert` 为 `NO`
- [ ] 工程未保留任何 `NSURLAuthenticationChallenge` 的无条件放行
- [ ] `Info.plist` 的 `NSAllowsArbitraryLoads` 为 `false`
- [ ] 所有扩展 API 不返回用户明文凭证或硬编码密钥
- [ ] 敏感扩展 API 已通过 `checkAuthority` 做权限校验
- [ ] `checkForUpdate:` 在网络异常时返回"无更新"
- [ ] `download:` 的 `resultHandler` 在所有分支都会被调用
- [ ] 下载临时文件在 `didFinishDownloadingToURL:` 内同步转移
- [ ] `enableLog` 在 Release 构建中为 `NO`
- [ ] 子包 / 包缓存目录有清理策略（避免沙盒无限增长）

---

## 9. 与原 Demo 的差异

本工程在整理过程中修正了以下问题，接入方请以本工程为准：

| 原问题 | 本工程的处理 |
|---|---|
| OAuth `client_secret` 明文写在源码里 | 改为从环境变量读取，未配置时明确报错 |
| 分页写成 `pageNumber = +1`（一元加），永远拉第一页 | 改为 `+= 1`，失败时回退页码 |
| 无条件接受任何服务端 TLS 证书 | 改为系统默认校验 |
| 登录弹窗「直接扫码」按钮并未真正登录 | 改为「暂不登录」，并显式处理无 token 分支 |
| `isAppcubeServer` 用字符串指针比较，恒为同一分支 | 删除该分支，按环境枚举判断 |
| 下载回调里直接用 `location.path`（文件可能已被删除） | 在回调内同步转移文件 |
| 为空 URL 发起请求、全工程忽略 SSL、大量 `TODO` 硬编码 | 全部收敛到 `AppConfig` |

---

## 10. 参考实现

| 内容 | 文件 |
|---|---|
| 启动器完整实现 | `ZekunDemo/common/MinipLauncher.m` |
| 下载器 | `ZekunDemo/common/MinipDownloader.m` |
| 扩展能力注册 | `ZekunDemo/common/ZekunHostBridge.m` |
| 配置与环境 | `ZekunDemo/config/AppConfig.m` |
| 完整调用时序 | [SEQUENCE.md](./SEQUENCE.md) |
