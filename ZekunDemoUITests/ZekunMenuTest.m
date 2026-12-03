//
//  ZekunMenuTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/26.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"


@interface ZekunMenuTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunMenuTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples_v12"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    XCUIElement *menuBtn = self.app.buttons[@"open menu button"];
    [self waitForElementToAppear:menuBtn shouldTap:YES];
    
    sleep(2);
    
    XCUIElement *reloadBtn = self.app.staticTexts[@"Reload"];
    [self waitForElementToAppear:reloadBtn shouldTap:NO];

    XCUIElement *titleBtn = self.app.staticTexts[@"ZekunExamples_v12"];
    [self waitForElementToAppear:titleBtn shouldTap:NO];
    
    CGRect frame = reloadBtn.frame;
    CGPoint point = CGPointMake(frame.origin.x, frame.origin.y - 50);
    XCUICoordinate *reloadCoo = [self.app coordinateWithNormalizedOffset:CGVectorMake(0, 0)];
    CGVector offset = CGVectorMake(point.x, point.y);
    [[reloadCoo coordinateWithOffset:offset] tap];
    
    sleep(3);
    XCUIElement *naviTitle = self.app.staticTexts[@"小程序官方组件展示"];
    [self waitForElementToAppear:naviTitle shouldTap:NO];

}

@end
