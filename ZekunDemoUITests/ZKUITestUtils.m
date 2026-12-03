//
//  ZKUITestUtils.m
//  ZekunDemoUITests
//

#import "ZKUITestUtils.h"

const NSTimeInterval ZKUITestTimeout = 15;

@implementation ZKUITestUtils

+ (nullable XCUIElement *)waitForElement:(nullable XCUIElement *)element timeout:(NSTimeInterval)timeout {
    if (!element) {
        XCTFail(@"待等待的元素为 nil");
        return nil;
    }
    NSPredicate *exists = [NSPredicate predicateWithFormat:@"exists == true"];
    XCTNSPredicateExpectation *expectation =
        [[XCTNSPredicateExpectation alloc] initWithPredicate:exists object:element];
    XCTWaiterResult result = [XCTWaiter waitForExpectations:@[ expectation ] timeout:timeout];
    if (result != XCTWaiterResultCompleted) {
        XCTFail(@"元素未在 %.0f 秒内出现: %@", timeout, element);
        return nil;
    }
    return element;
}

+ (nullable XCUIElement *)waitForElementWithoutAssertion:(nullable XCUIElement *)element
                                                 timeout:(NSTimeInterval)timeout {
    if (!element) {
        return nil;
    }
    NSPredicate *exists = [NSPredicate predicateWithFormat:@"exists == true"];
    XCTNSPredicateExpectation *expectation =
        [[XCTNSPredicateExpectation alloc] initWithPredicate:exists object:element];
    XCTWaiterResult result = [XCTWaiter waitForExpectations:@[ expectation ] timeout:timeout];
    return result == XCTWaiterResultCompleted ? element : nil;
}

+ (nullable XCUIApplication *)launchWithMiniProgramNamed:(NSString *)name {
    if (name.length == 0) {
        return nil;
    }
    XCUIApplication *app = [[XCUIApplication alloc] init];
    [app launch];

    XCUIElement *tabBar = [self waitForElement:app.tabBars.firstMatch timeout:ZKUITestTimeout];
    if (!tabBar) {
        return nil;
    }

    XCUIElement *searchField = app.searchFields.firstMatch;
    if (![self waitForElement:searchField timeout:ZKUITestTimeout]) {
        return nil;
    }
    [searchField tap];
    [searchField typeText:name];
    [searchField typeText:@"\n"];

    XCUIElementQuery *cells = app.tables.firstMatch.cells;
    XCUIElement *firstCell = [self waitForElement:cells.firstMatch timeout:ZKUITestTimeout];
    if (!firstCell) {
        return nil;
    }
    [firstCell.buttons[@"打开"] tap];

    return app;
}

@end
