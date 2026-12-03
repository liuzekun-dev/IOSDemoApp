//
//  ZekunViewTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2021/9/10.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunViewTest : XCTestCase

@property(nonatomic, strong)XCUIApplication *app;

@end

@implementation ZekunViewTest

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples_v12"];
//    self.app = [ZKUITestUtils appWithMiniAppName:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
}

- (void)testExample {
    //点击【视图容器】【view】
    
    XCUIElement *container = self.app.webViews.staticTexts[@"视图容器"];
    [self waitForElementToAppear:container shouldTap:YES];
    
    XCUIElement *subBtn = self.app.webViews.staticTexts[@"view"];
    [self waitForElementToAppear:subBtn shouldTap:YES];
    
    BOOL isExist = [self cheakElementExistWithContent:@"A" query:self.app.webViews.staticTexts];
    
    XCTAssertTrue(isExist,@"test fail");
    
}



@end
