//
//  ZekunGyroscopeTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/27.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunGyroscopeTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunGyroscopeTest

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
    
    XCUIElement *webBtn = self.app.webViews.staticTexts[@"陀螺仪"];
    [self waitForElementToAppear:webBtn shouldTap:YES];
    
    XCUIElement *startjt = self.app.webViews.staticTexts[@"开始监听陀螺仪数据"];
    [self waitForElementToAppear:startjt shouldTap:YES];
    
    sleep(3);
    
    XCUIElement *stopjt = self.app.webViews.staticTexts[@"停止监听陀螺仪数据"];
    [self waitForElementToAppear:stopjt shouldTap:YES];
    
    XCUIElement *jt1 = self.app.webViews.staticTexts[@"监听陀螺仪数据变化事件"];
    [self waitForElementToAppear:jt1 shouldTap:YES];
    
    XCUIElement *jt2 = self.app.webViews.staticTexts[@"取消监听陀螺仪数据变化事件"];
    [self waitForElementToAppear:jt2 shouldTap:YES];
    
}

@end
