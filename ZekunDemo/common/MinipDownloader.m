//
//  MinipDownloader.m
//  ZekunDemo
//

#import "MinipDownloader.h"

@interface MinipDownloader () <NSURLSessionDownloadDelegate>

@property (nonatomic, strong) NSURLSession *session;
@property (nonatomic, strong) NSMutableDictionary<NSNumber *, ZKDownloadProgress> *progressHandlers;
@property (nonatomic, strong) NSMutableDictionary<NSNumber *, ZKDownloadSuccess> *successHandlers;
@property (nonatomic, strong) NSMutableDictionary<NSNumber *, ZKDownloadFailure> *failureHandlers;
@property (nonatomic, strong) NSLock *lock;

@end

@implementation MinipDownloader

+ (instancetype)shared {
    static MinipDownloader *shared = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        shared = [[MinipDownloader alloc] initPrivate];
    });
    return shared;
}

- (instancetype)init { return [self initPrivate]; }

- (instancetype)initPrivate {
    if (self = [super init]) {
        NSURLSessionConfiguration *configuration = [NSURLSessionConfiguration defaultSessionConfiguration];
        configuration.timeoutIntervalForRequest = 30;
        configuration.timeoutIntervalForResource = 300;
        // delegate 用于拿下载进度，回调队列用主队列便于直接驱动 UI
        _session = [NSURLSession sessionWithConfiguration:configuration
                                                 delegate:self
                                            delegateQueue:[NSOperationQueue mainQueue]];
        _progressHandlers = [NSMutableDictionary dictionary];
        _successHandlers = [NSMutableDictionary dictionary];
        _failureHandlers = [NSMutableDictionary dictionary];
        _lock = [[NSLock alloc] init];
    }
    return self;
}

#pragma mark - 公开接口

+ (nullable NSString *)normalizedURLString:(nullable NSString *)urlString {
    if (urlString.length == 0) {
        return nil;
    }
    NSString *fixed = [urlString stringByReplacingOccurrencesOfString:@"%2F" withString:@"/"];
    fixed = [fixed stringByReplacingOccurrencesOfString:@"%2f" withString:@"/"];
    // 仅对确实包含非 ASCII 字符的地址做百分号编码，避免把已编码的地址二次编码
    if ([fixed canBeConvertedToEncoding:NSASCIIStringEncoding]) {
        return fixed;
    }
    return [fixed stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
}

- (void)download:(NSString *)urlString
        progress:(ZKDownloadProgress)progress
         success:(ZKDownloadSuccess)success
         failure:(ZKDownloadFailure)failure {
    NSString *normalized = [[self class] normalizedURLString:urlString];
    NSURL *url = normalized ? [NSURL URLWithString:normalized] : nil;
    if (!url || !url.scheme.length) {
        if (failure) {
            failure([NSError errorWithDomain:@"zk.download"
                                        code:-1
                                    userInfo:@{NSLocalizedDescriptionKey: @"下载地址无效"}]);
        }
        return;
    }

    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    NSURLSessionDownloadTask *task = [self.session downloadTaskWithRequest:request];

    NSNumber *taskId = @(task.taskIdentifier);
    [self.lock lock];
    if (progress) {
        self.progressHandlers[taskId] = [progress copy];
    }
    self.successHandlers[taskId] = [success copy];
    self.failureHandlers[taskId] = [failure copy] ?: ^(NSError *error) {};
    [self.lock unlock];

    NSLog(@"[Zekun] start download: %@", url.absoluteString);
    [task resume];
}

#pragma mark - 清理

- (void)finishTask:(NSURLSessionTask *)task {
    NSNumber *taskId = @(task.taskIdentifier);
    [self.lock lock];
    [self.progressHandlers removeObjectForKey:taskId];
    [self.successHandlers removeObjectForKey:taskId];
    [self.failureHandlers removeObjectForKey:taskId];
    [self.lock unlock];
}

- (ZKDownloadSuccess)successHandlerForTask:(NSURLSessionTask *)task {
    [self.lock lock];
    ZKDownloadSuccess handler = self.successHandlers[@(task.taskIdentifier)];
    [self.lock unlock];
    return handler;
}

- (ZKDownloadFailure)failureHandlerForTask:(NSURLSessionTask *)task {
    [self.lock lock];
    ZKDownloadFailure handler = self.failureHandlers[@(task.taskIdentifier)];
    [self.lock unlock];
    return handler;
}

#pragma mark - NSURLSessionDownloadDelegate

- (void)URLSession:(NSURLSession *)session
              task:(NSURLSessionTask *)task
didFinishDownloadingToURL:(NSURL *)location {
    // 这个方法返回后 location 就会被系统删除，必须同步把文件搬走
    NSString *fileName = task.originalRequest.URL.lastPathComponent ?: @"download.tmp";
    NSString *destination = [NSTemporaryDirectory() stringByAppendingPathComponent:
                             [[NSUUID UUID].UUIDString stringByAppendingPathExtension:fileName.pathExtension ?: @"tmp"]];
    NSFileManager *fileManager = [NSFileManager defaultManager];
    [fileManager removeItemAtPath:destination error:nil];

    NSError *error = nil;
    [fileManager moveItemAtURL:location toURL:[NSURL fileURLWithPath:destination] error:&error];
    if (error) {
        ZKDownloadFailure failure = [self failureHandlerForTask:task];
        if (failure) {
            failure(error);
        }
        return;
    }

    ZKDownloadSuccess success = [self successHandlerForTask:task];
    if (success) {
        success(destination);
    }
}

- (void)URLSession:(NSURLSession *)session
              task:(NSURLSessionTask *)task
didCompleteWithError:(NSError *)error {
    if (error) {
        if (error.code == NSURLErrorCancelled) {
            [self finishTask:task];
            return;
        }
        // -999 之外的真实错误才提示
        if (error.code != NSURLErrorCancelled) {
            ZKDownloadFailure failure = [self failureHandlerForTask:task];
            if (failure) {
                failure(error);
            }
        }
    }
    [self finishTask:task];
}

- (void)URLSession:(NSURLSession *)session
      downloadTask:(NSURLSessionDownloadTask *)downloadTask
      didWriteData:(int64_t)bytesWritten
 totalBytesWritten:(int64_t)totalBytesWritten
totalBytesExpectedToWrite:(int64_t)totalBytesExpectedToWrite {
    if (totalBytesExpectedToWrite <= 0) {
        return;
    }
    [self.lock lock];
    ZKDownloadProgress progress = self.progressHandlers[@(downloadTask.taskIdentifier)];
    [self.lock unlock];

    if (progress) {
        double ratio = (double)totalBytesWritten / (double)totalBytesExpectedToWrite;
        progress(MIN(MAX(ratio, 0.0), 1.0));
    }
}

#pragma mark - 证书校验

/// 不实现 didReceiveChallenge 即使用系统默认校验（证书不受信则拒绝）。
/// 这里显式写出意图，避免后人误以为"漏了实现"而补上放行逻辑。
- (void)URLSession:(NSURLSession *)session
didReceiveChallenge:(NSURLAuthenticationChallenge *)challenge
  completionHandler:(void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential * _Nullable))completionHandler {
    completionHandler(NSURLSessionAuthChallengePerformDefaultHandling, nil);
}

@end
