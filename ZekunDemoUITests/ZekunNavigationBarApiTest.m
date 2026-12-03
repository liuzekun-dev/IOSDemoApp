//
//  ZekunNavigationBarApiTest.m
//  ZekunDemoUITests
//
//  Created by Zekun on 2021/10/26.
//

#import <XCTest/XCTest.h>
#import "ZKUITestUtils.h"
#import "XCTestCase+Zekun.h"

@interface ZekunNavigationBarApiTest : XCTestCase
@property(nonatomic, strong)XCUIApplication *app;
@end

@implementation ZekunNavigationBarApiTest

- (void)setUp {
    self.continueAfterFailure = NO;
//    self.app = [ZKUITestUtils appWithMiniAppName:@"ApiTest"];
    self.app = [self launchWithMiniProgramNamed:@"ZekunExamples"];
}

- (void)tearDown {
    [self.app terminate];
    
}

- (void)testSetNavigationBarTitle {
    
    XCUIElement *instance = self.app.tabBars.buttons[@"接口"];
    [self waitForElementToAppear:instance shouldTap:YES];
    
    XCUIElement *UI = self.app.webViews.staticTexts[@"UI"];
    [self waitForElementToAppear:UI shouldTap:YES];
    
    XCUIElement *setNaviTitleBtn = self.app.webViews.staticTexts[@"设置界面标题"];
    [self waitForElementToAppear:setNaviTitleBtn shouldTap:YES];
    
    XCUIElement *textField = self.app.webViews.textFields.firstMatch;
    [self waitForElementToAppear:textField shouldTap:NO];
    sleep(1);
    [textField tap];
    sleep(1);
    [textField tap];
    sleep(1);
    [textField typeText:@"newTitle"];
    sleep(1);
    [textField typeText:@"\n"];
    sleep(1);
    
    NSString *title = [textField value];
  
    XCTAssertTrue([title isEqualToString:@"newTitle"],@"setNavigationBarTitle failed");
    
    XCUIElement *settingBtn = self.app.webViews.staticTexts[@"设置"];
    [self waitForElementToAppear:settingBtn shouldTap:YES];
    
    BOOL exist = [self cheakElementExistWithContent:@"newTitle" query:self.app.staticTexts];
  
    XCTAssertTrue(exist,@"setNavigationBarTitle failed");

    
}

@end
