//
//  ZekunMakeCallTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2021/12/28.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunMakeCallTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunMakeCallTest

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
    
    XCUIElement *chooseContact = self.app.webViews.staticTexts[@"打电话"];
    [self waitForElementToAppear:chooseContact shouldTap:NO];
    CGRect frame = [chooseContact frame];
    NSLog(@"%f",frame.origin.y);
    NSLog(@"%f",self.app.frame.size.height);
    if (frame.size.height + frame.origin.y > self.app.frame.size.height) {
        [self.app.webViews.firstMatch swipeUp];
    }
    [self waitForElementToAppear:chooseContact shouldTap:YES];
    
    XCUIElement *input = self.app.webViews.textFields.firstMatch;
    [self waitForElementToAppear:input shouldTap:NO];
    sleep(1);
    [input tap];
    sleep(1);
    [input tap];
    sleep(1);
    [input typeText:@"13142971997"];
    sleep(1);
    [input typeText:@"\n"];
    sleep(1);
    
    XCUIElement *callBtn = self.app.webViews.staticTexts[@"拨打"];
    
    [self waitForElementToAppear:callBtn shouldTap:YES];
    
    XCUIElementQuery *buttons = self.app.alerts.buttons;
    [self waitForElementQueryToAppear:buttons predicate:@"count == 2"];
    
    [self waitForElementToAppear:[[buttons allElementsBoundByIndex] lastObject] shouldTap:YES];
    
    XCUIElement *call = self.app.buttons[@"call"];
    [self waitForElementToAppear:call shouldTap:YES];

}

@end
