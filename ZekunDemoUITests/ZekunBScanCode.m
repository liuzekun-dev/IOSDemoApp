//
//  ZekunScanCode.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/24.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunBScanCode : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;

@end

@implementation ZekunBScanCode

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
    
    
    
    XCUIElement *ui = self.app.webViews.staticTexts[@"设备"];
    [self waitForElementToAppear:ui shouldTap:YES];
    
    XCUIElement *canIIUse = self.app.webViews.staticTexts[@"扫码"];
    [self waitForElementToAppear:canIIUse shouldTap:YES];
    sleep(1);
    
    XCUIElement *get = self.app.webViews.firstMatch.staticTexts[@"扫码"];
    [self waitForElementToAppear:get shouldTap:YES];
    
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
    
    NSPredicate *pre = [NSPredicate predicateWithFormat:@"label CONTAINS %@",@"scanAlbume"];
    XCUIElement *scanAlbume = [self.app.buttons matchingPredicate:pre].firstMatch;
    [self waitForElementToAppear:scanAlbume shouldTap:YES];
    
    sleep(1);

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
    
    if (@available(iOS 14.0, *)) {
        NSPredicate *pre1 = [NSPredicate predicateWithFormat:@"label CONTAINS %@",@"Photo"];
        XCUIElement *image = [self.app.images matchingPredicate:pre1].firstMatch;
        [self waitForElementToAppear:image shouldTap:YES];
    }else {
        NSLocale *local = [NSLocale currentLocale];
        NSString *languageCode = [local objectForKey:NSLocaleLanguageCode];
        if ([languageCode containsString:@"zh"]) {
            NSPredicate *pre1 = [NSPredicate predicateWithFormat:@"label CONTAINS %@",@"时刻"];
            XCUIElement *image = [self.app.tables.cells matchingPredicate:pre1].firstMatch;
            [self waitForElementToAppear:image shouldTap:YES];
            sleep(1);
            
//            NSPredicate *pre2 = [NSPredicate predicateWithFormat:@"label CONTAINS %@",@"照片"];
            XCUIElement *image1 = self.app.collectionViews.cells.firstMatch;
            [self waitForElementToAppear:image1 shouldTap:YES];
        }else {
            NSPredicate *pre1 = [NSPredicate predicateWithFormat:@"label CONTAINS %@",@"Moments"];
            XCUIElement *image = [self.app.tables.cells matchingPredicate:pre1].firstMatch;
            [self waitForElementToAppear:image shouldTap:YES];
            sleep(1);
            
//            NSPredicate *pre2 = [NSPredicate predicateWithFormat:@"label CONTAINS %@",@"Photo"];
            XCUIElement *image1 = self.app.collectionViews.cells.firstMatch;
            [self waitForElementToAppear:image1 shouldTap:YES];
        }

    }
    

    
}

@end
