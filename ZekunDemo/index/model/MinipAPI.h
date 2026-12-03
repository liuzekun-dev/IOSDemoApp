//
//  MinipAPI.h
//  ZekunDemo
//
//  小程序列表 / 体验包 / 子包 / 最新版本 四个查询接口。
//  全部基于 YTKNetwork，地址与鉴权头统一由 AppConfig 提供。
//

#import <Foundation/Foundation.h>
#import <YTKNetwork/YTKNetwork.h>
#import "MinipInfo.h"

NS_ASSUME_NONNULL_BEGIN

typedef void(^ZKMinipPageSuccess)(ZKMinipPage *page, BOOL hasMore);
typedef void(^ZKMinipSuccess)(ZKMinipInfo *_Nullable info);
typedef void(^ZKSubPackageSuccess)(NSString * _Nullable downloadUrl);
typedef void(^ZKRequestFailure)(NSError *error);

/// 分页大小，供"加载更多"计算 hasMore。
FOUNDATION_EXPORT const NSInteger ZKMinipPageSize;

#pragma mark - 列表 / 分页

@interface ZKMinipSearchRequest : YTKRequest

/// 从第 1 页重新查询。
- (void)searchWithKeyword:(NSString *)keyword
                  success:(ZKMinipPageSuccess)success
                  failure:(ZKRequestFailure)failure;

/// 拉取下一页。首次调用 search 之前无效。
- (void)loadNextPageWithSuccess:(ZKMinipPageSuccess)success
                        failure:(ZKRequestFailure)failure;

/// 扫码得到的 URL 可直接透传给服务端，此时忽略 keyword。
@property (nonatomic, copy, nullable) NSString *scanUrl;

/// 重置分页游标（换关键词 / 扫码时调用）。
- (void)resetPaging;

@end

#pragma mark - 体验包

@interface ZKMinipTrialRequest : YTKRequest

- (void)fetchTrialWithAppId:(NSString *)appId
                    version:(NSString *)version
                    success:(ZKMinipSuccess)success
                    failure:(ZKRequestFailure)failure;

@end

#pragma mark - 子包

@interface ZKMinipSubPackageRequest : YTKRequest

- (void)fetchSubPackageWithName:(NSString *)name
                    appInstance:(NSString *)instanceId
                        success:(ZKSubPackageSuccess)success
                        failure:(ZKRequestFailure)failure;

@end

#pragma mark - 最新版本

@interface ZKMinipLatestVersionRequest : YTKRequest

- (void)fetchLatestVersionWithAppId:(NSString *)appId
                            success:(ZKMinipSuccess)success
                            failure:(ZKRequestFailure)failure;

@end

NS_ASSUME_NONNULL_END
