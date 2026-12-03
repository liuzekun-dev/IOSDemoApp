//
//  ObsProxyAPI.m
//  ZekunDemo
//

#import "ObsProxyAPI.h"

@interface ZKObsProxyRequest ()
@property (nonatomic, copy) NSString *resourceUrl;
@end

@implementation ZKObsProxyRequest

- (void)proxyResourceUrl:(NSString *)resourceUrl
                 success:(ZKProxySuccess)success
                 failure:(ZKProxyFailure)failure {
    self.resourceUrl = resourceUrl;

    [self startWithCompletionBlockWithSuccess:^(__kindof YTKBaseRequest *request) {
        id path = request.responseJSONObject[@"path"];
        if (![path isKindOfClass:[NSString class]] || ![(NSString *)path length]) {
            if (failure) {
                failure([NSError errorWithDomain:@"zk.proxy"
                                            code:-1
                                        userInfo:@{NSLocalizedDescriptionKey: @"代理服务未返回资源路径"}]);
            }
            return;
        }
        // 服务端返回的是资源在代理服务上的相对路径
        NSString *host = [ZKBackend shared].serviceHost;
        if (success) {
            success([host stringByAppendingString:path]);
        }
    } failure:^(__kindof YTKBaseRequest *request) {
        if (failure) {
            failure(request.error);
        }
    }];
}

- (NSString *)requestUrl {
    return [[ZKBackend shared].serviceHost stringByAppendingString:[AppConfig shared].obsProxyUrl];
}

- (YTKRequestMethod)requestMethod { return YTKRequestMethodPOST; }

- (id)requestArgument {
    return @{ @"resourceUrl": self.resourceUrl ?: @"" };
}

- (NSDictionary<NSString *, NSString *> *)requestHeaderFieldValueDictionary {
    return [AppConfig shared].authorizationHeaders;
}

- (NSInteger)cacheTimeInSeconds { return 0; }
- (BOOL)ignoreCache { return YES; }
- (NSTimeInterval)requestTimeoutInterval { return 10; }
- (YTKRequestSerializerType)requestSerializerType { return YTKRequestSerializerTypeJSON; }

@end
