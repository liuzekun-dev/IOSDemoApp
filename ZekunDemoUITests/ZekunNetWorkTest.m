//
//  ZekunNetWorkTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/4.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunNetWorkTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunNetWorkTest

- (void)setUp {
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples_v12s"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    
    [self navigatorToApi:self.app];
    
    NSPredicate *pre = [NSPredicate predicateWithFormat:@"label == %@",@"网络"];
    XCUIElement *UI = [self matchElementWithQuery:self.app.webViews.staticTexts count:2 index:1 predicate:pre];
    [self waitForElementToAppear:UI shouldTap:YES];
    
    XCUIElement *request = self.app.webViews.staticTexts[@"网络请求"];
    [self waitForElementToAppear:request shouldTap:YES];

    sleep(2);

    XCUIElement *get = self.app.webViews.staticTexts[@"request(GET) - get location"];
    [self waitForElementToAppear:get shouldTap:YES];

    sleep(1);

    XCUIApplication *sprintboard = [[XCUIApplication alloc] initWithBundleIdentifier:@"com.apple.springboard"];
    [self waitForElementToAppear:sprintboard shouldTap:NO];
//
    XCUIElementQuery *alerts = sprintboard.alerts;

    [self waitForElementQueryToAppearWithOutExpection:alerts predicate:@"count > 0"];


    XCUIElement *button1;
    if (@available(iOS 13.0, *)) {
        button1 =  sprintboard.buttons[@"Allow While Using App"];
        if (![button1 exists]) {
            button1 = sprintboard.buttons[@"允许一次"];
        }
    }else {
        button1 = sprintboard.buttons[@"Allow"];
        if (![button1 exists]) {
            button1 = sprintboard.buttons[@"允许"];
        }
    }
    if ([button1 exists]) {
        [button1 tap];
    }

    sleep(2);

    XCUIElement *get1 = self.app.webViews.staticTexts[@"request(GET) - get location"];
    [self waitForElementToAppear:get1 shouldTap:YES];

    sleep(1);

    XCUIElement *success = self.app.staticTexts[@"请求成功"];
    [self waitForElementToAppearWithOutExpection:success shouldTap:NO];

    sleep(2);

    XCUIElement *post = self.app.webViews.staticTexts[@"request(POST)- get token"];
    [self waitForElementToAppear:post shouldTap:YES];

    sleep(1);

    success = self.app.staticTexts[@"请求成功"];
    [self waitForElementToAppearWithOutExpection:success shouldTap:NO];

    //下载
    sleep(1);

    [ZKUITestUtils tapNavigationBarBack:self.app];


    XCUIElement *download = self.app.webViews.staticTexts[@"下载文件"];
    [self waitForElementToAppear:download shouldTap:YES];

    sleep(2);

    XCUIElement *downLoadBtn = self.app.webViews.firstMatch.staticTexts[@"下载文件"];
    [self waitForElementToAppear:downLoadBtn shouldTap:YES];

    sleep(1);

    success = self.app.staticTexts[@"成功"];
    [self waitForElementToAppearWithOutExpection:success shouldTap:NO];

    //上传

    sleep(1);

    [ZKUITestUtils tapNavigationBarBack:self.app];
    
    [self.app.webViews.firstMatch swipeUp];
    
    
    XCUIElement *upload = self.app.webViews.staticTexts[@"上传文件"];
    [self waitForElementToAppear:upload shouldTap:YES];
    
    sleep(2);
    
    XCUIElement *upLoadBtn = self.app.webViews.firstMatch.staticTexts[@"文件上传"];
    [self waitForElementToAppear:upLoadBtn shouldTap:YES];
    
    XCUIElement *selectImage = self.app.buttons[@"Select from the phone album"];
    [self waitForElementToAppear:selectImage shouldTap:YES];
    sleep(1);
    
    [self waitForElementToAppear:sprintboard shouldTap:NO];
    
    alerts = sprintboard.alerts;
    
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
    
    sleep(1);
    
    success = self.app.staticTexts[@"成功"];
    [self waitForElementToAppearWithOutExpection:success shouldTap:NO];


}

@end
