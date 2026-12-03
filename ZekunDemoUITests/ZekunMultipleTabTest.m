//
//  ZekunMultipleTabTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/4.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunMultipleTabTest : XCTestCase

@property(nonatomic, strong)XCUIApplication *app;

@end


@implementation ZekunMultipleTabTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples_v12"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    //测试描述：测试多页应用的启动
    sleep(5);
    if ([[[NSLocale currentLocale] objectForKey:NSLocaleLanguageCode] isEqual:@"en"]) {
        XCUIElement *instance = self.app.tabBars.buttons[@"Component"];
        [self waitForElementToAppear:instance shouldTap:YES];
        XCTAssertTrue(instance != nil, @"can't find element");
        
        instance = self.app.tabBars.buttons[@"API"];
        [self waitForElementToAppear:instance shouldTap:YES];
        XCTAssertTrue(instance != nil, @"can't find element");
        
        instance = self.app.tabBars.buttons[@"Framework"];
        [self waitForElementToAppear:instance shouldTap:YES];
        XCTAssertTrue(instance != nil, @"can't find element");
    }else {
        XCUIElement *instance = self.app.tabBars.buttons[@"组件"];
        [self waitForElementToAppear:instance shouldTap:YES];
        XCTAssertTrue(instance != nil, @"can't find element");
        
        instance = self.app.tabBars.buttons[@"接口"];
        [self waitForElementToAppear:instance shouldTap:YES];
        XCTAssertTrue(instance != nil, @"can't find element");
        
        instance = self.app.tabBars.buttons[@"框架"];
        [self waitForElementToAppear:instance shouldTap:YES];
        XCTAssertTrue(instance != nil, @"can't find element");
    }
}

@end
