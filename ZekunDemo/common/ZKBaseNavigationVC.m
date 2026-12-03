//
//  ZKBaseNavigationVC.m
//  ZekunDemo
//

#import "ZKBaseNavigationVC.h"

@implementation ZKBaseNavigationVC

- (void)viewDidLoad {
    [super viewDidLoad];
    // 小程序页面自带导航栏，宿主导航栏保持浅色以免视觉冲突
    self.navigationBar.translucent = YES;
    self.navigationBar.barTintColor = [UIColor systemBackgroundColor];
}

@end
