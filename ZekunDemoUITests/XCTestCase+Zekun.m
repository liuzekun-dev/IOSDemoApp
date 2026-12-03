//
//  XCTestCase+Zekun.m
//  ZekunDemoUITests
//

#import "XCTestCase+Zekun.h"
#import "ZKUITestUtils.h"

@implementation XCTestCase (Zekun)

#pragma mark - 等待

- (void)waitForElementToAppear:(id)element shouldTap:(BOOL)tapIt {
    [self zk_waitWithElement:element predicate:@"exists == true" shouldTap:tapIt assertOnTimeout:YES];
}

- (void)waitForElementToAppearWithOutExpection:(id)element shouldTap:(BOOL)tapIt {
    [self zk_waitWithElement:element predicate:@"exists == true" shouldTap:tapIt assertOnTimeout:NO];
}

- (void)waitForElementQueryToAppear:(id)element predicate:(NSString *)predicate {
    [self zk_waitWithElement:element predicate:predicate shouldTap:NO assertOnTimeout:YES];
}

- (void)zk_waitWithElement:(id)element
                 predicate:(NSString *)predicate
                 shouldTap:(BOOL)tapIt
           assertOnTimeout:(BOOL)assertOnTimeout {
    if (!element) {
        if (assertOnTimeout) {
            XCTFail(@"待等待的元素为 nil");
        }
        return;
    }

    NSPredicate *condition = [NSPredicate predicateWithFormat:predicate];
    XCTNSPredicateExpectation *expectation =
        [[XCTNSPredicateExpectation alloc] initWithPredicate:condition object:element];
    XCTWaiterResult result = [XCTWaiter waitForExpectations:@[ expectation ] timeout:ZKUITestTimeout];

    if (result != XCTWaiterResultCompleted) {
        if (assertOnTimeout) {
            XCTFail(@"元素未在 %.0f 秒内出现: %@", ZKUITestTimeout, element);
        }
        return;
    }
    if (tapIt && [element isKindOfClass:[XCUIElement class]]) {
        [(XCUIElement *)element tap];
    }
}

#pragma mark - 匹配

- (XCUIElement *)matchElementWithQuery:(XCUIElementQuery *)query
                                 count:(NSInteger)count
                                 index:(NSInteger)index
                             predicate:(NSPredicate *)predicate {
    if (!query || !predicate) {
        return nil;
    }
    XCUIElementQuery *matched = [query matchingPredicate:predicate];
    [self waitForElementQueryToAppear:matched predicate:[NSString stringWithFormat:@"count == %ld", (long)count]];

    NSArray<XCUIElement *> *elements = matched.allElementsBoundByIndex;
    if (index < 0 || index >= (NSInteger)elements.count) {
        XCTFail(@"索引 %ld 超出匹配结果数量 %lu", (long)index, (unsigned long)elements.count);
        return nil;
    }
    return elements[index];
}

- (BOOL)cheakElementExistWithContent:(NSString *)content query:(XCUIElementQuery *)query {
    if (!query) {
        return NO;
    }
    for (XCUIElement *element in query.allElementsBoundByIndex) {
        if (element.staticTexts[content].exists
            || [element.value containsString:content]
            || [element.label containsString:content]) {
            return YES;
        }
        XCUIElementQuery *children = [element childrenMatchingType:XCUIElementTypeAny];
        if (children.count > 0 && [self cheakElementExistWithContent:content query:children]) {
            return YES;
        }
    }
    return NO;
}

#pragma mark - 导航

- (XCUIApplication *)launchWithMiniProgramNamed:(NSString *)name {
    if (name.length == 0) {
        return nil;
    }
    XCUIApplication *app = [[XCUIApplication alloc] init];
    [app launch];
    [self waitForElementToAppear:app shouldTap:NO];

    XCUIElement *tabBar = app.tabBars.firstMatch;
    [self waitForElementToAppear:tabBar shouldTap:NO];

    // 先在设置页确认环境，保证后续请求打到预期后端
    [self waitForElementToAppear:tabBar.buttons[@"设置"] shouldTap:YES];
    [self waitForElementToAppear:tabBar.buttons[@"首页"] shouldTap:YES];

    XCUIElement *searchField = app.searchFields.firstMatch;
    [self waitForElementToAppear:searchField shouldTap:NO];
    [searchField tap];
    [searchField typeText:name];
    [searchField typeText:@"\n"];

    XCUIElementQuery *cells = app.tables.firstMatch.cells;
    [self waitForElementQueryToAppear:cells predicate:@"count > 0"];
    [self waitForElementToAppear:cells.buttons[@"打开"].firstMatch shouldTap:YES];

    return app;
}

- (void)navigatorToApi:(XCUIApplication *)app {
    BOOL isEnglish = [[[NSLocale currentLocale] objectForKey:NSLocaleLanguageCode] isEqual:@"en"];
    NSString *title = isEnglish ? @"API" : @"接口";
    [self waitForElementToAppear:app.tabBars.buttons[title] shouldTap:YES];
}

#pragma mark - 卸载

- (void)deleteAllAppWithAppName:(NSString *)appName {
    if (appName.length == 0) {
        return;
    }
    XCUIApplication *springboard = [[XCUIApplication alloc] initWithBundleIdentifier:@"com.apple.springboard"];
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"label == %@", appName];
    XCUIElementQuery *icons = [springboard.icons matchingPredicate:predicate];

    NSInteger guard = 0;
    while (icons.count > 0 && guard++ < 10) {
        XCUIElement *icon = icons.firstMatch;
        [icon pressForDuration:2];

        // iOS 14+ 弹出的是 collection 样式的菜单
        XCUIElementQuery *removeButtons = [springboard.collectionViews.buttons matchingPredicate:
                                           [NSPredicate predicateWithFormat:@"label == %@ OR label == %@", @"移除App", @"Remove App"]];
        if (removeButtons.count > 0) {
            [removeButtons.firstMatch tap];
            [self zk_confirmUninstallOnSpringboard:springboard];
        } else if (icon.buttons.count > 0) {
            // 旧版本：图标右上角出现删除按钮
            [icon.buttons.firstMatch tap];
            XCUIElementQuery *alertButtons = springboard.alerts.buttons;
            [self waitForElementQueryToAppear:alertButtons predicate:@"count >= 1"];
            [alertButtons.allElementsBoundByIndex.lastObject tap];
        } else {
            break;
        }
        [[XCUIDevice sharedDevice] pressButton:XCUIDeviceButtonHome];
    }
}

- (void)zk_confirmUninstallOnSpringboard:(XCUIApplication *)springboard {
    XCUIElementQuery *alerts = springboard.alerts;
    [self waitForElementQueryToAppear:alerts predicate:@"count == 1"];
    [self waitForElementQueryToAppear:alerts.buttons predicate:@"count > 1"];
    [self waitForElementToAppear:alerts.buttons.allElementsBoundByIndex.lastObject shouldTap:YES];
}

#pragma mark - 别名

- (void)zk_waitForElement:(id)element {
    [self waitForElementToAppear:element shouldTap:NO];
}

- (void)zk_tapElement:(id)element {
    [self waitForElementToAppear:element shouldTap:YES];
}

- (XCUIElement *)zk_findText:(NSString *)text inQuery:(XCUIElementQuery *)query {
    if (!query) {
        return nil;
    }
    for (XCUIElement *element in query.allElementsBoundByIndex) {
        if (element.staticTexts[text].exists
            || [element.value containsString:text]
            || [element.label containsString:text]) {
            return element;
        }
    }
    return nil;
}

@end
