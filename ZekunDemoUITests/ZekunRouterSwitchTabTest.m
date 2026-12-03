//
//  ZekunRouterSwitchTabTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2021/9/17.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunRouterSwitchTabTest : XCTestCase

@property(nonatomic, strong)XCUIApplication *app;

@end

@implementation ZekunRouterSwitchTabTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples_v12"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testSwitchTab {
    
    XCUIElement *navi = self.app.webViews.staticTexts[@"导航"];
    [self waitForElementToAppear:navi shouldTap:YES];
    
    XCUIElement *subBtn = self.app.webViews.staticTexts[@"navigator"];
    [self waitForElementToAppear:subBtn shouldTap:YES];
    
    XCUIElement *page1 = self.app.webViews.staticTexts[@"switchTab"];
    [self waitForElementToAppear:page1 shouldTap:YES];
    
    BOOL exist = [self cheakElementExistWithContent:@"小程序官方组件展示" query:self.app.staticTexts];
    XCTAssertTrue(exist, @"switch tab failed");
}

@end
