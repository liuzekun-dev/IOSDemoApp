//
//  ZekunShowModalTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2021/9/29.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunShowModalTest : XCTestCase

@property(nonatomic, strong)XCUIApplication *app;

@end

@implementation ZekunShowModalTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testModelAlert {
    
    XCUIElement *instance = self.app.tabBars.buttons[@"接口"];
    [self waitForElementToAppear:instance shouldTap:YES];
    
    XCUIElement *ui = self.app.webViews.staticTexts[@"UI"];
    [self waitForElementToAppear:ui shouldTap:YES];
    
    XCUIElement *toast = self.app.webViews.staticTexts[@"显示模态弹窗"];
    [self waitForElementToAppear:toast shouldTap:YES];
    
    XCUIElement *button = self.app.webViews.staticTexts[@"模态对话框"];
    [self waitForElementToAppear:button shouldTap:YES];
    
    XCUIElement *cancle = self.app.buttons[@"取消"].firstMatch;
    [self waitForElementToAppear:cancle shouldTap:YES];
    
    [self waitForElementToAppear:button shouldTap:YES];
    
    XCUIElement *sure = self.app.buttons[@"确认"].firstMatch;
    [self waitForElementToAppear:sure shouldTap:YES];
    
}

@end
