//
//  ZekunTabBarTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2021/12/28.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunTabBarTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunTabBarTest

- (void)setUp {
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    XCUIElement *instance = self.app.tabBars.buttons[@"接口"];
    [self waitForElementToAppear:instance shouldTap:YES];
    
    XCUIElement *UI = self.app.webViews.staticTexts[@"UI"];
    [self waitForElementToAppear:UI shouldTap:YES];
    
    XCUIElement *webview = self.app.webViews.firstMatch;
    [self waitForElementToAppear:webview shouldTap:NO];
    [webview swipeUpWithVelocity:XCUIGestureVelocitySlow];
    
    XCUIElement *setNaviTitleBtn = self.app.webViews.staticTexts[@"设置tabBar"];
    [self waitForElementToAppear:setNaviTitleBtn shouldTap:YES];
    
    XCUIElement *showRedDot = self.app.webViews.staticTexts[@"显示红点"];
    [self waitForElementToAppear:showRedDot shouldTap:YES];
    
    BOOL exist = [self cheakElementExistWithContent:@"●" query:self.app.tabBars.buttons];
    XCTAssertTrue(exist, @"set redDot fail");
    
    XCUIElement *removeRedDot = self.app.webViews.staticTexts[@"移除红点"];
    [self waitForElementToAppear:removeRedDot shouldTap:YES];
    
    XCUIElement *tabStyle = self.app.webViews.staticTexts[@"自定义Tab样式"];
    [self waitForElementToAppear:tabStyle shouldTap:YES];
    
    XCUIElement *removeTabStyle = self.app.webViews.staticTexts[@"移除自定义样式"];
    [self waitForElementToAppear:removeTabStyle shouldTap:YES];
    
    exist = [self cheakElementExistWithContent:@"API" query:self.app.tabBars.buttons];
    XCTAssertFalse(exist, @"set tabbar info fail");
    
    XCUIElement *setTabInfo = self.app.webViews.staticTexts[@"自定义Tab信息"];
    [self waitForElementToAppear:setTabInfo shouldTap:YES];
    
    exist = [self cheakElementExistWithContent:@"API" query:self.app.tabBars.buttons];
    XCTAssertTrue(exist, @"set tabbar info fail");
    
    XCUIElement *hideTabBar = self.app.webViews.staticTexts[@"隐藏TabBar"];
    [self waitForElementToAppear:hideTabBar shouldTap:YES];
    
    XCUIElementQuery *tabbars = self.app.tabBars;
    XCTAssertTrue(tabbars.count == 1,@"hide tabbar fail");
    
    XCUIElement *showTabBar = self.app.webViews.staticTexts[@"显示TabBar"];
    [self waitForElementToAppear:showTabBar shouldTap:YES];
    
    XCUIElementQuery *tabbars1 = self.app.tabBars;
    XCTAssertTrue(tabbars1.count == 2,@"hide tabbar fail");
    
    
}

@end
