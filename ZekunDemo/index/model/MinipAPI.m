//
//  MinipAPI.m
//  ZekunDemo
//

#import "MinipAPI.h"

const NSInteger ZKMinipPageSize = 10;

/// 所有请求共用的基类：地址、超时、缓存、鉴权头在这里一次写清。
@interface ZKCloudRequest : YTKRequest
@end

@implementation ZKCloudRequest

- (YTKRequestMethod)requestMethod      { return YTKRequestMethodPOST; }
- (NSInteger)cacheTimeInSeconds        { return 0; }
- (BOOL)ignoreCache                    { return YES; }
- (NSTimeInterval)requestTimeoutInterval { return 10; }
- (YTKRequestSerializerType)requestSerializerType { return YTKRequestSerializerTypeJSON; }

- (NSDictionary<NSString *, NSString *> *)requestHeaderFieldValueDictionary {
    return [AppConfig shared].authorizationHeaders;
}

@end

/// 把 YTK 的错误对象转换成带服务端 message 的 NSError。
static NSError *ZKServerError(YTKBaseRequest *request) {
    id response = request.responseJSONObject;
    if ([response isKindOfClass:[NSDictionary class]]) {
        NSString *message = response[@"resultMsg"]
                         ?: response[@"message"]
                         ?: response[@"msg"];
        NSString *code = response[@"resultCode"] ?: response[@"type"] ?: request.error.domain;
        if ([message isKindOfClass:[NSString class]] && message.length) {
            return [NSError errorWithDomain:code ?: @"zk.remote"
                                       code:request.error.code
                                   userInfo:@{NSLocalizedDescriptionKey: message}];
        }
    }
    return request.error ?: [NSError errorWithDomain:@"zk.remote"
                                                code:-1
                                            userInfo:@{NSLocalizedDescriptionKey: @"请求失败，请稍后重试"}];
}

#pragma mark - 列表 / 分页

@interface ZKMinipSearchRequest ()

@property (nonatomic, copy) NSString *keyword;
@property (nonatomic, assign) NSInteger pageNumber;
@property (nonatomic, assign) BOOL loading;

@end

@implementation ZKMinipSearchRequest

- (instancetype)init {
    if (self = [super init]) {
        _pageNumber = 0;
    }
    return self;
}

- (void)resetPaging {
    self.pageNumber = 0;
}

- (void)searchWithKeyword:(NSString *)keyword
                  success:(ZKMinipPageSuccess)success
                  failure:(ZKRequestFailure)failure {
    if (self.loading) {
        return;
    }
    self.keyword = keyword;
    self.pageNumber = 1;
    [self executeWithSuccess:success failure:failure];
}

- (void)loadNextPageWithSuccess:(ZKMinipPageSuccess)success
                        failure:(ZKRequestFailure)failure {
    if (self.loading) {
        return;
    }
    // 注意：这里必须是 += 1。原工程写成 `self.pageNumber = +1;`（一元加），
    // 页码永远是 1，上拉"加载更多"实际一直在拉第一页。
    self.pageNumber += 1;
    [self executeWithSuccess:success failure:failure];
}

- (void)executeWithSuccess:(ZKMinipPageSuccess)success failure:(ZKRequestFailure)failure {
    self.loading = YES;

    __weak typeof(self) weakSelf = self;
    [self startWithCompletionBlockWithSuccess:^(__kindof YTKBaseRequest *request) {
        __strong typeof(weakSelf) self = weakSelf;
        if (!self) { return; }
        self.loading = NO;
        ZKMinipPage *page = [ZKMinipPage fromCloudJSON:request.responseJSONObject];
        if (!page) {
            if (failure) {
                failure([NSError errorWithDomain:@"zk.parse"
                                            code:-1
                                        userInfo:@{NSLocalizedDescriptionKey: @"返回数据格式异常"}]);
            }
            return;
        }
        if (success) {
            NSInteger loaded = (NSInteger)(self.pageNumber - 1) * ZKMinipPageSize + (NSInteger)page.appInfos.count;
            BOOL hasMore = loaded > 0 && loaded < page.totalCount && page.appInfos.count >= ZKMinipPageSize;
            success(page, hasMore);
        }
    } failure:^(__kindof YTKBaseRequest *request) {
        __strong typeof(weakSelf) self = weakSelf;
        if (!self) { return; }
        self.loading = NO;
        // 失败后回退一页，下次重试仍从同一页拉取
        if (self.pageNumber > 1) {
            self.pageNumber -= 1;
        }
        if (failure) {
            failure(ZKServerError(request));
        }
    }];
}

- (NSString *)requestUrl {
    if (self.scanUrl.length) {
        NSString *url = self.scanUrl;
        self.scanUrl = nil;   // 只生效一次
        return url;
    }
    return [AppConfig shared].appQueryUrl;
}

- (id)requestArgument {
    if ([ZKBackend shared].isPrivateCloud) {
        return @{
            @"mappName": self.keyword ?: @"",
            @"page":     @(self.pageNumber),
            @"pageSize": @(ZKMinipPageSize),
        };
    }
    return @{
        @"app_name":    self.keyword ?: @"",
        @"page_number": @(self.pageNumber),
        @"page_size":   @(ZKMinipPageSize),
    };
}

@end

#pragma mark - 体验包

@interface ZKMinipTrialRequest ()
@property (nonatomic, copy) NSString *appId;
@property (nonatomic, copy) NSString *version;
@end

@implementation ZKMinipTrialRequest

- (void)fetchTrialWithAppId:(NSString *)appId
                    version:(NSString *)version
                    success:(ZKMinipSuccess)success
                    failure:(ZKRequestFailure)failure {
    self.appId = appId;
    self.version = version;

    [self startWithCompletionBlockWithSuccess:^(__kindof YTKBaseRequest *request) {
        NSDictionary *json = request.responseJSONObject;
        // 公有云包一层 app_info，私有云包一层 data
        ZKMinipInfo *info = [ZKMinipInfo fromCloudJSON:json[@"app_info"] ?: json];
        if (success) {
            success(info);
        }
    } failure:^(__kindof YTKBaseRequest *request) {
        NSError *error = ZKServerError(request);
        // 凭证失效时清掉本地 token，让用户重新登录
        if ([error.domain isEqualToString:@"invalid.cert.identity"]) {
            [[ZKStore shared] removeObjectForKey:ZKKeyAccessToken];
            [[ZKStore shared] setInteger:0 forKey:ZKKeyAccessTokenTime];
        }
        if (failure) {
            failure(error);
        }
    }];
}

- (NSString *)requestUrl { return [AppConfig shared].trialUrl; }

- (id)requestArgument {
    if ([ZKBackend shared].isPrivateCloud) {
        return @{ @"mappId": self.appId ?: @"", @"version": self.version ?: @"" };
    }
    return @{ @"app_id": self.appId ?: @"", @"version": self.version ?: @"" };
}

- (NSDictionary<NSString *, NSString *> *)requestHeaderFieldValueDictionary {
    NSMutableDictionary *headers = [[super requestHeaderFieldValueDictionary] mutableCopy];
    // 私有云：token 已由基类以 access-token 头发送，无需重复设置。
    if (![ZKBackend shared].isPrivateCloud) {
        // 公有云的体验包接口用开发者 token（NTK）鉴权
        headers[@"NTK"] = [[ZKStore shared] stringForKey:ZKKeyAccessToken] ?: @"";
    }
    return headers;
}

@end

#pragma mark - 子包

@interface ZKMinipSubPackageRequest ()
@property (nonatomic, copy) NSString *name;
@property (nonatomic, copy) NSString *instanceId;
@end

@implementation ZKMinipSubPackageRequest

- (void)fetchSubPackageWithName:(NSString *)name
                    appInstance:(NSString *)instanceId
                        success:(ZKSubPackageSuccess)success
                        failure:(ZKRequestFailure)failure {
    self.name = name;
    self.instanceId = instanceId;

    [self startWithCompletionBlockWithSuccess:^(__kindof YTKBaseRequest *request) {
        NSDictionary *json = request.responseJSONObject;
        ZKMinipInfo *info = [ZKMinipInfo fromCloudJSON:json[@"sub_info"] ?: json];
        if (success) {
            success(info.package.url);
        }
    } failure:^(__kindof YTKBaseRequest *request) {
        if (failure) {
            failure(ZKServerError(request));
        }
    }];
}

- (NSString *)requestUrl { return [AppConfig shared].subPackageUrl; }

- (id)requestArgument {
    if ([ZKBackend shared].isPrivateCloud) {
        return @{ @"mappVersionId": self.instanceId ?: @"", @"root": self.name ?: @"" };
    }
    return @{ @"instance_id": self.instanceId ?: @"", @"name": self.name ?: @"" };
}

@end

#pragma mark - 最新版本

@interface ZKMinipLatestVersionRequest ()
@property (nonatomic, copy) NSString *appId;
@end

@implementation ZKMinipLatestVersionRequest

- (void)fetchLatestVersionWithAppId:(NSString *)appId
                            success:(ZKMinipSuccess)success
                            failure:(ZKRequestFailure)failure {
    self.appId = appId;

    [self startWithCompletionBlockWithSuccess:^(__kindof YTKBaseRequest *request) {
        NSDictionary *json = request.responseJSONObject;
        if (success) {
            success([ZKMinipInfo fromCloudJSON:json[@"data"] ?: json]);
        }
    } failure:^(__kindof YTKBaseRequest *request) {
        if (failure) {
            failure(ZKServerError(request));
        }
    }];
}

- (NSString *)requestUrl { return [AppConfig shared].latestVersionUrl; }

- (id)requestArgument {
    NSString *key = [ZKBackend shared].isPrivateCloud ? @"mappId" : @"app_id";
    return @{ key: self.appId ?: @"" };
}

@end
