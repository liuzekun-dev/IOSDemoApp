//
//  ZekunChooseContactTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2021/12/28.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunChooseContactTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunChooseContactTest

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
    
    XCUIElement *chooseContact = self.app.webViews.staticTexts[@"选择联系人"];
    [self waitForElementToAppear:chooseContact shouldTap:YES];
    
    XCUIElement *button = self.app.webViews.staticTexts[@"选择联系人"];
    [self waitForElementToAppear:button shouldTap:YES];
    
    
    XCUIElement *john = self.app.staticTexts[@"John Appleseed"];
    [self waitForElementToAppear:john shouldTap:YES];
    sleep(1);
    
    
    XCUIElement *phoneCell = [[[[self.app.tables allElementsBoundByIndex] objectAtIndex:1] cells] firstMatch];
    [self waitForElementToAppear:phoneCell shouldTap:NO];
    
    XCUIElement *phone = [[[phoneCell staticTexts] allElementsBoundByIndex] lastObject];
    
    [self waitForElementToAppear:phone shouldTap:YES];
    
}

@end
 
