//
//  MinipLauncher.h
//  ZekunDemo
//
//  小程序启动器：把「一份小程序信息」变成「屏幕上跑起来的小程序」。
//
//  它承担三件事：
//    1. 实现 SDK 的 MacleSdkDelegate，接管 下载 / 子包 / 检查更新 / 事件上报
//    2. 组织 MacleStyle（胶囊、菜单、导航栏）并调用 createMacleApp + startApp
//    3. 记录"最近打开"，供首页历史入口使用
//
//  关于宿主能力注入（扩展 API / 权限）见 ZekunHostBridge，不放在这里，
//  便于在接入指南里单独解释。
//

#import <Foundation/Foundation.h>
#import <MacleKit/MacleKit.h>
#import "MinipInfo.h"

NS_ASSUME_NONNULL_BEGIN

@interface MinipLauncher : NSObject

/// 要启动的小程序。调用 start 之前必须赋值。
@property (nonatomic, strong, null_resettable) ZKMinipInfo *info;

/// 启动。会自动判断本地是否已有包：
/// 有 -> 直接启动；没有 -> 由 SDK 走下载流程。
/// @param presenting 用于弹出小程序页面的宿主控制器
- (void)startInViewController:(UIViewController *)presenting
                      isTrial:(BOOL)isTrial
                   completion:(nullable void(^)(BOOL success, NSString *_Nullable message))completion;

@end

NS_ASSUME_NONNULL_END
