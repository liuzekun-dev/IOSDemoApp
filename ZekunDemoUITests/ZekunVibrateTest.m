//
//  ZekunGetBatteryInfoTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/27.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunVibrateTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunVibrateTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    [self navigatorToApi:self.app];
    
    XCUIElement *formBtn = self.app.webViews.staticTexts[@"设备"];
    [self waitForElementToAppear:formBtn shouldTap:YES];
    [self.app.webViews.firstMatch swipeUp];
    
    XCUIElement *getBatteryInfo = self.app.webViews.firstMatch.staticTexts[@"振动"];
    [self waitForElementToAppear:getBatteryInfo shouldTap:YES];
    
    sleep(1);
    
    XCUIElement *get = self.app.webViews.firstMatch.staticTexts[@"长振动"];
    [self waitForElementToAppear:get shouldTap:YES];
    
    XCUIElement *get1 = self.app.webViews.firstMatch.staticTexts[@"短振动"];
    [self waitForElementToAppear:get1 shouldTap:YES];
    
}

@end
