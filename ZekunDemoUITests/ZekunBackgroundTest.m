//
//  ZekunBackgroundTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/27.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunBackgroundTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunBackgroundTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    [self navigatorToApi:self.app];
    
    XCUIElement *formBtn = self.app.webViews.staticTexts[@"UI"];
    [self waitForElementToAppear:formBtn shouldTap:YES];
    [self.app.webViews.firstMatch swipeUp];
    
    XCUIElement *back = self.app.webViews.staticTexts[@"背景设置"];
    [self waitForElementToAppear:back shouldTap:YES];
    
    sleep(1);
    
    XCUIElement *firstTfd = self.app.webViews.textFields.firstMatch;
    [self waitForElementToAppear:firstTfd shouldTap:NO];
    
    [firstTfd tap];
    sleep(1);
    [firstTfd tap];
    sleep(1);
    [firstTfd typeText:@"light"];
    
    [self.app.webViews.firstMatch tap];
    
    sleep(1);
    
    XCUIElement *secondTfd = [[self.app.webViews.textFields allElementsBoundByIndex] lastObject];
    [self waitForElementToAppear:secondTfd shouldTap:NO];
    
    [secondTfd tap];
    sleep(1);
    
    secondTfd = [[self.app.webViews.textFields allElementsBoundByIndex] firstObject];
    [self waitForElementToAppear:secondTfd shouldTap:NO];

    [secondTfd typeText:@"#000000"];
    
    
    [self.app.webViews.firstMatch tap];
    
    XCUIElement *loading = self.app.webViews.staticTexts[@"设置loading样式"];
    [self waitForElementToAppear:loading shouldTap:YES];
    
    XCUIElement *btn = self.app.webViews.staticTexts[@"设置窗口背景色"];
    [self waitForElementToAppear:btn shouldTap:YES];
    
}

@end
