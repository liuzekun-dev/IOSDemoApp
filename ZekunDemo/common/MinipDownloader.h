//
//  MinipDownloader.h
//  ZekunDemo
//
//  只负责"把一个 URL 下载成本地临时文件"，不关心下载的是什么。
//  小程序包、子包、基础库都走这里。
//
//  安全说明：原工程实现了 didReceiveChallenge 并**无条件**接受任何服务端证书
//  （NSURLAuthenticationChallengeUseCredential + serverTrust），等同关闭 HTTPS。
//  这里改为交给系统默认校验：只有证书链本身可信才会通过，
//  私有云自签证书请把 CA 导入设备信任链，而不是在代码里放行。
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^ZKDownloadProgress)(double progress);
typedef void(^ZKDownloadSuccess)(NSString *temporaryPath);
typedef void(^ZKDownloadFailure)(NSError *error);

@interface MinipDownloader : NSObject

+ (instancetype)shared;

/// 下载到临时文件。成功时 temporaryPath 位于 NSTemporaryDirectory()，
/// 调用方负责移动或删除，否则会被系统清理。
- (void)download:(NSString *)urlString
        progress:(nullable ZKDownloadProgress)progress
         success:(ZKDownloadSuccess)success
         failure:(ZKDownloadFailure)failure;

/// 修正服务端返回 URL 中的 %2F 与非法字符（服务端把路径分隔符转义后会导致 404）。
+ (nullable NSString *)normalizedURLString:(nullable NSString *)urlString;

@end

NS_ASSUME_NONNULL_END
