//
//  ZekunRouterRedirectToTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2021/9/16.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunRouterRedirectToTest : XCTestCase

@property(nonatomic, strong)XCUIApplication *app;

@end

@implementation ZekunRouterRedirectToTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testRedirectTo {
    XCUIElement *navi = self.app.webViews.staticTexts[@"导航"];
    [self waitForElementToAppear:navi shouldTap:YES];
    
    XCUIElement *subBtn = self.app.webViews.staticTexts[@"navigator"];
    [self waitForElementToAppear:subBtn shouldTap:YES];
    
    XCUIElement *page1 = self.app.webViews.staticTexts[@"redirectTo到页面2"];
    [self waitForElementToAppear:page1 shouldTap:YES];
    
    BOOL exist = [self cheakElementExistWithContent:@"redirectPage" query:self.app.staticTexts];
    XCTAssertTrue(exist, @"redirect page not exsit");
    
    XCUIElement *back = self.app.webViews.staticTexts[@"返回"];
    [self waitForElementToAppear:back shouldTap:YES];
    
    exist = [self cheakElementExistWithContent:@"小程序官方组件展示" query:self.app.staticTexts];
    XCTAssertTrue(exist, @"switch tab failed");

}

@end
