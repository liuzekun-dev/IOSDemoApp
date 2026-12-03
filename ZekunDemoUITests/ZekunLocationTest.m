//
//  ZekunLocationTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2021/9/17.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunLocationTest : XCTestCase

@property(nonatomic, strong)XCUIApplication *app;

@end

@implementation ZekunLocationTest

- (void)setUp {
    self.continueAfterFailure = NO;
//    self.app = [ZKUITestUtils appWithMiniAppName:@"ZekunExamples"];
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testGetLocation {
    
    XCUIElement *instance = self.app.tabBars.buttons[@"接口"];
    [self waitForElementToAppear:instance shouldTap:YES];
    
    XCUIElement *location = self.app.webViews.staticTexts[@"定位"];
    [self waitForElementToAppear:location shouldTap:YES];
    
    XCUIElement *subBtn = self.app.webViews.staticTexts[@"获取地理位置"];
    [self waitForElementToAppear:subBtn shouldTap:YES];
    
    XCUIElement *getLocation = self.app.webViews.staticTexts[@"获取位置"];
    [self waitForElementToAppear:getLocation shouldTap:YES];
    
    XCUIApplication *sprintboard = [[XCUIApplication alloc] initWithBundleIdentifier:@"com.apple.springboard"];
    [self waitForElementToAppear:sprintboard shouldTap:NO];
    
    XCUIElementQuery *alerts = sprintboard.alerts;
    
    [self waitForElementQueryToAppearWithOutExpection:alerts predicate:@"count > 0"];

    
    XCUIElement *button1;
    if (@available(iOS 13.0, *)) {
        button1 =  sprintboard.buttons[@"Allow While Using App"];
        if (![button1 exists]) {
            button1 = sprintboard.buttons[@"允许一次"];
        }
    }else {
        button1 = sprintboard.buttons[@"Allow"];
        if (![button1 exists]) {
            button1 = sprintboard.buttons[@"允许"];
        }
    }
    if ([button1 exists]) {
        [button1 tap];
    }
    
    sleep(3);
    BOOL exist = [self cheakElementExistWithContent:@"E:" query:self.app.webViews.staticTexts];
    XCTAssertTrue(exist, @"location get fail");

}

@end
