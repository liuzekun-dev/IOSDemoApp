//
//  AppDelegate.m
//  ZekunDemo
//
//  宿主启动入口：初始化网络、初始化小程序运行时、搭 Tab 骨架。
//

#import "AppDelegate.h"
#import "IndexVC.h"
#import "RunningVC.h"
#import "SettingVC.h"
#import "ZKBaseNavigationVC.h"
#import "ZekunHostBridge.h"
#import <MacleKit/MacleSdk.h>
#import <AFNetworking/AFNetworking.h>
#import <YTKNetwork/YTKNetworkConfig.h>

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application
    didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {

    [self setupNetwork];
    [ZekunHostBridge initializeSDK];

    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.window.backgroundColor = [UIColor systemBackgroundColor];
    self.window.rootViewController = [self buildRootTabBarController];
    [self.window makeKeyAndVisible];

    return YES;
}

#pragma mark - 网络

- (void)setupNetwork {
    [[AFNetworkReachabilityManager sharedManager] startMonitoring];

    YTKNetworkConfig *config = [YTKNetworkConfig sharedConfig];
    // 各接口自己带完整 URL，这里只需要放开自签证书（仅调试环境）
    config.securityPolicy.allowInvalidCertificates = NO;
    config.securityPolicy.validatesDomainName = YES;
}

#pragma mark - 骨架

- (UITabBarController *)buildRootTabBarController {
    UITabBarController *tabBar = [[UITabBarController alloc] init];

    IndexVC *index = [[IndexVC alloc] init];
    ZKBaseNavigationVC *indexNav = [[ZKBaseNavigationVC alloc] initWithRootViewController:index];
    indexNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"首页"
                                                       image:[UIImage systemImageNamed:@"magnifyingglass"]
                                                         tag:0];

    RunningVC *running = [[RunningVC alloc] init];
    ZKBaseNavigationVC *runningNav = [[ZKBaseNavigationVC alloc] initWithRootViewController:running];
    runningNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"运行"
                                                         image:[UIImage systemImageNamed:@"square.stack"]
                                                           tag:1];

    SettingVC *settings = [[SettingVC alloc] init];
    ZKBaseNavigationVC *settingsNav = [[ZKBaseNavigationVC alloc] initWithRootViewController:settings];
    settingsNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"设置"
                                                          image:[UIImage systemImageNamed:@"gearshape"]
                                                            tag:2];

    tabBar.viewControllers = @[ indexNav, runningNav, settingsNav ];
    return tabBar;
}

#pragma mark - 屏幕方向

- (UIInterfaceOrientationMask)application:(UIApplication *)application
    supportedInterfaceOrientationsForWindow:(UIWindow *)window {
    // 小程序页面可能锁定横屏，统一交给 SDK 决定
    return [MacleSdk supportOrientation];
}

@end
