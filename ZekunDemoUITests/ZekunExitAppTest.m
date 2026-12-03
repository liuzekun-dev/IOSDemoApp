//
//  ZekunExitAppTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/26.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"


@interface ZekunExitAppTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunExitAppTest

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
    
}

@end
