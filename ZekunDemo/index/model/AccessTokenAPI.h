//
//  AccessTokenAPI.h
//  ZekunDemo
//
//  私有云 access token 获取 + 开发者账号登录。
//

#import <Foundation/Foundation.h>
#import <YTKNetwork/YTKNetwork.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^ZKTokenSuccess)(NSString *accessToken);
typedef void(^ZKTokenFailure)(NSError *error);

/// 私有云 OAuth（client_credentials）。
/// 客户端凭据从环境变量 ZK_OAUTH_CLIENT_ID / ZK_OAUTH_CLIENT_SECRET 读取，
/// 源码不保存任何密钥；未配置时接口直接回调失败并给出可读提示。
@interface ZKAccessTokenRequest : YTKRequest

+ (BOOL)isConfigured;

- (void)fetchWithSuccess:(ZKTokenSuccess)success failure:(ZKTokenFailure)failure;

@end

/// 开发者账号 / 密码登录，成功后把 token 写入 ZKKeyAccessToken。
@interface ZKDeveloperLoginRequest : YTKRequest

- (void)loginWithAccount:(NSString *)account
                password:(NSString *)password
                 success:(ZKTokenSuccess)success
                 failure:(ZKTokenFailure)failure;

@end

NS_ASSUME_NONNULL_END
