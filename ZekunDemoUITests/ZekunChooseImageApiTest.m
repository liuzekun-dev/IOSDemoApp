//
//  ZekunChooseImageApiTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/14.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"


@interface ZekunChooseImageApiTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunChooseImageApiTest

- (void)setUp {
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples_v12s"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    
    sleep(5);
    
    [self navigatorToApi:self.app];
//    XCUIElement *instance = self.app.tabBars.buttons[@"API"];
//    [self waitForElementToAppear:instance shouldTap:YES];
//    XCTAssertTrue(instance != nil, @"can't find element");

    XCUIElement *container = self.app.webViews.staticTexts[@"媒体"];
    [self waitForElementToAppear:container shouldTap:YES];
    
    XCUIElement *subBtn = self.app.webViews.staticTexts[@"图片"];
    [self waitForElementToAppear:subBtn shouldTap:YES];
    
    
    sleep(5);
    NSArray<XCUIElement *> *webs = self.app.webViews.allElementsBoundByIndex;
    XCUIElement *currentWeb;
    for (XCUIElement *web in webs) {
        XCUIElement *sourceBtn = web.staticTexts[@"图片来源"];
        if (sourceBtn.exists) {
            currentWeb = web;
            break;
        }
    }
    
    XCTAssertTrue(currentWeb.exists, @"can't find element");
    
    XCUIElement *chooseBtn = currentWeb.staticTexts[@"0/9"];
    [self waitForElementToAppear:chooseBtn shouldTap:NO];
    
    CGRect frame = chooseBtn.frame;
    CGPoint point = CGPointMake(frame.origin.x + 20, frame.origin.y + 45);
    XCUICoordinate *coordinate = [self.app coordinateWithNormalizedOffset:CGVectorMake(0, 0)];
    CGVector offset = CGVectorMake(point.x, point.y);
    [[coordinate coordinateWithOffset:offset] tap];
    
    
    XCUIElement *selectBtn =  self.app.buttons[@"Select from the phone album"];
    
    [self waitForElementToAppear:selectBtn shouldTap:YES];
    
    sleep(1);
    
    
    
    XCUIApplication *sprintboard = [[XCUIApplication alloc] initWithBundleIdentifier:@"com.apple.springboard"];
    [self waitForElementToAppear:sprintboard shouldTap:NO];
    
    XCUIElementQuery *alerts = sprintboard.alerts;
    
    [self waitForElementQueryToAppearWithOutExpection:alerts predicate:@"count > 0"];
    
    XCUIElement *button2;
    if (@available(iOS 14.0, *)) {
        button2 =  sprintboard.buttons[@"Allow Access to All Photos"];
        if (![button2 exists]) {
            button2 = sprintboard.buttons[@"允许访问所有照片"];
        }
    }else {
        button2 = sprintboard.buttons[@"OK"];
        if (![button2 exists]) {
            button2 = sprintboard.buttons[@"允许"];
        }
    }
    if ([button2 exists]) {
        [button2 tap];
    }

    sleep(1);
    
    XCUIElement *imageBtn = self.app.collectionViews.cells.firstMatch;
    [self waitForElementToAppear:imageBtn shouldTap:YES];
    
    sleep(2);
    XCUIElement *doneBtn = self.app.buttons[@"完成"];
    if (!doneBtn.exists) {
        doneBtn = self.app.buttons[@"Done"];
    }
    [doneBtn tap];

    sleep(2);
    XCUIElement *previewBtn = currentWeb.staticTexts[@"1/9"];
    [self waitForElementToAppear:previewBtn shouldTap:NO];
    
}

@end

