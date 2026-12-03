//
//  ZekunMenuItems.h
//  ZekunDemo
//
//  小程序下拉菜单里的自定义功能项。
//
//  SDK 的 MacleStyle.menus 接受任何实现 MacleMenuItemProtocol 的对象。
//  宿主把「打开设置」「回传数据」这类宿主能力挂在这里，用户就能在小程序内
//  直接进入宿主界面，不用先关掉小程序。
//

#import <Foundation/Foundation.h>
#import <MacleKit/MacleMenuItemProtocol.h>

NS_ASSUME_NONNULL_BEGIN

/// 宿主自定义页面（演示：打开一个纯色页面）。
@interface ZekunMenuCustom : NSObject <MacleMenuItemProtocol>
@end

/// 打开宿主设置页，方便在小程序内切换环境 / 清缓存。
@interface ZekunMenuSettings : NSObject <MacleMenuItemProtocol>
@end

/// 占位菜单项，用于把菜单撑到 N 项，验证 SDK 的滚动/换行表现。
@interface ZekunMenuPlaceholder : NSObject <MacleMenuItemProtocol>
@end

NS_ASSUME_NONNULL_END
