//
//  ZekunDeleteApp.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2021/12/23.
//

#import <XCTest/XCTest.h>
#import "XCTestCase+Zekun.h"

@interface ZekunDeleteApp : XCTestCase
//@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunDeleteApp

- (void)setUp {
    self.continueAfterFailure = NO;
    [self deleteAllAppWithAppName:@"ZekunDemo"];
}

- (void)tearDown {
//    [self.app terminate];
}

- (void)testExample {
    XCUIApplication *app = [[XCUIApplication alloc] init];
    [app launch];
    [self waitForElementToAppear:app shouldTap:NO];
    
    XCUIElement *tabBar = app.tabBars.firstMatch;
    [self waitForElementToAppear:tabBar shouldTap:NO];
    
    XCUIElement *setTabBarItem = tabBar.buttons[@"设置"];
    [self waitForElementToAppear:setTabBarItem shouldTap:YES];
    
    XCUIElement *button = app.buttons[@"更新framework"];
    [self waitForElementToAppear:button shouldTap:YES];
    sleep(2);
    [self waitForElementToAppear:button shouldTap:YES];
    sleep(2);
    [self waitForElementToAppear:button shouldTap:YES];
}

@end
