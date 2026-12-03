//
//  AppConfig.m
//  ZekunDemo
//

#import "AppConfig.h"

NSString * const ZKKeyEnvironmentIndex  = @"zk.environment.index";
NSString * const ZKKeyServiceHost       = @"zk.service.host";
NSString * const ZKKeyFrameworkUrl      = @"zk.framework.url";
NSString * const ZKKeyLaunchPath        = @"zk.launch.path";
NSString * const ZKKeyShowHomeButton    = @"zk.show.home.button";
NSString * const ZKKeyUseObsProxy       = @"zk.use.obs.proxy";
NSString * const ZKKeyAccessToken       = @"zk.access.token";
NSString * const ZKKeyAccessTokenTime   = @"zk.access.token.time";
NSString * const ZKKeyLastLaunchedApps  = @"zk.last.launched.apps";
NSString * const ZKKeyPublicAuthorization = @"zk.public.authorization";

/// 私有云 OAuth 的 header / 表单字段名，两种后端统一叫 access-token。
static NSString * const ZKOAuthClientIdKey     = @"ZK_OAUTH_CLIENT_ID";
static NSString * const ZKOAuthClientSecretKey = @"ZK_OAUTH_CLIENT_SECRET";

#pragma mark - ZKStore

@implementation ZKStore

+ (instancetype)shared {
    static ZKStore *shared = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        shared = [[ZKStore alloc] initPrivate];
    });
    return shared;
}

- (instancetype)init { return [self initPrivate]; }
- (instancetype)initPrivate { return [super init]; }

- (NSUserDefaults *)defaults { return [NSUserDefaults standardUserDefaults]; }

- (nullable NSString *)stringForKey:(NSString *)key {
    id value = [[self defaults] objectForKey:key];
    return [value isKindOfClass:[NSString class]] ? value : nil;
}

- (void)setString:(nullable NSString *)value forKey:(NSString *)key {
    if (value) {
        [[self defaults] setObject:value forKey:key];
    } else {
        [[self defaults] removeObjectForKey:key];
    }
}

- (BOOL)boolForKey:(NSString *)key {
    id value = [[self defaults] objectForKey:key];
    return [value isKindOfClass:[NSNumber class]] ? [value boolValue] : NO;
}

- (void)setBool:(BOOL)value forKey:(NSString *)key {
    [[self defaults] setObject:@(value) forKey:key];
}

- (NSInteger)integerForKey:(NSString *)key {
    id value = [[self defaults] objectForKey:key];
    return [value isKindOfClass:[NSNumber class]] ? [value integerValue] : 0;
}

- (void)setInteger:(NSInteger)value forKey:(NSString *)key {
    [[self defaults] setObject:@(value) forKey:key];
}

- (nullable id)objectForKey:(NSString *)key {
    return [[self defaults] objectForKey:key];
}

- (void)setObject:(nullable id)value forKey:(NSString *)key {
    if (value) {
        [[self defaults] setObject:value forKey:key];
    } else {
        [[self defaults] removeObjectForKey:key];
    }
}

- (void)removeObjectForKey:(NSString *)key {
    [[self defaults] removeObjectForKey:key];
}

@end

#pragma mark - ZKBackend

@implementation ZKBackend

+ (instancetype)shared {
    static ZKBackend *shared = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        shared = [[ZKBackend alloc] initPrivate];
    });
    return shared;
}

- (instancetype)init { return [self initPrivate]; }
- (instancetype)initPrivate { return [super init]; }

- (NSString *)serviceHost {
    NSString *host = [[ZKStore shared] stringForKey:ZKKeyServiceHost];
    return host.length ? host : @"http://127.0.0.1:7000";
}

- (BOOL)isPrivateCloud {
    return [AppConfig shared].current.deployment == ZKDeploymentPrivate;
}

// 从环境变量读取，避免把 client_secret 提交进仓库（见 README「安全说明」）。
+ (nullable NSString *)oauthClientId {
    NSString *value = [[[NSProcessInfo processInfo] environment] objectForKey:ZKOAuthClientIdKey];
    return value.length ? value : nil;
}

+ (nullable NSString *)oauthClientSecret {
    NSString *value = [[[NSProcessInfo processInfo] environment] objectForKey:ZKOAuthClientSecretKey];
    return value.length ? value : nil;
}

+ (BOOL)isOAuthConfigured {
    return [self oauthClientId].length > 0 && [self oauthClientSecret].length > 0;
}

@end

#pragma mark - ZKEnvironment

@implementation ZKEnvironment

+ (instancetype)environmentWithName:(NSString *)name
                         deployment:(ZKDeployment)deployment
                            appQuery:(NSString *)appQuery
                               trial:(NSString *)trial
                          subPackage:(NSString *)subPackage
                       latestVersion:(NSString *)latestVersion
                         eventReport:(NSString *)eventReport
                       developerLogin:(NSString *)developerLogin
                         jsServerUrl:(NSString *)jsServerUrl
                       oauthTokenUrl:(NSString *)oauthTokenUrl
                         obsProxyUrl:(NSString *)obsProxyUrl {
    ZKEnvironment *env = [[ZKEnvironment alloc] init];
    env->_name = [name copy];
    env->_deployment = deployment;
    env->_appQueryPath = [appQuery copy];
    env->_trialPath = [trial copy];
    env->_subPackagePath = [subPackage copy];
    env->_latestVersionPath = [latestVersion copy];
    env->_eventReportPath = [eventReport copy];
    env->_developerLoginPath = [developerLogin copy];
    env->_jsServerUrl = [jsServerUrl copy];
    env->_oauthTokenUrl = [oauthTokenUrl copy];   // 私有云专用，可为 nil
    env->_obsProxyUrl = [obsProxyUrl copy];       // 私有云专用，可为 nil
    return env;
}

@end

#pragma mark - AppConfig

@implementation AppConfig

+ (instancetype)shared {
    static AppConfig *shared = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        shared = [[AppConfig alloc] init];
    });
    return shared;
}

- (NSArray<ZKEnvironment *> *)environments {
    if (!_environments) {
        _environments = @[
            // 公有云：演示环境，域名固定，可直接使用
            [ZKEnvironment environmentWithName:@"Public"
                                    deployment:ZKDeploymentPublic
                                      appQuery:@"https://127.0.0.1:8443/api/v1/miniprogram/app/page-query"
                                         trial:@"https://127.0.0.1:8443/api/v2/miniprogram/experience/query"
                                    subPackage:@"https://127.0.0.1:8443/api/v2/miniprogram/app/subpackage/query"
                                 latestVersion:@"https://127.0.0.1:8443/api/v2/miniprogram/app/latest-version"
                                   eventReport:@"https://127.0.0.1:8443/api/v1/miniprogram/report/performance"
                                developerLogin:@"https://127.0.0.1:8443/api/v1/miniprogram/account/authpwd"
                                   jsServerUrl:@"https://127.0.0.1:8443/api/minip"
                                 oauthTokenUrl:nil
                                   obsProxyUrl:nil],

            // 私有云：域名在设置页填写，路径走 serviceHost 前缀
            [ZKEnvironment environmentWithName:@"Private"
                                    deployment:ZKDeploymentPrivate
                                      appQuery:@"/macle-cloud/api/app/miniapp-management/v1/releaseApp/query"
                                         trial:@"/macle-cloud/api/app/miniapp-management/v1/trialApp/query"
                                    subPackage:@"/macle-cloud/api/app/miniapp-management/v1/subPkg/query"
                                 latestVersion:@"/macle-cloud/api/app/miniapp-management/v1/latestVersion/query"
                                   eventReport:@"/api/v1/miniprogram/report/performance"
                                developerLogin:@"/api/v1/miniprogram/account/authpwd"
                                   jsServerUrl:nil
                                 oauthTokenUrl:@"/oauth/token/query"
                                   obsProxyUrl:@"/obs/proxy"],
        ];
    }
    return _environments;
}

- (ZKEnvironment *)current {
    NSInteger index = [[ZKStore shared] integerForKey:ZKKeyEnvironmentIndex];
    if (index < 0 || index >= (NSInteger)self.environments.count) {
        index = 0;
    }
    return self.environments[index];
}

- (void)selectEnvironmentAtIndex:(NSInteger)index {
    if (index < 0 || index >= (NSInteger)self.environments.count) {
        return;
    }
    [[ZKStore shared] setInteger:index forKey:ZKKeyEnvironmentIndex];
    // 不同环境的 token 不通用，切环境后强制重新登录
    [[ZKStore shared] removeObjectForKey:ZKKeyAccessToken];
    [[ZKStore shared] setInteger:0 forKey:ZKKeyAccessTokenTime];
}

#pragma mark - 地址拼接

/// 私有云路径拼上 serviceHost；公有云直接用绝对地址。
- (NSString *)resolvePath:(NSString *)path {
    ZKEnvironment *env = self.current;
    if (env.deployment == ZKDeploymentPrivate) {
        return [[ZKBackend shared].serviceHost stringByAppendingString:path];
    }
    return path;
}

- (NSString *)appQueryUrl      { return [self resolvePath:self.current.appQueryPath]; }
- (NSString *)trialUrl         { return [self resolvePath:self.current.trialPath]; }
- (NSString *)subPackageUrl    { return [self resolvePath:self.current.subPackagePath]; }
- (NSString *)latestVersionUrl { return [self resolvePath:self.current.latestVersionPath]; }
- (NSString *)eventReportUrl   { return [self resolvePath:self.current.eventReportPath]; }
- (NSString *)developerLoginUrl{ return [self resolvePath:self.current.developerLoginPath]; }

- (NSString *)jsServerUrl {
    ZKEnvironment *env = self.current;
    if (env.jsServerUrl.length) {
        return env.jsServerUrl;
    }
    // 私有云：小程序后端与 OAuth 同源，未单独配置时回落到域名根
    return [ZKBackend shared].serviceHost;
}

- (NSString *)oauthTokenUrl  { return self.current.oauthTokenUrl ?: @""; }
- (NSString *)obsProxyUrl    { return self.current.obsProxyUrl ?: @""; }

- (NSString *)accessTokenHeaderName {
    return @"access-token";
}

- (NSString *)publicAuthorizationHeaderName {
    // 公有云的鉴权头名，接入方按自己的网关约定修改
    return @"Authorization";
}

- (NSDictionary<NSString *, NSString *> *)authorizationHeaders {
    NSMutableDictionary *headers = [NSMutableDictionary dictionaryWithObject:@"application/json"
                                                                      forKey:@"Content-Type"];
    if (self.current.deployment == ZKDeploymentPrivate) {
        // 私有云：开发者登录或 OAuth 拿到的 token，统一走 access-token 头
        NSString *token = [[ZKStore shared] stringForKey:ZKKeyAccessToken];
        if (token.length) {
            headers[self.accessTokenHeaderName] = token;
        }
    } else {
        // 公有云：宿主登录后写入的鉴权串；缺省时不发该头，由服务端决定是否 401
        NSString *auth = [[ZKStore shared] stringForKey:ZKKeyPublicAuthorization];
        if (auth.length) {
            headers[self.publicAuthorizationHeaderName] = auth;
        }
    }
    return headers;
}

@end
