//
//  ZekunPullDownRefresh.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/4.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunPullDownRefresh : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunPullDownRefresh

- (void)setUp {
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    XCUIElement *instance = self.app.tabBars.buttons[@"接口"];
    [self waitForElementToAppear:instance shouldTap:YES];
    
    XCUIElement *UI = self.app.webViews.staticTexts[@"UI"];
    [self waitForElementToAppear:UI shouldTap:YES];
    
    XCUIElement *pullDown = self.app.webViews.firstMatch.staticTexts[@"下拉刷新"];
    [self waitForElementToAppear:pullDown shouldTap:YES];
    sleep(3);
    XCUIElementQuery *images = [[self.app.webViews.firstMatch images] matchingIdentifier:@"zekun_refresh"];
    [self waitForElementQueryToAppear:images predicate:@"count == 1"];
    
    CGRect frame = images.firstMatch.frame;
    CGRect naviBarFrame = self.app.navigationBars.firstMatch.frame;
    
    NSLog(@"%@",[NSValue valueWithCGRect:frame]);
    NSLog(@"%@",[NSValue valueWithCGRect:naviBarFrame]);
    
    XCTAssertFalse(frame.origin.y > (naviBarFrame.origin.y + naviBarFrame.size.height),@"pulldown refresh fail");
    
    XCUIElement *button = self.app.webViews.firstMatch.staticTexts[@"下拉刷新"];
    [self waitForElementToAppear:button shouldTap:YES];
    sleep(3);
    frame = images.firstMatch.frame;
    
    NSLog(@"%@",[NSValue valueWithCGRect:frame]);
    NSLog(@"%@",[NSValue valueWithCGRect:naviBarFrame]);
    
    XCTAssertFalse(frame.origin.y < (naviBarFrame.origin.y + naviBarFrame.size.height),@"pulldown refresh fail");
    
    
    XCUIElement *stop = self.app.webViews.firstMatch.staticTexts[@"停止下拉刷新"];
    [self waitForElementToAppear:stop shouldTap:YES];
    
    frame = images.firstMatch.frame;
    
    NSLog(@"%@",[NSValue valueWithCGRect:frame]);
    NSLog(@"%@",[NSValue valueWithCGRect:naviBarFrame]);
    
    XCTAssertFalse(frame.origin.y > (naviBarFrame.origin.y + naviBarFrame.size.height),@"pulldown refresh fail");
    
}

@end
