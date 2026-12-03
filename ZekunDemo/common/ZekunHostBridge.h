//
//  ZekunHostBridge.h
//  ZekunDemo
//
//  宿主能力注入。
//
//  小程序运行在沙箱里，拿不到宿主的登录态、支付通道、原生页面。
//  宿主通过 MacleSdk 注册"扩展 API"和"扩展权限"，把这几类能力做成
//  小程序可调用的接口，同时保留宿主自己的授权与审计。
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface ZekunHostBridge : NSObject

/// 初始化 SDK 环境。必须在任何 SDK 调用之前执行，且只应执行一次。
+ (void)initializeSDK;

/// 注册宿主扩展权限（当前示例：支付）。
+ (void)registerAuthorities;

/// 注册宿主扩展 API。
+ (void)registerExtensionAPIs;

@end

NS_ASSUME_NONNULL_END
