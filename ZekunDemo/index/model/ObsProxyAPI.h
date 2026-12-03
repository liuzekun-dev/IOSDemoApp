//
//  ObsProxyAPI.h
//  ZekunDemo
//
//  私有云场景下，小程序包不在公网可访问的地址上，
//  需要先向私有云申请一个代理地址，再由宿主去下载。
//

#import <Foundation/Foundation.h>
#import <YTKNetwork/YTKNetwork.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^ZKProxySuccess)(NSString *proxiedUrl);
typedef void(^ZKProxyFailure)(NSError *error);

@interface ZKObsProxyRequest : YTKRequest

/// 把资源原始地址换成可下载的代理地址。
- (void)proxyResourceUrl:(NSString *)resourceUrl
                 success:(ZKProxySuccess)success
                 failure:(ZKProxyFailure)failure;

@end

NS_ASSUME_NONNULL_END
