//
//  ZekunStorageTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/14.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunStorageTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunStorageTest

- (void)setUp {
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    if ([[[NSLocale currentLocale] objectForKey:NSLocaleLanguageCode] isEqual:@"en"]) {
        XCUIElement *instance = self.app.tabBars.buttons[@"API"];
        [self waitForElementToAppear:instance shouldTap:YES];
    }else {
        XCUIElement *instance = self.app.tabBars.buttons[@"接口"];
        [self waitForElementToAppear:instance shouldTap:YES];
    }
    
    [self.app.webViews.firstMatch swipeUp];
    
    sleep(1);
    
    XCUIElement *media = self.app.webViews.staticTexts[@"缓存"];
    [self waitForElementToAppear:media shouldTap:YES];
    
    XCUIElement *file = self.app.webViews.staticTexts[@"本地存储"];
    [self waitForElementToAppear:file shouldTap:YES];
    
    XCUIElement *firstTfd = self.app.webViews.textFields.firstMatch;
    [self waitForElementToAppear:firstTfd shouldTap:NO];
    
    [firstTfd tap];
    sleep(1);
    [firstTfd tap];
    sleep(1);
    [firstTfd typeText:@"macaleKey"];
    
    [self.app.webViews.firstMatch tap];
    
    sleep(1);
    
    XCUIElement *secondTfd = [[self.app.webViews.textFields allElementsBoundByIndex] lastObject];
    [self waitForElementToAppear:secondTfd shouldTap:NO];
    
    [secondTfd tap];
    sleep(1);
    
    secondTfd = [[self.app.webViews.textFields allElementsBoundByIndex] firstObject];
    [self waitForElementToAppear:secondTfd shouldTap:NO];

    [secondTfd typeText:@"zekunValue"];
    
    
    [self.app.webViews.firstMatch tap];
    
    XCUIElement *saveBtn = self.app.webViews.firstMatch.staticTexts[@"存储数据"];
    [self waitForElementToAppear:saveBtn shouldTap:YES];
    
    sleep(1);
    
    XCUIElement *success = self.app.staticTexts[@"存储数据成功"];
    [self waitForElementToAppear:success shouldTap:NO];
    
    XCUIElement *sure = self.app.buttons[@"确定"];
    [self waitForElementToAppear:sure shouldTap:YES];
    
    sleep(1);
    
    XCUIElement *read = self.app.webViews.firstMatch.staticTexts[@"读取数据"];
    [self waitForElementToAppear:read shouldTap:YES];
    
    sleep(1);

    XCUIElement *readValue = self.app.staticTexts[@"\"zekunValue\""];
    [self waitForElementToAppear:readValue shouldTap:NO];
    
    XCUIElement *sure1 = self.app.buttons[@"确定"];
    [self waitForElementToAppear:sure1 shouldTap:YES];
    
    sleep(1);
    
    XCUIElement *getStorageInfo = self.app.webViews.firstMatch.staticTexts[@"获取当前storage"];
    [self waitForElementToAppear:getStorageInfo shouldTap:YES];
    sleep(1);
    
    XCUIElement *getInfoSuccess = self.app.staticTexts[@"获取信息成功"];
    [self waitForElementToAppear:getInfoSuccess shouldTap:NO];
    
    XCUIElement *sure2 = self.app.buttons[@"确定"];
    [self waitForElementToAppear:sure2 shouldTap:YES];
    
    sleep(1);
    
    XCUIElement *removeData = self.app.webViews.firstMatch.staticTexts[@"移除数据"];
    [self waitForElementToAppear:removeData shouldTap:YES];
    sleep(1);
    
    XCUIElement *removeSuccess = self.app.staticTexts[@"移除数据成功"];
    [self waitForElementToAppear:removeSuccess shouldTap:NO];
    
    XCUIElement *sure3 = self.app.buttons[@"确定"];
    [self waitForElementToAppear:sure3 shouldTap:YES];
    
    sleep(1);
    
    XCUIElement *clearData = self.app.webViews.firstMatch.staticTexts[@"清理数据"];
    [self waitForElementToAppear:clearData shouldTap:YES];
    sleep(1);
    
    XCUIElement *clearSuccess = self.app.staticTexts[@"清除数据成功"];
    [self waitForElementToAppear:clearSuccess shouldTap:NO];
    
    XCUIElement *sure4 = self.app.buttons[@"确定"];
    [self waitForElementToAppear:sure4 shouldTap:YES];
    
}

@end
