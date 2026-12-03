//
//  ZekunInputTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/27.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"


@interface ZekunInputTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunInputTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    //只简单检测是否能显示input，其他功能的需要手动验证
    XCUIElement *formBtn = self.app.webViews.staticTexts[@"表单组件"];
    [self waitForElementToAppear:formBtn shouldTap:YES];
    
    XCUIElement *inputBtn = self.app.webViews.staticTexts[@"input"];
    [self waitForElementToAppear:inputBtn shouldTap:YES];
    
    sleep(2);
    XCUIElement *input = self.app.textFields[@"zekun input"];
    [self waitForElementToAppear:input shouldTap:NO];
}

@end
