//
//  ZekunGetMenuRectApiTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/21.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"


@interface ZekunGetMenuRectApiTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunGetMenuRectApiTest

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
            [currentWeb swipeUp];
            break;
        }
    }

    XCUIElement *refreshBtn = currentWeb.staticTexts[@"获取菜单按钮的布局位置信息"];
    [self waitForElementToAppear:refreshBtn shouldTap:YES];
    
    webs = self.app.webViews.allElementsBoundByIndex;
    for (XCUIElement *web in webs) {
        XCUIElement *title = web.staticTexts[@"getmenuButtonPosInfo"];
        if (title.exists) {
            currentWeb = web;
            break;
        }
    }
    
    XCUIElement *startBtn = currentWeb.staticTexts[@"获取菜单按钮的布局位置信息"];
    [self waitForElementToAppear:startBtn shouldTap:YES];
    
    sleep(2);
    
    BOOL result = [self cheakElementExistWithContent:@"87" query:self.app.webViews.firstMatch.textFields];
    
    XCTAssertTrue(result, @"system info get failed");

}

@end
