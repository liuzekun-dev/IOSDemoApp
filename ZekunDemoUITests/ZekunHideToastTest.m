//
//  ZekunHideToastTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/17.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"


@interface ZekunHideToastTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end


@implementation ZekunHideToastTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples_v12"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testMessageAlertTest {
    [self navigatorToApi:self.app];
//    XCUIElement *instance = self.app.tabBars.buttons[@"接口"];
//    [self waitForElementToAppear:instance shouldTap:YES];
    
    XCUIElement *ui = self.app.webViews.staticTexts[@"UI"];
    [self waitForElementToAppear:ui shouldTap:YES];
    
    XCUIElement *toast = self.app.webViews.staticTexts[@"显示消息提示框"];
    [self waitForElementToAppear:toast shouldTap:YES];
    
    XCUIElement *closeBtn = self.app.webViews.staticTexts[@"关闭提示框"];
    
    [self waitForElementToAppear:closeBtn shouldTap:NO];
    
    XCUIElement *successBtn = self.app.webViews.staticTexts[@"成功"];
    [self waitForElementToAppear:successBtn shouldTap:YES];

    [closeBtn tap];
    
    sleep(5);
    XCUIElement *successToast = self.app.staticTexts[@"success"];
    XCTAssertTrue(successToast.exists == NO, @"hide failed");

}

@end
