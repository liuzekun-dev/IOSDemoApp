//
//  SandboxPaths.h
//  ZekunDemo
//
//  沙盒路径工具。只管理"宿主自己的"路径：
//  - 子包下载的临时缓存目录
//  - 运行实例目录（用于设置页展示）
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface SandboxPaths : NSObject

/// 子包缓存根目录：<tmp>/ZekunRoot
+ (NSString *)cacheRootPath;

/// 某个小程序子包的缓存目录：<tmp>/ZekunRoot/<appName>
+ (NSString *)cachePathForAppNamed:(NSString *)appName;

/// 运行时实例根目录：<tmp>/ZekunRoot/app
+ (NSString *)runtimeRootPath;

/// 把已下载的临时文件搬进子包缓存目录，返回最终路径；失败返回 nil。
+ (nullable NSString *)moveDownloadedFile:(NSString *)temporaryPath
                              toAppNamed:(NSString *)appName
                              instanceId:(NSString *)instanceId;

@end

NS_ASSUME_NONNULL_END
