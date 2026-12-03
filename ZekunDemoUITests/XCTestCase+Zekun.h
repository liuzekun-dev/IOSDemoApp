//
//  XCTestCase+Zekun.h
//  ZekunDemoUITests
//
//  小程序 UI 测试的公共断言与操作方法。
//

#import <XCTest/XCTest.h>

NS_ASSUME_NONNULL_BEGIN

@interface XCTestCase (Zekun)

/// 等待元素出现（失败即断言），不点击。
- (void)waitForElementToAppear:(nullable id)element shouldTap:(BOOL)tapIt;

/// 等待元素出现（失败不断言，用于可选元素）。
- (void)waitForElementToAppearWithOutExpection:(nullable id)element shouldTap:(BOOL)tapIt;

/// 等待元素查询满足谓词，例如 @"count > 0"。
- (void)waitForElementQueryToAppear:(nullable id)element predicate:(NSString *)predicate;

/// 在查询结果里匹配指定数量、指定下标、满足谓词的元素。
- (nullable XCUIElement *)matchElementWithQuery:(XCUIElementQuery *)query
                                          count:(NSInteger)count
                                          index:(NSInteger)index
                                      predicate:(NSPredicate *)predicate;

/// 递归查找包含指定文案的元素。
- (BOOL)cheakElementExistWithContent:(NSString *)content query:(nullable XCUIElementQuery *)query;

/// 启动 App、切到设置页确认环境、再搜索并打开指定小程序。
- (nullable XCUIApplication *)launchWithMiniProgramNamed:(NSString *)name;

/// 切到「接口」Tab。
- (void)navigatorToApi:(XCUIApplication *)app;

/// 从设备主屏卸载指定名称的 App（可重复调用直到卸载干净）。
- (void)deleteAllAppWithAppName:(NSString *)appName;

// ---- 便捷别名 ----
- (void)zk_waitForElement:(nullable id)element;
- (void)zk_tapElement:(nullable id)element;
- (nullable XCUIElement *)zk_findText:(NSString *)text inQuery:(nullable XCUIElementQuery *)query;

@end

NS_ASSUME_NONNULL_END
