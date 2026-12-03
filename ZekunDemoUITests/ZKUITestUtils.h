//
//  ZKUITestUtils.h
//  ZekunDemoUITests
//

#import <XCTest/XCTest.h>

NS_ASSUME_NONNULL_BEGIN

/// UI 测试公共等待时长（秒）。
FOUNDATION_EXPORT const NSTimeInterval ZKUITestTimeout;

@interface ZKUITestUtils : NSObject

/// 等待元素出现，超时则断言失败。
+ (nullable XCUIElement *)waitForElement:(nullable XCUIElement *)element timeout:(NSTimeInterval)timeout;

/// 等待元素出现，超时返回 nil 不断言（用于可选元素）。
+ (nullable XCUIElement *)waitForElementWithoutAssertion:(nullable XCUIElement *)element
                                                 timeout:(NSTimeInterval)timeout;

/// 启动 App 并进入指定小程序。
+ (nullable XCUIApplication *)launchWithMiniProgramNamed:(NSString *)name;

@end

NS_ASSUME_NONNULL_END
