//
//  ZekunGetSystemInfoTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2021/9/17.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunGetSystemInfoTest : XCTestCase

@property(nonatomic, strong)XCUIApplication *app;

@end

@implementation ZekunGetSystemInfoTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples_v12"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testGetSystemInfo {
    if ([[[NSLocale currentLocale] objectForKey:NSLocaleLanguageCode] isEqual:@"en"]) {
        XCUIElement *interfaceLabel = self.app.tabBars.buttons[@"API"];
        [self waitForElementToAppear:interfaceLabel shouldTap:YES];
    }else {
        XCUIElement *interfaceLabel = self.app.tabBars.buttons[@"接口"];
        [self waitForElementToAppear:interfaceLabel shouldTap:YES];
    }
    
    XCUIElement *baseBtn = self.app.webViews.staticTexts[@"基础"];
    [self waitForElementToAppear:baseBtn shouldTap:YES];
    
    XCUIElement *subBtn = self.app.webViews.staticTexts[@"获取系统信息"];
    [self waitForElementToAppear:subBtn shouldTap:YES];
    
    XCUIElement *getSystemInfoBtn = self.app.webViews.staticTexts[@"获取手机系统信息"];
    [self waitForElementToAppear:getSystemInfoBtn shouldTap:YES];
    
    XCUIElementQuery *textFieldsQuery = self.app.textFields;
    [self waitForElementQueryToAppear:textFieldsQuery predicate:@"count > 0"];
    
    BOOL result = [self cheakElementExistWithContent:@"iPhone" query:textFieldsQuery];
    
    XCTAssertTrue(result, @"system info get failed");
}

@end
