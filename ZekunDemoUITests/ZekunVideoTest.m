//
//  ZekunVideoTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/27.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"


@interface ZekunVideoTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunVideoTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples_v12"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    //只简单检测是否能显示video，其他功能的需要手动验证
    XCUIElement *formBtn = self.app.webViews.staticTexts[@"媒体组件"];
    [self waitForElementToAppear:formBtn shouldTap:YES];
    
    XCUIElement *inputBtn = self.app.webViews.staticTexts[@"video"];
    [self waitForElementToAppear:inputBtn shouldTap:YES];
    
    sleep(2);
    XCUIElement *play = self.app.buttons[@"zekun video play button"];
    [self waitForElementToAppear:play shouldTap:YES];
    
    XCUIElement *mute = self.app.buttons[@"zekun video mute button"];
    [self waitForElementToAppear:mute shouldTap:YES];
    
    XCUIElement *full = self.app.buttons[@"zekun video full button"];
    [self waitForElementToAppear:full shouldTap:YES];
    
    full = self.app.buttons[@"zekun video full button"];
    [self waitForElementToAppear:full shouldTap:YES];
    
    XCUIElement *webPlay = self.app.webViews.staticTexts[@"播放"];
    [self waitForElementToAppear:webPlay shouldTap:YES];

    XCUIElement *webPause = self.app.webViews.staticTexts[@"暂停"];
    [self waitForElementToAppear:webPause shouldTap:YES];

    XCUIElement *fieldBtn = self.app.webViews.staticTexts[@"跳转位置"];
    [self waitForElementToAppear:fieldBtn shouldTap:NO];

    CGRect frame = fieldBtn.frame;
    CGPoint point = CGPointMake(frame.origin.x + 100, frame.origin.y + 10);
    XCUICoordinate *reloadCoo = [self.app coordinateWithNormalizedOffset:CGVectorMake(0, 0)];
    CGVector offset = CGVectorMake(point.x, point.y);
    [[reloadCoo coordinateWithOffset:offset] tap];

    XCUIElement *field = self.app.webViews.textFields.firstMatch;
    [field typeText:@"100"];
    
    [fieldBtn tap];
    
    sleep(2);
    
    XCUIElement *webSeek = self.app.webViews.staticTexts[@"跳转到指定位置(单位：秒)"];
    [self waitForElementToAppear:webSeek shouldTap:YES];
    
    sleep(2);
    
}

@end
