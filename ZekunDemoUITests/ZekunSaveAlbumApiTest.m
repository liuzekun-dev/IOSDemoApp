//
//  ZekunSaveAlbumApiTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/14.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunSaveAlbumApiTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunSaveAlbumApiTest

- (void)setUp {
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples_v12s"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    
    sleep(5);
//    XCUIElement *instance = self.app.tabBars.buttons[@"接口"];
//    [self waitForElementToAppear:instance shouldTap:YES];
//    XCTAssertTrue(instance != nil, @"can't find element");
    
    [self navigatorToApi:self.app];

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
    
    XCUIElement *selectBtn = self.app.buttons[@"Select from the phone album"];
    [self waitForElementToAppear:selectBtn shouldTap:YES];

    XCUIApplication *sprintboard = [[XCUIApplication alloc] initWithBundleIdentifier:@"com.apple.springboard"];
    [self waitForElementToAppear:sprintboard shouldTap:NO];
    
    XCUIElementQuery * alerts = sprintboard.alerts;
    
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
    
    XCUIElement *cell = self.app.collectionViews.cells.firstMatch.buttons.firstMatch;
    [self waitForElementToAppear:cell shouldTap:YES];
    
    NSPredicate *pree = [NSPredicate predicateWithFormat:@"label CONTAINS %@",@"Done"];
    XCUIElement *done = [self.app.buttons matchingPredicate:pree].firstMatch;
    
    [self waitForElementToAppear:done shouldTap:YES];

    sleep(2);
    [currentWeb swipeUp];
    
    XCUIElement *saveBtn = currentWeb.staticTexts[@"保存图片"];
    [self waitForElementToAppear:saveBtn shouldTap:YES];

//    检查结果
//    NSArray<XCUIElement *> *staticTexts = currentWeb.staticTexts.allElementsBoundByIndex;
//    XCUIElement *ans;
//    for (XCUIElement *text in staticTexts) {
//        if ([text.label containsString:@"ok,"]) {
//            ans = text;
//            break;
//        }
//    }
//
//    XCTAssertTrue(ans.exists, @"can't find element");
    
}

@end
