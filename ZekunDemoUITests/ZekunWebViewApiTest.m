//
//  ZekunWebViewApiTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/27.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"


@interface ZekunWebViewApiTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end


@implementation ZekunWebViewApiTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    //只简单检测是否能显示video，其他功能的需要手动验证
    XCUIElement *formBtn = self.app.webViews.staticTexts[@"开放能力"];
    [self waitForElementToAppear:formBtn shouldTap:YES];
    
    XCUIElement *webview = self.app.webViews.firstMatch;
    [self waitForElementToAppear:webview shouldTap:NO];
    [webview swipeUp];
    
    XCUIElement *webBtn = self.app.webViews.staticTexts[@"web-view"];
    [self waitForElementToAppear:webBtn shouldTap:YES];
 
    XCUIElement *web = self.app.webViews.staticTexts[@"Privacy"];
    [self waitForElementToAppear:web shouldTap:NO];
}

@end
