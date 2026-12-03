//
//  ZekunOnAppShowTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/27.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"


@interface ZekunOnAppShowTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunOnAppShowTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    if ([[[NSLocale currentLocale] objectForKey:NSLocaleLanguageCode] isEqual:@"en"]) {
        XCUIElement *instance = self.app.tabBars.buttons[@"API"];
        [self waitForElementToAppear:instance shouldTap:YES];
    }else {
        XCUIElement *instance = self.app.tabBars.buttons[@"接口"];
        [self waitForElementToAppear:instance shouldTap:YES];
    }
    XCUIElement *formBtn = self.app.webViews.staticTexts[@"基础"];
    [self waitForElementToAppear:formBtn shouldTap:YES];
    
    XCUIElement *webBtn = self.app.webViews.staticTexts[@"应用级事件"];
    [self waitForElementToAppear:webBtn shouldTap:YES];
 
    XCUIElement *onShow = self.app.webViews.staticTexts[@"onAppShow"];
    [self waitForElementToAppear:onShow shouldTap:YES];
    
    //todo 校验结果
    
    XCUIElement *onHide = self.app.webViews.staticTexts[@"onAppHide"];
    [self waitForElementToAppear:onHide shouldTap:YES];

    [[XCUIDevice sharedDevice] pressButton:XCUIDeviceButtonHome];
    
    XCUIApplication *springBoard = [[XCUIApplication alloc] initWithBundleIdentifier:@"com.apple.springboard"];
    XCUIElement *appIcon = springBoard.icons[@"ZekunDemo"];
    [self waitForElementToAppear:appIcon shouldTap:YES];
    
    XCUIElement *offShow = self.app.webViews.staticTexts[@"offAppShow"];
    [self waitForElementToAppear:offShow shouldTap:YES];
    
    //todo 校验结果
    
    XCUIElement *offHide = self.app.webViews.staticTexts[@"offAppHide"];
    [self waitForElementToAppear:offHide shouldTap:YES];

    //todo 校验结果
    
    XCUIElement *onError = self.app.webViews.staticTexts[@"onError"];
    [self waitForElementToAppear:onError shouldTap:YES];
    
    //todo 校验结果
    
    XCUIElement *offError = self.app.webViews.staticTexts[@"offError"];
    [self waitForElementToAppear:offError shouldTap:YES];
    
    //todo 校验结果
    
    XCUIElement *error = self.app.webViews.staticTexts[@"Error"];
    [self waitForElementToAppear:error shouldTap:YES];
    
    //todo 校验结果
}

@end
