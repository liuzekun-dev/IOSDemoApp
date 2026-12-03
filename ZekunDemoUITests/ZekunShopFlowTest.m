//
//  ZekunShopFlowTest.m
//  ZekunDemoUITests
//
//  端到端链路示例：商品列表 → 选择商品 → 下单 → 支付确认 → 返回首页。
//  文案为通用占位符，接入方需替换成自己小程序内的实际文案。
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunShopFlowTest : XCTestCase

@property (nonatomic, strong) XCUIApplication *app;

@end

@implementation ZekunShopFlowTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [ZKUITestUtils launchWithMiniProgramNamed:@"ZekunShop"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testShopFlow {
    XCUIElementQuery *texts = self.app.webViews.staticTexts;

    // 1. 进入商品列表
    [self zk_tapElement:texts[@"商品列表"]];

    // 2. 选中一个商品
    [self zk_tapElement:texts[@"示例商品"]];

    // 3. 加入购物车 / 立即购买
    [self zk_tapElement:texts[@"立即购买"]];

    // 4. 提交订单
    [self zk_tapElement:texts[@"提交订单"]];

    // 5. 宿主支付弹窗确认
    [self zk_tapElement:self.app.alerts.buttons[@"确定"]];

    // 6. 回到首页
    [self zk_tapElement:texts[@"首页"]];
}

@end
