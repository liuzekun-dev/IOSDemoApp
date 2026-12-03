//
//  SandboxPaths.m
//  ZekunDemo
//

#import "SandboxPaths.h"

static NSString * const ZKCacheRootName   = @"ZekunRoot";
static NSString * const ZKRuntimeRootName = @"app";

@implementation SandboxPaths

#pragma mark - 公共根目录

+ (NSString *)cacheRootPath {
    static NSString *rootPath;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSString *tmp = NSTemporaryDirectory();
        rootPath = [tmp stringByAppendingPathComponent:ZKCacheRootName];
        [[NSFileManager defaultManager] createDirectoryAtPath:rootPath
                                  withIntermediateDirectories:YES
                                                   attributes:nil
                                                        error:nil];
    });
    return rootPath;
}

+ (NSString *)cachePathForAppNamed:(NSString *)appName {
    return [[self cacheRootPath] stringByAppendingPathComponent:appName ?: @"unknown"];
}

+ (NSString *)runtimeRootPath {
    return [[self cacheRootPath] stringByAppendingPathComponent:ZKRuntimeRootName];
}

#pragma mark - 子包落盘

+ (nullable NSString *)moveDownloadedFile:(NSString *)temporaryPath
                              toAppNamed:(NSString *)appName
                              instanceId:(NSString *)instanceId {
    if (temporaryPath.length == 0 || instanceId.length == 0) {
        return nil;
    }

    NSFileManager *fileManager = [NSFileManager defaultManager];
    NSString *appRoot = [self cachePathForAppNamed:appName];
    if (![fileManager fileExistsAtPath:appRoot]) {
        NSError *error = nil;
        [fileManager createDirectoryAtPath:appRoot
               withIntermediateDirectories:YES
                                attributes:nil
                                     error:&error];
        if (error) {
            NSLog(@"[Zekun] create cache dir failed: %@", error.localizedDescription);
            return nil;
        }
    }

    NSString *destination = [appRoot stringByAppendingPathComponent:
                             [NSString stringWithFormat:@"%@-subpkg.zip", instanceId]];
    [fileManager removeItemAtPath:destination error:nil];

    NSError *moveError = nil;
    [fileManager moveItemAtPath:temporaryPath toPath:destination error:&moveError];
    if (moveError) {
        NSLog(@"[Zekun] move sub package failed: %@", moveError.localizedDescription);
        return nil;
    }
    return destination;
}

@end
