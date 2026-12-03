//
//  ZekunSetScreenBrightnessTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/17.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunSetScreenBrightnessTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunSetScreenBrightnessTest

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
    
    [self.app.webViews.firstMatch swipeUp];
    
    XCUIElement *chooseContact = self.app.webViews.staticTexts[@"屏幕亮度"];
    [self waitForElementToAppear:chooseContact shouldTap:YES];
    
    BOOL exist = [self cheakElementExistWithContent:@"0.5" query:self.app.webViews.staticTexts];
    XCTAssertTrue(exist,@"get setScreenBrightness fail");
    
    XCUIElement *selectFileLabel = self.app.webViews.staticTexts[@"设置屏幕亮度"];
    
    [self waitForElementToAppear:selectFileLabel shouldTap:NO];
    
    CGRect frame = selectFileLabel.frame;
    
    CGPoint point = CGPointMake(frame.origin.x + frame.size.width, frame.origin.y + frame.size.height + 20);
    
    XCUICoordinate * coordinate = [self.app coordinateWithNormalizedOffset:CGVectorMake(0, 0)];
    CGVector offset = CGVectorMake(point.x, point.y);
    
    [[coordinate coordinateWithOffset:offset] tap];
    
    BOOL exist1 = [self cheakElementExistWithContent:@"0.5" query:self.app.webViews.staticTexts];
    XCTAssertTrue(!exist1,@"get setScreenBrightness fail");
}

@end
