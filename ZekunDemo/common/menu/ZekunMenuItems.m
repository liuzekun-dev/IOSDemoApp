//
//  ZekunMenuItems.m
//  ZekunDemo
//

#import "ZekunMenuItems.h"
#import "SettingVC.h"

#pragma mark - 宿主自定义页面

@implementation ZekunMenuCustom

- (void)macleMenuItem:(id<MacleMenuItemProtocol>)menu
   didClickWithAppId:(NSString *)appId
     presentAction:(void (^)(UIViewController * _Nonnull))present {
    NSLog(@"[Zekun] menu tapped: %@", [menu macleMenuItemTitle]);
    if (!present) {
        return;
    }
    UIViewController *controller = [[UIViewController alloc] init];
    controller.title = @"宿主页面";
    controller.view.backgroundColor = [UIColor systemIndigoColor];
    present(controller);
}

- (UIImage *)macleMenuItemIcon {
    return [UIImage imageNamed:@"desktop"];
}

- (NSString *)macleMenuItemTitle {
    return @"宿主页面";
}

@end

#pragma mark - 打开设置

@implementation ZekunMenuSettings

- (void)macleMenuItem:(id<MacleMenuItemProtocol>)menu
   didClickWithAppId:(NSString *)appId
     presentAction:(void (^)(UIViewController * _Nonnull))present {
    NSLog(@"[Zekun] menu tapped: %@", [menu macleMenuItemTitle]);
    if (!present) {
        return;
    }
    present([[SettingVC alloc] init]);
}

- (UIImage *)macleMenuItemIcon {
    return [UIImage imageNamed:@"desktop"];
}

- (NSString *)macleMenuItemTitle {
    return @"设置";
}

@end

#pragma mark - 占位

@implementation ZekunMenuPlaceholder

- (void)macleMenuItem:(id<MacleMenuItemProtocol>)menu
   didClickWithAppId:(NSString *)appId
     presentAction:(void (^)(UIViewController * _Nonnull))present {
    // 占位项不响应点击
}

- (UIImage *)macleMenuItemIcon {
    return [UIImage imageNamed:@"desktop"];
}

- (NSString *)macleMenuItemTitle {
    return @"占位";
}

@end
