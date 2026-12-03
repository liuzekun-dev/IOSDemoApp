//
//  ZekunRouterRelaunchTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2021/9/17.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunRouterRelaunchTest : XCTestCase

@property(nonatomic, strong)XCUIApplication *app;

@end

@implementation ZekunRouterRelaunchTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testRelaunchTo {
    
    XCUIElement *navi = self.app.webViews.staticTexts[@"导航"];
    [self waitForElementToAppear:navi shouldTap:YES];
    
    XCUIElement *subBtn = self.app.webViews.staticTexts[@"navigator"];
    [self waitForElementToAppear:subBtn shouldTap:YES];
    
    XCUIElement *page1 = self.app.webViews.staticTexts[@"reLaunch到页面3"];
    [self waitForElementToAppear:page1 shouldTap:YES];
    
    BOOL exist = [self cheakElementExistWithContent:@"relaunchPage" query:self.app.staticTexts];
    XCTAssertTrue(exist, @"switch tab failed");
    
    [ZKUITestUtils tapNavigationHome:self.app];
    
    exist = [self cheakElementExistWithContent:@"小程序官方组件展示" query:self.app.staticTexts];
    XCTAssertTrue(exist, @"switch tab failed");
}

@end
