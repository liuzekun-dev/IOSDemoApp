//
//  EventReporter.m
//  ZekunDemo
//

#import "EventReporter.h"
#import <MacleKit/MacleSdk.h>
#import <AFNetworking/AFNetworking.h>
#import <CoreTelephony/CTTelephonyNetworkInfo.h>
#import <sys/utsname.h>

/// 每个小程序缓存一份"阶段 -> 秒"的事件表。
typedef NSMutableDictionary<NSString *, NSMutableDictionary<NSNumber *, NSDictionary *> *> ZKEventTable;

@interface EventReporter ()

@property (nonatomic, strong) ZKEventTable *events;
@property (nonatomic, strong) NSLock *lock;

@end

@implementation EventReporter

+ (instancetype)shared {
    static EventReporter *shared = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        shared = [[EventReporter alloc] initPrivate];
    });
    return shared;
}

- (instancetype)init {
    @throw [NSException exceptionWithName:@"ZKEventReporterSingleton"
                                   reason:@"请使用 +[EventReporter shared]"
                                 userInfo:nil];
}

- (instancetype)initPrivate {
    if (self = [super init]) {
        _events = [NSMutableDictionary dictionary];
        _lock = [[NSLock alloc] init];
    }
    return self;
}

#pragma mark - 对外入口

- (void)reportEvent:(NSString *)appId eventName:(NSString *)eventName params:(NSDictionary *)params {
    if (eventName.length == 0) {
        return;
    }
    ZKPerfStage stage = ZKPerfStageFromEventName(eventName);
    if (stage == ZKPerfStageUnknown) {
        return;
    }

    // 首页首帧完成 = 一次启动周期的终点，此时结算并上报
    if (stage == ZKPerfStageHomeFirstFinishRender) {
        [self settleAndReportWithAppId:appId ?: @"" finishParams:params ?: @{}];
        return;
    }

    NSString *key = appId.length ? appId : @"";
    [self.lock lock];
    NSMutableDictionary *stages = self.events[key];
    if (!stages) {
        stages = [NSMutableDictionary dictionary];
        self.events[key] = stages;
    }
    stages[@(stage)] = params ?: @{};
    [self.lock unlock];
}

- (void)clearEventsForAppId:(NSString *)appId {
    if (appId.length == 0) {
        return;
    }
    [self.lock lock];
    [self.events removeObjectForKey:appId];
    [self.lock unlock];
}

#pragma mark - 结算

/// 毫秒时间戳 -> 秒。
static NSTimeInterval ZKSeconds(NSDictionary *params) {
    id timestamp = params[@"timestamp"];
    if ([timestamp isKindOfClass:[NSNumber class]]) {
        return [timestamp doubleValue] / 1000.0;
    }
    return 0;
}

- (void)settleAndReportWithAppId:(NSString *)appId finishParams:(NSDictionary *)finishParams {
    [self.lock lock];
    NSDictionary<NSNumber *, NSDictionary *> *stages = [self.events[appId] copy];
    [self.events removeObjectForKey:appId];
    [self.lock unlock];

    if (stages.count == 0) {
        return;
    }

    NSTimeInterval click     = ZKSeconds(stages[@(ZKPerfStageClickMinip)]);
    NSTimeInterval startApp  = ZKSeconds(stages[@(ZKPerfStageStartMinip)]);
    NSTimeInterval dlStart   = ZKSeconds(stages[@(ZKPerfStageStartDownload)]);
    NSTimeInterval dlEnd     = ZKSeconds(stages[@(ZKPerfStageFinishDownload)]);
    NSTimeInterval firstLoad = ZKSeconds(stages[@(ZKPerfStageHomeFirstLoaded)]);
    NSTimeInterval renderStart = ZKSeconds(stages[@(ZKPerfStageHomeFirstStartRender)]);
    NSTimeInterval renderEnd   = ZKSeconds(finishParams);

    // 时间点缺失时用 0 表示"未知"，指标计算时跳过，避免出现负数耗时
    if (renderEnd <= 0) {
        renderEnd = [[NSDate date] timeIntervalSince1970];
    }

    ZKPerformanceSample *sample = [[ZKPerformanceSample alloc] init];
    sample.appId       = appId;
    sample.appName     = finishParams[@"appName"];
    sample.appVersion  = finishParams[@"appVersion"];
    sample.networkType = [self currentNetworkType];
    sample.deviceModel = [self deviceModel];
    sample.systemVersion = [[UIDevice currentDevice] systemVersion];
    // 上报的是运行时 SDK 版本，不是宿主 App 版本——两者用于归因时不能混用
    sample.sdkVersion  = [MacleSdk sdkVerion] ?: @"";

    NSString *path = finishParams[@"path"];

    // 1. 启动总耗时
    if (click > 0) {
        [sample.metrics addObject:[ZKPerfMetric metricWithId:@"appLaunch"
                                                  startTime:click
                                                    endTime:renderEnd
                                                   duration:(renderEnd - click) * 1000.0
                                                   pathName:path]];
    }

    // 2. 包下载耗时
    NSTimeInterval downloadDuration = 0;
    if (dlStart > 0 && dlEnd > dlStart) {
        downloadDuration = (dlEnd - dlStart) * 1000.0;
        [sample.metrics addObject:[ZKPerfMetric metricWithId:@"downloadPackage"
                                                  startTime:dlStart
                                                    endTime:dlEnd
                                                   duration:downloadDuration
                                                   pathName:nil]];
    }

    // 3. JS 注入耗时
    if (startApp > 0 && firstLoad > startApp) {
        [sample.metrics addObject:[ZKPerfMetric metricWithId:@"evaluateScript"
                                                  startTime:startApp
                                                    endTime:firstLoad
                                                   duration:(firstLoad - startApp) * 1000.0
                                                   pathName:path]];
    }

    // 4. 首屏渲染耗时
    if (renderStart > 0 && renderEnd > renderStart) {
        [sample.metrics addObject:[ZKPerfMetric metricWithId:@"firstRender"
                                                  startTime:renderStart
                                                    endTime:renderEnd
                                                   duration:(renderEnd - renderStart) * 1000.0
                                                   pathName:path]];
    }

    // 5. 纯启动耗时 = 总启动 - 下载
    if (click > 0 && downloadDuration > 0) {
        NSTimeInterval launch = (renderEnd - click) * 1000.0;
        [sample.metrics addObject:[ZKPerfMetric metricWithId:@"appLaunchExDownload"
                                                  startTime:click
                                                    endTime:renderEnd
                                                   duration:MAX(launch - downloadDuration, 0)
                                                   pathName:path]];
    }

    [sample report];

    NSLog(@"[Zekun] performance sample reported for %@: %@", appId, sample.metrics);
}

#pragma mark - 环境信息

- (NSString *)currentNetworkType {
    AFNetworkReachabilityStatus status = [AFNetworkReachabilityManager sharedManager].networkReachabilityStatus;
    switch (status) {
        case AFNetworkReachabilityStatusNotReachable: return @"NotReachable";
        case AFNetworkReachabilityStatusReachableViaWiFi: return @"Wifi";
        case AFNetworkReachabilityStatusReachableViaWWAN: {
            CTTelephonyNetworkInfo *info = [[CTTelephonyNetworkInfo alloc] init];
            NSString *radio = info.currentRadioAccessTechnology;
            if ([radio isEqualToString:CTRadioAccessTechnologyLTE]) return @"4G";
            if ([radio containsString:@"GPRS"] || [radio containsString:@"Edge"]) return @"2G";
            return @"3G";
        }
        default: return @"Unknown";
    }
}

/// 只取机器型号（iPhone15,2 这类），比维护一张 70 项的机型名表更耐得住新机型。
- (NSString *)deviceModel {
    struct utsname systemInfo;
    uname(&systemInfo);
    return [NSString stringWithCString:systemInfo.machine encoding:NSASCIIStringEncoding] ?: @"iPhone";
}

@end
