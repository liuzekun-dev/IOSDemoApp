//
//  ZekunCanIUse.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/21.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunCanIUse : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunCanIUse

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}


- (void)testExample {
    XCUIElement *instance = self.app.tabBars.buttons[@"接口"];
    [self waitForElementToAppear:instance shouldTap:YES];
    
    XCUIElement *ui = self.app.webViews.staticTexts[@"基础"];
    [self waitForElementToAppear:ui shouldTap:YES];
    
    XCUIElement *canIIUse = self.app.webViews.staticTexts[@"canIUse"];
    [self waitForElementToAppear:canIIUse shouldTap:YES];
    sleep(1);
    
    XCUIElement *get = self.app.webViews.firstMatch.staticTexts[@"request.object.method.GET"];
    [self waitForElementToAppear:get shouldTap:YES];
    
    XCUIElement *result = self.app.webViews.firstMatch.staticTexts[@"API结果是:true"];
    [self waitForElementToAppear:result shouldTap:NO];
    
    XCUIElement *OPTI = self.app.webViews.firstMatch.staticTexts[@"request.object.method.OPTI"];
    [self waitForElementToAppear:OPTI shouldTap:YES];
    
    result = self.app.webViews.firstMatch.staticTexts[@"API结果是:false"];
    [self waitForElementToAppear:result shouldTap:NO];
    
    XCUIElement *method = self.app.webViews.firstMatch.staticTexts[@"request.object.method"];
    [self waitForElementToAppear:method shouldTap:YES];
    
    result = self.app.webViews.firstMatch.staticTexts[@"API结果是:true"];
    [self waitForElementToAppear:result shouldTap:NO];
    
    XCUIElement *meth = self.app.webViews.firstMatch.staticTexts[@"request.object.meth"];
    [self waitForElementToAppear:meth shouldTap:YES];
    
    result = self.app.webViews.firstMatch.staticTexts[@"API结果是:false"];
    [self waitForElementToAppear:result shouldTap:NO];
    
    XCUIElement *object = self.app.webViews.firstMatch.staticTexts[@"request.object"];
    [self waitForElementToAppear:object shouldTap:YES];
    
    result = self.app.webViews.firstMatch.staticTexts[@"API结果是:true"];
    [self waitForElementToAppear:result shouldTap:NO];
    
    XCUIElement *obj = self.app.webViews.firstMatch.staticTexts[@"request.obj"];
    [self waitForElementToAppear:obj shouldTap:YES];
    
    result = self.app.webViews.firstMatch.staticTexts[@"API结果是:false"];
    [self waitForElementToAppear:result shouldTap:NO];
    
    XCUIElement *request = self.app.webViews.firstMatch.staticTexts[@"request"];
    [self waitForElementToAppear:request shouldTap:YES];
    
    result = self.app.webViews.firstMatch.staticTexts[@"API结果是:true"];
    [self waitForElementToAppear:result shouldTap:NO];
    
    XCUIElement *reque = self.app.webViews.firstMatch.staticTexts[@"reque"];
    [self waitForElementToAppear:reque shouldTap:YES];
    
    result = self.app.webViews.firstMatch.staticTexts[@"API结果是:false"];
    [self waitForElementToAppear:result shouldTap:NO];
    
    [self.app.webViews.firstMatch swipeUp];
    
    XCUIElement *defaultt = self.app.webViews.firstMatch.staticTexts[@"button.size.default"];
    [self waitForElementToAppear:defaultt shouldTap:YES];
    
    result = self.app.webViews.firstMatch.staticTexts[@"组件结果是:true"];
    [self waitForElementToAppear:result shouldTap:NO];
    
    XCUIElement *defau = self.app.webViews.firstMatch.staticTexts[@"button.size.defau"];
    [self waitForElementToAppear:defau shouldTap:YES];
    
    result = self.app.webViews.firstMatch.staticTexts[@"组件结果是:false"];
    [self waitForElementToAppear:result shouldTap:NO];
    
    XCUIElement *size = self.app.webViews.firstMatch.staticTexts[@"button.size"];
    [self waitForElementToAppear:size shouldTap:YES];
    
    result = self.app.webViews.firstMatch.staticTexts[@"组件结果是:true"];
    [self waitForElementToAppear:result shouldTap:NO];
    
    XCUIElement *si = self.app.webViews.firstMatch.staticTexts[@"button.si"];
    [self waitForElementToAppear:si shouldTap:YES];
    
    result = self.app.webViews.firstMatch.staticTexts[@"组件结果是:false"];
    [self waitForElementToAppear:result shouldTap:NO];
    
    XCUIElement *button = self.app.webViews.firstMatch.staticTexts[@"button"];
    [self waitForElementToAppear:button shouldTap:YES];
    
    result = self.app.webViews.firstMatch.staticTexts[@"组件结果是:true"];
    [self waitForElementToAppear:result shouldTap:NO];
    
    XCUIElement *butt = self.app.webViews.firstMatch.staticTexts[@"butt"];
    [self waitForElementToAppear:butt shouldTap:YES];
    
    result = self.app.webViews.firstMatch.staticTexts[@"组件结果是:false"];
    [self waitForElementToAppear:result shouldTap:NO];
}

@end
