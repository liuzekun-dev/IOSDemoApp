//
//  ZekunCoverImageTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/4.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"


@interface ZekunCoverImageTest : XCTestCase

@property(nonatomic, strong)XCUIApplication *app;

@end


@implementation ZekunCoverImageTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    
    XCUIElement *container = self.app.webViews.staticTexts[@"视图容器"];
    [self waitForElementToAppear:container shouldTap:YES];
    
    XCUIElement *subBtn = self.app.webViews.staticTexts[@"cover-image"];
    [self waitForElementToAppear:subBtn shouldTap:YES];
    
    sleep(2);
    
    XCUIApplication *sprintboard = [[XCUIApplication alloc] initWithBundleIdentifier:@"com.apple.springboard"];
    [self waitForElementToAppear:sprintboard shouldTap:NO];
    
    XCUIElementQuery *alerts = sprintboard.alerts;
    
    [self waitForElementQueryToAppearWithOutExpection:alerts predicate:@"count > 0"];

    
    XCUIElement *button1;
    if (@available(iOS 13.0, *)) {
        button1 =  sprintboard.buttons[@"OK"];
        if (![button1 exists]) {
            button1 = sprintboard.buttons[@"允许一次"];
        }
    }else {
        button1 = sprintboard.buttons[@"OK"];
        if (![button1 exists]) {
            button1 = sprintboard.buttons[@"允许"];
        }
    }
    if ([button1 exists]) {
        [button1 tap];
    }
    
    NSArray *images = self.app.webViews.firstMatch.images.allElementsBoundByIndex;
    
    sleep(5);
    XCTAssertTrue(images.count >= 1, @"can't find element");
}

@end
