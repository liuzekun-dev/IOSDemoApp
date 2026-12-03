//
//  ZekunRouterNavigateBackTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2021/9/17.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunRouterNavigateBackTest : XCTestCase

@property(nonatomic, strong)XCUIApplication *app;

@end

@implementation ZekunRouterNavigateBackTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testNavigateBack {
    
    XCUIElement *navi = self.app.webViews.staticTexts[@"导航"];
    [self waitForElementToAppear:navi shouldTap:YES];
    
    XCUIElement *subBtn = self.app.webViews.staticTexts[@"navigator"];
    [self waitForElementToAppear:subBtn shouldTap:YES];
    
    BOOL exist = [self cheakElementExistWithContent:@"navigator" query:self.app.webViews];
    XCTAssertTrue(exist, @"switch tab failed");
    
    XCUIElement *back = self.app.webViews.staticTexts[@"返回"];
    [self waitForElementToAppear:back shouldTap:YES];
    
    exist = [self cheakElementExistWithContent:@"小程序官方组件展示" query:self.app.staticTexts];
    XCTAssertTrue(exist, @"switch tab failed");
}

@end
