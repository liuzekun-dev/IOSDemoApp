//
//  ZekunShowActionSheetTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/17.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"


@interface ZekunShowActionSheetTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunShowActionSheetTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testMessageAlertTest {
    
    XCUIElement *instance = self.app.tabBars.buttons[@"接口"];
    [self waitForElementToAppear:instance shouldTap:YES];
    
    XCUIElement *ui = self.app.webViews.staticTexts[@"UI"];
    [self waitForElementToAppear:ui shouldTap:YES];
    
    NSArray<XCUIElement *> *webs = self.app.webViews.allElementsBoundByIndex;
    XCUIElement *currentWeb;
    for (XCUIElement *web in webs) {
        XCUIElement *sourceBtn = web.staticTexts[@"UI"];
        if (sourceBtn.exists) {
            currentWeb = web;
            [web swipeUp];
            break;
        }
    }

    XCUIElement *sheetBtn = currentWeb.staticTexts[@"显示操作菜单"];
    [self waitForElementToAppear:sheetBtn shouldTap:YES];
    
    XCUIElement *actionBtn = self.app.webViews.staticTexts[@"弹出 action sheet"];
    [self waitForElementToAppear:actionBtn shouldTap:YES];
    XCUIElement *item1 = self.app.sheets.otherElements.buttons[@"item1"];
    [self waitForElementToAppear:item1 shouldTap:YES];
}

@end
