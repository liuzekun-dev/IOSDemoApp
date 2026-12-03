//
//  PerformanceReport.m
//  ZekunDemo
//

#import "PerformanceReport.h"
#import <sys/utsname.h>
#import <CoreTelephony/CTTelephonyNetworkInfo.h>
#import <AFNetworking/AFNetworking.h>

static NSString * const ZKISO8601Format = @"yyyy-MM-dd'T'HH:mm:ss.SSSZ";

ZKPerfStage ZKPerfStageFromEventName(NSString * _Nullable eventName) {
    static NSDictionary<NSString *, NSNumber *> *map;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        map = @{
            @"clickMiniApp":              @(ZKPerfStageClickMinip),
            @"startMiniApp":              @(ZKPerfStageStartMinip),
            @"startDownloadPack":         @(ZKPerfStageStartDownload),
            @"finishDownloadPack":        @(ZKPerfStageFinishDownload),
            @"homepageFirstLoaded":       @(ZKPerfStageHomeFirstLoaded),
            @"homepageFirstStartRender":  @(ZKPerfStageHomeFirstStartRender),
            @"homepageFirstFinishRender": @(ZKPerfStageHomeFirstFinishRender),
            @"pageFinishLoad":            @(ZKPerfStagePageFinishLoad),
            @"pageStartRender":           @(ZKPerfStagePageStartRender),
            @"pageFinishRender":          @(ZKPerfStagePageFinishRender),
            @"miniAppLoaded":             @(ZKPerfStageMinipLoaded),
        };
    });
    NSNumber *stage = eventName ? map[eventName] : nil;
    return stage ? (ZKPerfStage)stage.integerValue : ZKPerfStageUnknown;
}

#pragma mark - ZKPerfMetric

@implementation ZKPerfMetric

+ (instancetype)metricWithId:(NSString *)metricId
                   startTime:(NSTimeInterval)startTime
                     endTime:(NSTimeInterval)endTime
                    duration:(NSTimeInterval)duration
                    pathName:(nullable NSString *)pathName {
    ZKPerfMetric *metric = [[ZKPerfMetric alloc] init];
    metric.metricId = metricId;
    metric.startTime = startTime;
    metric.endTime = endTime;
    metric.duration = duration;
    metric.pathName = pathName;
    return metric;
}

static NSString *ZKFormatDate(NSTimeInterval timestamp) {
    if (timestamp <= 0) {
        return @"";
    }
    static NSDateFormatter *formatter;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        formatter = [[NSDateFormatter alloc] init];
        formatter.dateFormat = ZKISO8601Format;
        formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    });
    return [formatter stringFromDate:[NSDate dateWithTimeIntervalSince1970:timestamp]];
}

- (NSDictionary *)dictionaryRepresentation {
    return @{
        @"event_id":         self.metricId,
        @"event_occur_time": ZKFormatDate(self.startTime),
        @"event_end_time":   ZKFormatDate(self.endTime),
        @"cost_time":        @((NSInteger)llround(self.duration)),
        @"path_name":        self.pathName ?: @"",
    };
}

@end

#pragma mark - ZKPerformanceSample

@implementation ZKPerformanceSample

- (instancetype)init {
    if (self = [super init]) {
        _metrics = [NSMutableArray array];
    }
    return self;
}

- (NSDictionary *)payload {
    NSMutableArray *events = [NSMutableArray arrayWithCapacity:self.metrics.count];
    for (ZKPerfMetric *metric in self.metrics) {
        [events addObject:[metric dictionaryRepresentation]];
    }

    NSDate *now = [NSDate date];
    NSTimeInterval milliseconds = [now timeIntervalSince1970] * 1000.0;

    static NSDateFormatter *formatter;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        formatter = [[NSDateFormatter alloc] init];
        formatter.dateFormat = ZKISO8601Format;
        formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    });

    return @{
        @"report_id":   [NSString stringWithFormat:@"%lx%.0f", (unsigned long)[self hash], milliseconds],
        @"report_time": [formatter stringFromDate:now],
        @"device_info": @{
            @"device_name":  self.deviceModel,
            @"device_model": self.systemVersion,
            @"device_brand": @"Apple",
            @"system":       self.sdkVersion,
        },
        @"data": @[ @{
            @"network_info": @{ @"network_type": self.networkType },
            @"mini_app": @{
                @"mini_app_id":      self.appId ?: @"",
                @"mini_app_name":    self.appName ?: @"",
                @"mini_app_version": self.appVersion ?: @"",
            },
            @"event_properties": events,
        } ],
    };
}

- (void)report {
    NSURL *url = [NSURL URLWithString:[AppConfig shared].eventReportUrl];
    if (!url) {
        return;
    }
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    request.HTTPMethod = @"POST";
    request.timeoutInterval = 10;
    request.HTTPBody = [NSJSONSerialization dataWithJSONObject:[self payload] options:0 error:nil];

    for (NSString *key in [AppConfig shared].authorizationHeaders) {
        [request setValue:[AppConfig shared].authorizationHeaders[key] forHTTPHeaderField:key];
    }

    [[[NSURLSession sharedSession] dataTaskWithRequest:request
                                    completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if (error) {
            NSLog(@"[Zekun] performance report failed: %@", error.localizedDescription);
        }
    }] resume];
}

@end
