//
//  ZekunGetBatteryInfoTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/27.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunGetBatteryInfoTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunGetBatteryInfoTest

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
    
    XCUIElement *getBatteryInfo = self.app.webViews.firstMatch.staticTexts[@"获取手机设备电量"];
    [self waitForElementToAppear:getBatteryInfo shouldTap:YES];
    
    sleep(1);
    
    XCUIElement *get = self.app.webViews.firstMatch.staticTexts[@"获取电量信息"];
    [self waitForElementToAppear:get shouldTap:YES];
    
    NSString *usingBattery = [[[[self.app.webViews textFields] allElementsBoundByIndex] lastObject] value];
    XCTAssertTrue([usingBattery isEqualToString:@"使用电池中"],@"获取电量失败");
}

@end
