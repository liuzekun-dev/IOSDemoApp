//
//  ZekunImageComponentTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2021/9/22.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunImageComponentTest : XCTestCase

@property(nonatomic, strong)XCUIApplication *app;

@end

@implementation ZekunImageComponentTest

- (void)setUp {
    self.continueAfterFailure = NO;
//    self.app = [ZKUITestUtils appWithMiniAppName:@"ZekunExamples"];
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testImagePage {
    
    XCUIElement *media = self.app.webViews.staticTexts[@"媒体组件"];
    [self waitForElementToAppear:media shouldTap:YES];

    XCUIElement *subBtn = self.app.webViews.staticTexts[@"image"];
    [self waitForElementToAppear:subBtn shouldTap:YES];

    BOOL exist = [self cheakElementExistWithContent:@"image" query:self.app.staticTexts];
    XCTAssertTrue(exist, @"navigate to image page failed");

    
//    NSPredicate *pre = [NSPredicate predicateWithFormat:@"label == %@",@"aspectFit：保持纵横比缩放图片，使图片的长边能完全显示出来"];
    XCUIElement *element = self.app.webViews.firstMatch;
    [self waitForElementToAppear:element shouldTap:NO];
//    [self waitForElementToAppear:element shouldTap:YES];
    [element swipeUp];
    [element swipeUp];
    [ZKUITestUtils tapNavigationBarBack:self.app];

    exist = [self cheakElementExistWithContent:@"小程序官方组件展示" query:self.app.staticTexts];
    XCTAssertTrue(exist, @"navigateBack failed");
            
//    [[ZKUITestUtils waitWithBlock:^__kindof NSObject * _Nullable{
//        return self.app.webViews.staticTexts[@"媒体组件"];
//    }] tap];
//
//    XCUIElement *subBtn = [ZKUITestUtils waitWithBlock:^__kindof NSObject * _Nullable{
//        return self.app.webViews.staticTexts[@"image"];
//    }];
//
//    if (![subBtn waitForExistenceWithTimeout:TIME_OUT]) {
//        return;
//    };
//
//    [subBtn tap];
//
//    //检查元素
//    XCUIElement *result = [ZKUITestUtils waitWithBlock:^__kindof NSObject * _Nullable{
//        return self.app.staticTexts[@"image"];
//    }];
//    XCTAssertTrue([result waitForExistenceWithTimeout:TIME_OUT], @"navigate to image page failed");
////
//    XCUIElement *element = [ZKUITestUtils waitWithBlock:^__kindof NSObject * _Nullable{
//        return [ZKUITestUtils findStaticText:@"aspectFit：保持纵横比缩放图片，使图片的长边能完全显示出来" withQuery:self.app.webViews];
//    }];
//
//    [element tap];
//    [element swipeUp];
//    [element swipeUp];
//
//    [ZKUITestUtils tapNavigationBarBack:self.app];
//    result = [ZKUITestUtils waitWithBlock:^__kindof NSObject * _Nullable{
//        return self.app.staticTexts[@"小程序官方组件展示"];
//    }];
//    XCTAssertTrue([result waitForExistenceWithTimeout:TIME_OUT], @"navigateBack failed");
}

@end
