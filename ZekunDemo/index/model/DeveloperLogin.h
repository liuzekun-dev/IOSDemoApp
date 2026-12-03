//
//  DeveloperLogin.h
//  ZekunDemo
//
//  扫码前的开发者登录状态检查。
//
//  原工程的问题：登录弹窗里有个叫「直接扫码」的按钮，点下去只调用 complete(YES)，
//  并没有真的登录，之后依赖 token 的接口必然失败。这里把按钮语义改成
//  「暂不登录」，并明确告知未登录时能做什么、不能做什么。
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface DeveloperLogin : NSObject

/// token 有效期（秒）。超过后要求重新登录。
@property (nonatomic, class, readonly) NSTimeInterval tokenTTL;

/// 本地是否持有未过期的 token。
+ (BOOL)hasValidToken;

/// 清除本地 token。
+ (void)clearToken;

/// 确保已登录；未登录时在给定控制器上弹出登录框。
/// @param allowAnonymous 为 YES 时，用户可选择"暂不登录"并继续（调用方需自行处理无 token 的分支）
+ (void)ensureLoginOnViewController:(UIViewController *)viewController
                     allowAnonymous:(BOOL)allowAnonymous
                         completion:(nullable void(^)(BOOL loggedIn))completion;

@end

NS_ASSUME_NONNULL_END
