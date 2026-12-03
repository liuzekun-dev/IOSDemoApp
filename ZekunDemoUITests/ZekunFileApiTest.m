//
//  ZekunFileApiTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/11.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"
@interface ZekunFileApiTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunFileApiTest

- (void)setUp {
    self.app = [self launchWithMiniProgramNamed:@"ZekunExampless"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
  
    [self navigatorToApi:self.app];
    
    XCUIElement *media = self.app.webViews.staticTexts[@"媒体"];
    [self waitForElementToAppear:media shouldTap:YES];
    
    [self.app.webViews.firstMatch swipeUp];
    
    XCUIElement *file = self.app.webViews.staticTexts[@"文件"];
    [self waitForElementToAppear:file shouldTap:YES];
    
    sleep(1);
    
    XCUIElement *selectFileLabel = self.app.webViews.staticTexts[@"请选择文件"];
    
    [self waitForElementToAppear:selectFileLabel shouldTap:NO];
    
    CGRect frame = selectFileLabel.frame;
    
    CGPoint point = CGPointMake(frame.origin.x + frame.size.width/2, frame.origin.y - 20);
    
    XCUICoordinate * coordinate = [self.app coordinateWithNormalizedOffset:CGVectorMake(0, 0)];
    CGVector offset = CGVectorMake(point.x, point.y);
    
    [[coordinate coordinateWithOffset:offset] tap];
    
    XCUIElement *selectImage = self.app.buttons[@"Select from the phone album"];
    [self waitForElementToAppear:selectImage shouldTap:YES];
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
    XCUIElement *cell = self.app.collectionViews.cells.firstMatch;
    [self waitForElementToAppear:cell shouldTap:YES];
    
    NSPredicate *pree = [NSPredicate predicateWithFormat:@"label CONTAINS %@",@"Done"];
    XCUIElement *done = [self.app.buttons matchingPredicate:pree].firstMatch;
    
    [self waitForElementToAppear:done shouldTap:YES];
    
    sleep(2);
    
    [self.app.webViews.firstMatch swipeUp];
    
    XCUIElement *saveFileBtn = self.app.webViews.staticTexts[@"获取文件信息"];
    [self waitForElementToAppear:saveFileBtn shouldTap:YES];
    sleep(1);
    NSPredicate *preee = [NSPredicate predicateWithFormat:@"label CONTAINS %@",@"digest:"];
    XCUIElementQuery *alert = [self.app.webViews.firstMatch.staticTexts matchingPredicate:preee];
    if (alert.count == 1) {
        NSString *label = alert.firstMatch.label;
        if (![label containsString:@"digest:"] || label.length == @"digest:".length) {
            XCTAssertTrue(alert.count == 1,@"getFileInfo fail");
        }
    }else {
        XCTAssertTrue(alert.count == 1,@"getFileInfo fail");
    }
    
    XCUIElement *saveBtn = self.app.webViews.firstMatch.staticTexts[@"保存文件"].firstMatch;
    [self waitForElementToAppear:saveBtn shouldTap:YES];
    
    sleep(1);
    NSPredicate *preeee = [NSPredicate predicateWithFormat:@"label CONTAINS %@",@"保存成功"];
    XCUIElementQuery *alert1 = [self.app.alerts matchingPredicate:preeee];
    XCTAssertTrue(alert1.count == 1,@"savefile fail");
    
    XCUIElement *sureBtn1 = self.app.alerts.buttons[@"确定"];
    
    [self waitForElementToAppear:sureBtn1 shouldTap:YES];
    
    sleep(1);
    
    XCUIElement *getSavedFileInfoBtn = self.app.webViews.firstMatch.staticTexts[@"获取本地文件信息"].firstMatch;
    [self waitForElementToAppear:getSavedFileInfoBtn shouldTap:YES];
    
    sleep(1);
    NSPredicate *pree1e = [NSPredicate predicateWithFormat:@"label CONTAINS %@",@"createTime:"];
    XCUIElementQuery *alert2 = [self.app.webViews.firstMatch.staticTexts matchingPredicate:pree1e];
    if (alert2.count == 1) {
        NSString *label = alert2.firstMatch.label;
        if (![label containsString:@"createTime:"] || label.length == @"createTime:".length) {
            XCTAssertTrue(alert2.count == 1,@"getSavedFileInfo fail");
        }
    }else {
        XCTAssertTrue(alert2.count == 1,@"getSavedFileInfo fail");
    }
    
    sleep(1);
    
    XCUIElement *getSavedFilListBtn = self.app.webViews.firstMatch.staticTexts[@"获取本地文件列表"].firstMatch;
    [self waitForElementToAppear:getSavedFilListBtn shouldTap:YES];
    
    sleep(1);
    NSPredicate *pree2e = [NSPredicate predicateWithFormat:@"label CONTAINS %@",@"mafile:"];
    XCUIElementQuery *alert3 = [self.app.webViews.firstMatch.staticTexts matchingPredicate:pree2e];
    if (alert3.count == 1) {
        NSString *label = alert3.firstMatch.label;
        if (![label containsString:@"mafile:"] || label.length == @"mafile:".length) {
            XCTAssertTrue(alert3.count == 1,@"getSavedFileList fail");
        }
    }else {
        XCTAssertTrue(alert3.count == 1,@"getSavedFileList fail");
    }
    
    sleep(1);
    
    XCUIElement *removeBtn = self.app.webViews.firstMatch.staticTexts[@"删除本地缓存文件"];
    [self waitForElementToAppear:removeBtn shouldTap:YES];
    
    sleep(0.5);

    XCUIElement * success = self.app.staticTexts[@"删除成功"];
    [self waitForElementToAppear:success shouldTap:NO];
    
    sleep(1);
    
    
}

@end
