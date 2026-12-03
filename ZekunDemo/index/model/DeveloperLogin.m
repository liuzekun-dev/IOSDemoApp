//
//  DeveloperLogin.m
//  ZekunDemo
//

#import "DeveloperLogin.h"
#import "AccessTokenAPI.h"
#import <MBProgressHUD/MBProgressHUD.h>

@implementation DeveloperLogin

+ (NSTimeInterval)tokenTTL {
    return 3500;
}

+ (BOOL)hasValidToken {
    NSString *token = [[ZKStore shared] stringForKey:ZKKeyAccessToken];
    if (token.length == 0) {
        return NO;
    }
    NSInteger issuedAt = [[ZKStore shared] integerForKey:ZKKeyAccessTokenTime];
    if (issuedAt <= 0) {
        return NO;
    }
    NSTimeInterval now = [[NSDate date] timeIntervalSince1970];
    return (now - issuedAt) < self.tokenTTL;
}

+ (void)clearToken {
    [[ZKStore shared] removeObjectForKey:ZKKeyAccessToken];
    [[ZKStore shared] setInteger:0 forKey:ZKKeyAccessTokenTime];
}

+ (void)ensureLoginOnViewController:(UIViewController *)viewController
                     allowAnonymous:(BOOL)allowAnonymous
                         completion:(void (^)(BOOL))completion {
    if (!viewController) {
        return;
    }
    if ([self hasValidToken]) {
        if (completion) {
            completion(YES);
        }
        return;
    }

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"开发者登录"
                                                                   message:@"搜索与扫码需要开发者账号，登录后 token 有效期为 1 小时左右。"
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = @"邮箱账号";
        textField.keyboardType = UIKeyboardTypeEmailAddress;
        textField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    }];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = @"密码";
        textField.secureTextEntry = YES;
    }];

    __weak typeof(alert) weakAlert = alert;
    [alert addAction:[UIAlertAction actionWithTitle:@"登录" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        NSString *account = weakAlert.textFields.firstObject.text ?: @"";
        NSString *password = weakAlert.textFields.lastObject.text ?: @"";
        [self loginWithAccount:account password:password onViewController:viewController completion:completion];
    }]];

    if (allowAnonymous) {
        [alert addAction:[UIAlertAction actionWithTitle:@"暂不登录" style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
            if (completion) {
                completion(NO);
            }
        }]];
    } else {
        [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
            if (completion) {
                completion(NO);
            }
        }]];
    }

    [viewController presentViewController:alert animated:YES completion:nil];
}

+ (void)loginWithAccount:(NSString *)account
                password:(NSString *)password
      onViewController:(UIViewController *)viewController
              completion:(void (^)(BOOL))completion {
    [MBProgressHUD showHUDAddedTo:viewController.view animated:YES];

    ZKDeveloperLoginRequest *request = [[ZKDeveloperLoginRequest alloc] init];
    [request loginWithAccount:account password:password success:^(NSString *token) {
        [MBProgressHUD hideHUDForView:viewController.view animated:YES];
        [self toastOnViewController:viewController message:@"登录成功"];
        if (completion) {
            completion(YES);
        }
    } failure:^(NSError *error) {
        [MBProgressHUD hideHUDForView:viewController.view animated:YES];
        [self toastOnViewController:viewController message:error.localizedDescription ?: @"登录失败"];
        if (completion) {
            completion(NO);
        }
    }];
}

+ (void)toastOnViewController:(UIViewController *)viewController message:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:nil
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [viewController presentViewController:alert animated:YES completion:nil];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [alert dismissViewControllerAnimated:YES completion:nil];
    });
}

@end
