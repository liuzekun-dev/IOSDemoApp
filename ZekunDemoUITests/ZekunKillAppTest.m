//
//  ZekunKillAppTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/26.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"


@interface ZekunKillAppTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunKillAppTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples_v12s"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    XCUIElement *closeBtn = self.app.buttons[@"close minip button"];
    [self waitForElementToAppear:closeBtn shouldTap:YES];
    
    XCTAssertTrue(closeBtn.isHittable == NO, @"close minip fail");
    
    XCUIElement *runningBtn = self.app.buttons[@"运行"];
    [self waitForElementToAppear:runningBtn shouldTap:YES];
    
    XCUIElement *killBtn = self.app.buttons[@"kill"];
    [self waitForElementToAppear:killBtn shouldTap:YES];
    
    sleep(3);
    killBtn = self.app.buttons[@"kill"];
    XCTAssertTrue(killBtn.exists == NO, @"close minip fail");
}

@end
