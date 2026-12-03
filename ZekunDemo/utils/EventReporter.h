//
//  EventReporter.h
//  ZekunDemo
//
//  收集 SDK 抛出的生命周期事件，在首页首帧完成时结算成 5 个启动指标并上报。
//

#import <Foundation/Foundation.h>
#import "PerformanceReport.h"

NS_ASSUME_NONNULL_BEGIN

@interface EventReporter : NSObject

+ (instancetype)shared;

/// SDK 通过 MacleSdkDelegate 回调进来。
/// @param appId      小程序 ID
/// @param eventName  事件名，见 ZKPerfStage 注释
/// @param params     至少包含 timestamp（毫秒）；appName/appVersion/path 可选
- (void)reportEvent:(nullable NSString *)appId
          eventName:(nullable NSString *)eventName
             params:(nullable NSDictionary *)params;

/// 手动清除某个小程序的缓存事件（例如用户删除小程序后）。
- (void)clearEventsForAppId:(NSString *)appId;

@end

NS_ASSUME_NONNULL_END
