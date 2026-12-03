//
//  ZekunRouterNavigateToTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2021/9/16.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunRouterNavigateToTest : XCTestCase

@property(nonatomic, strong)XCUIApplication *app;

@end

@implementation ZekunRouterNavigateToTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testNavigateTo {
    
    XCUIElement *navi = self.app.webViews.staticTexts[@"导航"];
    [self waitForElementToAppear:navi shouldTap:YES];
    
    XCUIElement *subBtn = self.app.webViews.staticTexts[@"navigator"];
    [self waitForElementToAppear:subBtn shouldTap:YES];
    sleep(2);
    BOOL exist = [self cheakElementExistWithContent:@"navigateTo页面1" query:self.app.webViews];
    XCTAssertTrue(exist, @"can't find element");
    
    XCUIElement *page1 = self.app.webViews.staticTexts[@"navigateTo页面1"];
    [self waitForElementToAppear:page1 shouldTap:YES];
    
    exist = [self cheakElementExistWithContent:@"返回到主页" query:self.app.webViews];
    XCTAssertTrue(exist, @"can't find element");
    
    XCUIElement *pop = self.app.webViews.staticTexts[@"返回到主页"];
    [self waitForElementToAppear:pop shouldTap:YES];
    
    sleep(2);
    
    exist = [self cheakElementExistWithContent:@"导航" query:self.app.webViews];
    XCTAssertTrue(exist, @"can't find element");
    
}

@end
