//
//  ZekunCamera.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/22.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunCamera : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunCamera

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}


- (void)testExample {
    XCUIElement *instance = self.app.webViews.firstMatch.staticTexts[@"媒体组件"];
    [self waitForElementToAppear:instance shouldTap:YES];
    
    [self.app.webViews.firstMatch swipeUp];
    
    XCUIElement *camera = self.app.webViews.firstMatch.staticTexts[@"camera"];
    [self waitForElementToAppear:camera shouldTap:YES];
    
    sleep(2);
    
    XCUIApplication *sprintboard = [[XCUIApplication alloc] initWithBundleIdentifier:@"com.apple.springboard"];
    [self waitForElementToAppear:sprintboard shouldTap:NO];
    
    XCUIElementQuery *alerts = sprintboard.alerts;
    
    [self waitForElementQueryToAppearWithOutExpection:alerts predicate:@"count > 0"];

    
    XCUIElement *button1;
    if (@available(iOS 13.0, *)) {
        button1 =  sprintboard.buttons[@"OK"];
        if (![button1 exists]) {
            button1 = sprintboard.buttons[@"好"];
        }
    }else {
        button1 = sprintboard.buttons[@"OK"];
        if (![button1 exists]) {
            button1 = sprintboard.buttons[@"好"];
        }
    }
    if ([button1 exists]) {
        [button1 tap];
    }
    
    sleep(1);
    
    [self.app.webViews.firstMatch swipeUp];
    
}

@end
