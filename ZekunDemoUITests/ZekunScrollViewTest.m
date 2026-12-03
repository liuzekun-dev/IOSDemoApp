//
//  ZekunDemoUITests.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2021/8/31.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunScrollViewTest : XCTestCase

@property(nonatomic, strong)XCUIApplication *app;

@end

@implementation ZekunScrollViewTest

- (void)setUp {
    self.continueAfterFailure = NO;
//    self.app = [ZKUITestUtils appWithMiniAppName:@"ZekunExamples"];
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}


- (void)testExample {
    
    XCUIElement *contaner = self.app.webViews.staticTexts[@"视图容器"];
    [self waitForElementToAppear:contaner shouldTap:YES];
    
    XCUIElement *subBtn =self.app.webViews.staticTexts[@"scroll-view"];
    [self waitForElementToAppear:subBtn shouldTap:YES];
    
    BOOL result = [self cheakElementExistWithContent:@"A" query:self.app.webViews.staticTexts];
    XCTAssertTrue(result, @"can't find element");
    
    //点击【视图容器】【scroll-view】
//    [[ZKUITestUtils waitWithBlock:^__kindof NSObject * _Nullable{
//        return self.app.webViews.staticTexts[@"视图容器"];
//    }] tap];
    
//    XCUIElement *subBtn = [ZKUITestUtils waitWithBlock:^__kindof NSObject * _Nullable{
//        return self.app.webViews.staticTexts[@"scroll-view"];
//    }];
//
//    if (![subBtn waitForExistenceWithTimeout:TIME_OUT]) {
//        return;
//    }
//
//    [subBtn tap];
//
//    //检查元素
//    XCUIElement *element = [ZKUITestUtils waitWithBlock:^__kindof NSObject * _Nullable{
//        return [ZKUITestUtils findStaticText:@"A" withQuery:self.app.webViews];
//    }];
//    XCTAssertNotNil(element, @"can't find element");//找不到元素进断言 测试失败
}


@end
