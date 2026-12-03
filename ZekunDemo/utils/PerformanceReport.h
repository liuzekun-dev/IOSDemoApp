//
//  PerformanceReport.h
//  ZekunDemo
//
//  小程序启动性能上报。
//
//  指标口径（与原实现保持一致）：
//    appLaunch            = 首页首帧完成 - 点击图标
//    downloadPackage      = 包下载完成 - 包下载开始
//    evaluateScript       = 首页加载完成 - 开始启动
//    firstRender          = 首页首帧完成 - 首页首帧开始
//    appLaunchExDownload  = appLaunch - downloadPackage   （纯启动耗时，剔除下载）
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// SDK 回调上报的事件名。
typedef NS_ENUM(NSInteger, ZKPerfStage) {
    ZKPerfStageUnknown = 0,
    ZKPerfStageClickMinip = 1,         // clickMiniApp
    ZKPerfStageStartMinip,             // startMiniApp
    ZKPerfStageStartDownload,          // startDownloadPack
    ZKPerfStageFinishDownload,         // finishDownloadPack
    ZKPerfStageHomeFirstLoaded,        // homepageFirstLoaded
    ZKPerfStageHomeFirstStartRender,   // homepageFirstStartRender
    ZKPerfStageHomeFirstFinishRender,  // homepageFirstFinishRender
    ZKPerfStagePageFinishLoad,         // pageFinishLoad
    ZKPerfStagePageStartRender,        // pageStartRender
    ZKPerfStagePageFinishRender,       // pageFinishRender
    ZKPerfStageMinipLoaded,            // miniAppLoaded
};

/// 上报事件名 -> 阶段；未知事件名返回 ZKPerfStageUnknown。
FOUNDATION_EXPORT ZKPerfStage ZKPerfStageFromEventName(NSString * _Nullable eventName);

#pragma mark - 上报数据

/// 单个耗时指标。
@interface ZKPerfMetric : NSObject

@property (nonatomic, copy)   NSString *metricId;
@property (nonatomic, assign) NSTimeInterval startTime;   // 秒（含小数）
@property (nonatomic, assign) NSTimeInterval endTime;
@property (nonatomic, assign) NSTimeInterval duration;    // 毫秒
@property (nonatomic, copy, nullable) NSString *pathName;

+ (instancetype)metricWithId:(NSString *)metricId
                   startTime:(NSTimeInterval)startTime
                     endTime:(NSTimeInterval)endTime
                    duration:(NSTimeInterval)duration
                    pathName:(nullable NSString *)pathName;

- (NSDictionary *)dictionaryRepresentation;

@end

/// 一次完整的上报载荷（一个小程序启动周期一条）。
@interface ZKPerformanceSample : NSObject

@property (nonatomic, copy) NSString *appId;
@property (nonatomic, copy, nullable) NSString *appName;
@property (nonatomic, copy, nullable) NSString *appVersion;
@property (nonatomic, copy) NSString *networkType;
@property (nonatomic, copy) NSString *deviceModel;
@property (nonatomic, copy) NSString *systemVersion;
@property (nonatomic, copy) NSString *sdkVersion;
@property (nonatomic, strong) NSMutableArray<ZKPerfMetric *> *metrics;

/// 转成上报接口要求的 JSON。
- (NSDictionary *)payload;

/// 异步发送。失败只打日志，不打扰用户。
- (void)report;

@end

NS_ASSUME_NONNULL_END
