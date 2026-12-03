//
//  AppConfig.h
//  ZekunDemo
//
//  全局配置：环境、后端地址、持久化 Key。
//
//  为什么要集中在这里：
//  原工程把 8 个后端 URL 拆成 8 个零散常量（page-query-url、dev-trial-url、
//  sub-pkg-url ...），每个都单独存进 NSUserDefaults，设置页切换环境时要逐个写回，
//  新增一个接口就得同时改 4 个地方。这里用 ZKEnvironment 一个结构体描述整套环境，
//  用 ZKBackend / ZKStore 两个单例做读写，新增字段只需改 1 处。
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

#pragma mark - 持久化 Key

/// NSUserDefaults 的 Key 全部收敛于此，避免散落成魔法字符串。
FOUNDATION_EXPORT NSString * const ZKKeyEnvironmentIndex;   // NSNumber 当前环境下标
FOUNDATION_EXPORT NSString * const ZKKeyServiceHost;        // NSString 私有云主体域名
FOUNDATION_EXPORT NSString * const ZKKeyFrameworkUrl;       // NSString 基础库下载地址
FOUNDATION_EXPORT NSString * const ZKKeyLaunchPath;         // NSString 启动小程序时跳转的页面路径
FOUNDATION_EXPORT NSString * const ZKKeyShowHomeButton;     // NSNumber 跳转后是否显示"回首页"按钮
FOUNDATION_EXPORT NSString * const ZKKeyUseObsProxy;        // NSNumber 是否经私有云 OBS 代理下载
FOUNDATION_EXPORT NSString * const ZKKeyAccessToken;        // NSString 开发者 access token
FOUNDATION_EXPORT NSString * const ZKKeyAccessTokenTime;    // NSNumber token 获取时刻（秒）
FOUNDATION_EXPORT NSString * const ZKKeyLastLaunchedApps;   // NSDictionary<appId, NSData> 最近打开的小程序
FOUNDATION_EXPORT NSString * const ZKKeyPublicAuthorization;// NSString 公有云鉴权串（由宿主登录后写入）

#pragma mark - 私有云

/// 标记当前是否走私有云后端（AppCube / OBS 代理这套）。
@interface ZKBackend : NSObject

+ (instancetype)shared;

/// 私有云主体域名，例如 http://10.0.0.10
@property (nonatomic, copy, readonly) NSString *serviceHost;

/// 当前环境是否走私有云。
@property (nonatomic, assign, readonly, getter=isPrivateCloud) BOOL privateCloud;

/// OAuth 客户端凭据从环境变量读取（ZK_OAUTH_CLIENT_ID / ZK_OAUTH_CLIENT_SECRET），
/// 源码中不含任何密钥。未配置时返回 nil。
+ (nullable NSString *)oauthClientId;
+ (nullable NSString *)oauthClientSecret;

@end

#pragma mark - 运行期存储

/// NSUserDefaults 的类型安全包装，把 read-modify-write 的重复代码收掉。
@interface ZKStore : NSObject

+ (instancetype)shared;

- (nullable NSString *)stringForKey:(NSString *)key;
- (void)setString:(nullable NSString *)value forKey:(NSString *)key;

- (BOOL)boolForKey:(NSString *)key;
- (void)setBool:(BOOL)value forKey:(NSString *)key;

- (NSInteger)integerForKey:(NSString *)key;
- (void)setInteger:(NSInteger)value forKey:(NSString *)key;

- (nullable id)objectForKey:(NSString *)key;
- (void)setObject:(nullable id)value forKey:(NSString *)key;
- (void)removeObjectForKey:(NSString *)key;

@end

#pragma mark - 环境

typedef NS_ENUM(NSInteger, ZKDeployment) {
    ZKDeploymentPublic = 0,     // 公有云，域名固定
    ZKDeploymentPrivate,        // 私有云，域名由用户在设置页填写
};

@interface ZKEnvironment : NSObject

@property (nonatomic, copy, readonly) NSString *name;
@property (nonatomic, assign, readonly) ZKDeployment deployment;

// ---- 相对路径（私有云会拼上 serviceHost 前缀前缀）----
@property (nonatomic, copy, readonly) NSString *appQueryPath;           // 搜索小程序
@property (nonatomic, copy, readonly) NSString *trialPath;              // 拉体验包
@property (nonatomic, copy, readonly) NSString *subPackagePath;         // 查子包地址
@property (nonatomic, copy, readonly) NSString *latestVersionPath;      // 查最新版本
@property (nonatomic, copy, readonly) NSString *eventReportPath;        // 性能上报
@property (nonatomic, copy, readonly) NSString *developerLoginPath;     // 开发者登录

// ---- 绝对地址（公有云专用，不跟随 serviceHost）----
@property (nonatomic, copy, readonly) NSString *jsServerUrl;            // 小程序后端服务
@property (nonatomic, copy, readonly, nullable) NSString *oauthTokenUrl; // 私有云 OAuth（公有云为 nil）
@property (nonatomic, copy, readonly, nullable) NSString *obsProxyUrl;   // 私有云 OBS 代理（公有云为 nil）

@end

/// 当前环境与接口地址的唯一出口。
@interface AppConfig : NSObject

+ (instancetype)shared;

/// 全部可选环境。
@property (nonatomic, copy, readonly) NSArray<ZKEnvironment *> *environments;

/// 当前环境（由 ZKKeyEnvironmentIndex 决定）。
@property (nonatomic, strong, readonly) ZKEnvironment *current;

/// 切换环境；会清空登录态（不同环境 token 不通用）。
- (void)selectEnvironmentAtIndex:(NSInteger)index;

// ---- 拼好的完整请求地址 ----
@property (nonatomic, copy, readonly) NSString *appQueryUrl;
@property (nonatomic, copy, readonly) NSString *trialUrl;
@property (nonatomic, copy, readonly) NSString *subPackageUrl;
@property (nonatomic, copy, readonly) NSString *latestVersionUrl;
@property (nonatomic, copy, readonly) NSString *eventReportUrl;
@property (nonatomic, copy, readonly) NSString *developerLoginUrl;
@property (nonatomic, copy, readonly) NSString *jsServerUrl;
@property (nonatomic, copy, readonly) NSString *oauthTokenUrl;
@property (nonatomic, copy, readonly) NSString *obsProxyUrl;

/// 公有云鉴权头的 Key（私有云用 accessTokenHeaderName）。
@property (nonatomic, copy, readonly) NSString *publicAuthorizationHeaderName;

/// 统一鉴权头。公有云用 Authorization，私有云用 access-token。
/// 缺 token 时不带该字段，交给服务端返回 401，避免伪造默认值。
@property (nonatomic, copy, readonly) NSDictionary<NSString *, NSString *> *authorizationHeaders;

/// 当前环境使用的 token 头 Key。
@property (nonatomic, copy, readonly) NSString *accessTokenHeaderName;

@end

NS_ASSUME_NONNULL_END
