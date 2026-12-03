//
//  ZekunMemoryWarningTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/27.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"


@interface ZekunMemoryWarningTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunMemoryWarningTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples_mht"];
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

    NSArray<XCUIElement *> *webs = self.app.webViews.allElementsBoundByIndex;
    XCUIElement *currentWeb;
    for (XCUIElement *web in webs) {
        XCUIElement *sourceBtn = web.staticTexts[@"设备"];
        if (sourceBtn.exists) {
            currentWeb = web;
            break;
        }
    }
    
    XCUIElement *formBtn = self.app.webViews.staticTexts[@"设备"];
    [self waitForElementToAppear:formBtn shouldTap:YES];
    
    [currentWeb swipeUp];
    
    XCUIElement *webBtn = self.app.webViews.staticTexts[@"性能"];
    [self waitForElementToAppear:webBtn shouldTap:YES];
 
    XCUIElement *onObserver = self.app.webViews.staticTexts[@"注册监听"];
    [self waitForElementToAppear:onObserver shouldTap:YES];
    
    XCUIElement *simulate = self.app.webViews.staticTexts[@"模拟内存告警IOS"];
    [self waitForElementToAppear:simulate shouldTap:YES];
    
    
    BOOL isExist = [self cheakElementExistWithContent:@"receive memory warning test" query:self.app.webViews.staticTexts];
    XCTAssertTrue(isExist, @"ZekunMemoryWarningTest fail");

}

@end
