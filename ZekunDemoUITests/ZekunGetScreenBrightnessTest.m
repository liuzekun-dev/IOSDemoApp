//
//  ZekunGetScreenBrightnessTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2021/12/28.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunGetScreenBrightnessTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunGetScreenBrightnessTest

- (void)setUp {
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    XCUIElement *instance = self.app.tabBars.buttons[@"接口"];
    [self waitForElementToAppear:instance shouldTap:YES];
    
    XCUIElement *UI = self.app.webViews.staticTexts[@"设备"];
    [self waitForElementToAppear:UI shouldTap:YES];
    
    XCUIElement *chooseContact = self.app.webViews.staticTexts[@"屏幕亮度"];
    [self waitForElementToAppear:chooseContact shouldTap:YES];
    
    BOOL exist = [self cheakElementExistWithContent:@"0.5" query:self.app.webViews.staticTexts];
    XCTAssertTrue(exist,@"get screenBrightness fail");
}

@end
