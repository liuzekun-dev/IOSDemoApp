//
//  AccessTokenAPI.m
//  ZekunDemo
//

#import "AccessTokenAPI.h"

static NSString * const ZKOAuthGrantType = @"client_credentials";

#pragma mark - 私有云 OAuth

@implementation ZKAccessTokenRequest

+ (BOOL)isConfigured {
    return [ZKBackend oauthClientId].length > 0 && [ZKBackend oauthClientSecret].length > 0;
}

- (void)fetchWithSuccess:(ZKTokenSuccess)success failure:(ZKTokenFailure)failure {
    if (![[self class] isConfigured]) {
        if (failure) {
            NSString *message = @"未配置 OAuth 客户端凭据。请在 Scheme 的环境变量中设置 "
                                "ZK_OAUTH_CLIENT_ID 与 ZK_OAUTH_CLIENT_SECRET。";
            failure([NSError errorWithDomain:@"zk.config"
                                        code:-1
                                    userInfo:@{NSLocalizedDescriptionKey: message}]);
        }
        return;
    }

    [self startWithCompletionBlockWithSuccess:^(__kindof YTKBaseRequest *request) {
        id token = request.responseJSONObject[@"access_token"];
        if ([token isKindOfClass:[NSString class]] && [token length]) {
            if (success) {
                success(token);
            }
        } else if (failure) {
            failure([NSError errorWithDomain:@"zk.oauth"
                                        code:-1
                                    userInfo:@{NSLocalizedDescriptionKey: @"OAuth 返回中没有 access_token"}]);
        }
    } failure:^(__kindof YTKBaseRequest *request) {
        if (failure) {
            failure(request.error);
        }
    }];
}

- (NSString *)requestUrl {
    return [AppConfig shared].oauthTokenUrl;
}

- (YTKRequestMethod)requestMethod { return YTKRequestMethodPOST; }

- (YTKRequestSerializerType)requestSerializerType {
    return YTKRequestSerializerTypeHTTP;
}

- (NSDictionary<NSString *, NSString *> *)requestHeaderFieldValueDictionary {
    return @{ @"Content-Type": @"application/x-www-form-urlencoded" };
}

- (id)requestArgument {
    return @{
        @"grant_type":    ZKOAuthGrantType,
        @"client_id":     [ZKBackend oauthClientId] ?: @"",
        @"client_secret": [ZKBackend oauthClientSecret] ?: @"",
    };
}

- (NSInteger)cacheTimeInSeconds { return 0; }
- (BOOL)ignoreCache { return YES; }
- (NSTimeInterval)requestTimeoutInterval { return 10; }

@end

#pragma mark - 开发者登录

@interface ZKDeveloperLoginRequest ()
@property (nonatomic, copy) NSString *account;
@property (nonatomic, copy) NSString *password;
@end

@implementation ZKDeveloperLoginRequest

- (void)loginWithAccount:(NSString *)account
                password:(NSString *)password
                 success:(ZKTokenSuccess)success
                 failure:(ZKTokenFailure)failure {
    self.account = account;
    self.password = password;

    [self startWithCompletionBlockWithSuccess:^(__kindof YTKBaseRequest *request) {
        id token = request.responseJSONObject[@"auth_token"];
        NSString *accessToken = [token isKindOfClass:[NSString class]] ? token : @"";
        if (accessToken.length) {
            [[ZKStore shared] setString:accessToken forKey:ZKKeyAccessToken];
            [[ZKStore shared] setInteger:(NSInteger)[[NSDate date] timeIntervalSince1970]
                                  forKey:ZKKeyAccessTokenTime];
        }
        if (success) {
            success(accessToken);
        }
    } failure:^(__kindof YTKBaseRequest *request) {
        if (failure) {
            failure(request.error);
        }
    }];
}

- (NSString *)requestUrl { return [AppConfig shared].developerLoginUrl; }

- (YTKRequestMethod)requestMethod { return YTKRequestMethodPOST; }

- (id)requestArgument {
    return @{
        @"account_identification": @{
            @"identification_type":  @"EMAIL",
            @"identification_value": self.account ?: @"",
        },
        @"password": self.password ?: @"",
    };
}

- (NSDictionary<NSString *, NSString *> *)requestHeaderFieldValueDictionary {
    return [AppConfig shared].authorizationHeaders;
}

- (NSInteger)cacheTimeInSeconds { return 0; }
- (BOOL)ignoreCache { return YES; }
- (NSTimeInterval)requestTimeoutInterval { return 10; }
- (YTKRequestSerializerType)requestSerializerType { return YTKRequestSerializerTypeJSON; }

@end
