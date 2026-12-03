//
//  ZekunGetImageInfoApiTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/13.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"


@interface ZekunGetImageInfoApiTest : XCTestCase

@property(nonatomic, strong)XCUIApplication *app;

@end

@implementation ZekunGetImageInfoApiTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    sleep(5);
    XCUIElement *instance = self.app.tabBars.buttons[@"接口"];
    [self waitForElementToAppear:instance shouldTap:YES];
    XCTAssertTrue(instance != nil, @"can't find element");

    XCUIElement *container = self.app.webViews.staticTexts[@"媒体"];
    [self waitForElementToAppear:container shouldTap:YES];
    
    XCUIElement *subBtn = self.app.webViews.staticTexts[@"图片"];
    [self waitForElementToAppear:subBtn shouldTap:YES];
    
    
    sleep(5);
    NSArray<XCUIElement *> *webs = self.app.webViews.allElementsBoundByIndex;
    XCUIElement *currentWeb;
    for (XCUIElement *web in webs) {
        XCUIElement *sourceBtn = web.staticTexts[@"图片来源"];
        if (sourceBtn.exists) {
            currentWeb = web;
            [web swipeUp];
            break;
        }
    }
    
    XCTAssertTrue(currentWeb.exists, @"can't find element");
    
    XCUIElement *compressBtn = currentWeb.staticTexts[@"getImageInfo"];
    [self waitForElementToAppear:compressBtn shouldTap:YES];
    
    sleep(5);
    
    [currentWeb swipeUp];

    NSArray<XCUIElement *> *staticTexts = currentWeb.staticTexts.allElementsBoundByIndex;
    XCUIElement *ans;
    for (XCUIElement *text in staticTexts) {
        if ([text.label containsString:@"ok,"]) {
            ans = text;
            break;
        }
    }
    
    XCTAssertTrue(ans.exists, @"can't find element");
}

@end
