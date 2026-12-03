//
//  ZekunCoverViewTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/4.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"


@interface ZekunCoverViewTest : XCTestCase

@property(nonatomic, strong)XCUIApplication *app;

@end


@implementation ZekunCoverViewTest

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
    
    XCUIElement *subBtn = self.app.webViews.staticTexts[@"cover-view"];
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
    
    sleep(5);
    BOOL exist = [self cheakElementExistWithContent:@"这是red" query:self.app.textViews];
    XCTAssertTrue(exist, @"can't find element");
}


@end
