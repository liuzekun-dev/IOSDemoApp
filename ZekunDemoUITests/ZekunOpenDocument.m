//
//  ZekunOpenDocument.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2022/1/24.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"


@interface ZekunOpenDocument : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunOpenDocument

- (void)setUp {
    self.continueAfterFailure = NO;
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples_v12s"];
}

- (void)tearDown {
    [self.app terminate];
}
- (void)testExample {
//    XCUIElement *instance = self.app.tabBars.buttons[@"接口"];
//    [self waitForElementToAppear:instance shouldTap:YES];
    
    [self navigatorToApi:self.app];
    
    XCUIElement *media = self.app.webViews.staticTexts[@"媒体"];
    [self waitForElementToAppear:media shouldTap:YES];
    
    [self.app.webViews.firstMatch swipeUp];
    
    XCUIElement *file = self.app.webViews.staticTexts[@"文档打开"];
    [self waitForElementToAppear:file shouldTap:YES];
    
    sleep(1);
    
    XCUIElement *file1 = self.app.webViews.firstMatch.staticTexts[@"打开文件"];
    [self waitForElementToAppear:file1 shouldTap:YES];
    
    sleep(3);
    
    
    XCUIElementQuery *textviews;
    if (@available(iOS 13.0, *)) {
        NSPredicate *predicate = [NSPredicate predicateWithFormat:@"value CONTAINS %@",@"安卓集成文档"];
        textviews = [self.app.textViews matchingPredicate:predicate];
    }else {
        NSPredicate *predicate = [NSPredicate predicateWithFormat:@"label CONTAINS %@",@"安卓集成文档"];
        textviews = [self.app.otherElements matchingPredicate:predicate];
    }
        
        
        
    XCTAssertTrue(textviews.count > 0,@"openDocument fail");
}

@end
