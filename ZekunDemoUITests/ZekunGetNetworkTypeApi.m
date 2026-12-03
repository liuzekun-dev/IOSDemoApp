//
//  ZekunGetNetworkTypeApi.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/18.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunGetNetworkTypeApi : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunGetNetworkTypeApi

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}


- (void)testExample {
    XCUIElement *instance = self.app.tabBars.buttons[@"接口"];
    [self waitForElementToAppear:instance shouldTap:YES];
    
    XCUIElement *ui = self.app.webViews.staticTexts[@"设备"];
    [self waitForElementToAppear:ui shouldTap:YES];
    
    [self.app.webViews.firstMatch swipeUp];
    
    sleep(1);
    
    XCUIElement *networkType = self.app.webViews.firstMatch.staticTexts[@"获取网络类型"];
    [self waitForElementToAppear:networkType shouldTap:YES];

    sleep(1);
    
    XCUIElement *networkType1 = self.app.webViews.firstMatch.staticTexts[@"获取网络类型"];
    [self waitForElementToAppear:networkType1 shouldTap:YES];


}

@end
