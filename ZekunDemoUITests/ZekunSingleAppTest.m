//
//  ZekunSingleAppTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2021/9/16.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunSingleAppTest : XCTestCase

@property(nonatomic, strong)XCUIApplication *app;

@end

@implementation ZekunSingleAppTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"calendar_showcase7"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    //测试描述：测试单页应用的启动
    sleep(5);
    BOOL exist = [self cheakElementExistWithContent:@"日" query:self.app.webViews];
    XCTAssertTrue(exist, @"can't find element");
}

@end
