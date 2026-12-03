//
//  ZekunHostBridge.m
//  ZekunDemo
//

#import "ZekunHostBridge.h"
#import "SettingVC.h"
#import <MacleKit/MacleSdk.h>
#import <MacleKit/MacleAuthorityScope.h>

/// 支付权限的 ID，注册与校验必须一致。
static NSString * const ZKAuthorityPayment = @"Payment";

@implementation ZekunHostBridge

#pragma mark - SDK 初始化

+ (void)initializeSDK {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSLog(@"[Zekun] MacleKit version: %@", [MacleSdk sdkVerion]);

        NSMutableDictionary *options = [NSMutableDictionary dictionary];
        options[@"maxRunningAppsNum"] = @(10);       // 同时可运行的小程序个数
        options[@"allowInvalidSSLCert"] = @(NO);     // 生产环境一律不放开证书校验
        options[@"enableLog"] = @(NO);
        options[@"serviceOrigin"] = [ZKBackend shared].serviceHost;

        [MacleSdk initSdkEnvironmentWithOptions:options];

        [self registerAuthorities];
        [self registerExtensionAPIs];
    });
}

#pragma mark - 扩展权限

+ (void)registerAuthorities {
    MacleAuthorityScope *payment = [[MacleAuthorityScope alloc] initAuthWithId:ZKAuthorityPayment
                                                                         name:@"支付权限"
                                                                         type:PERMISSION
                                                                  description:@"用于在小程序内完成下单支付"];
    [MacleSdk registerExternAuthority:payment];
}

#pragma mark - 扩展 API

+ (void)registerExtensionAPIs {
    [self registerLocaleAPI];
    [self registerTokenAPI];
    [self registerPaymentAPI];
    [self registerHostPageAPI];
    [self registerBackendURLAPI];
    [self registerDiagnosticsAPI];
}

/// getAppLocale：让小程序拿到宿主当前语言。
+ (void)registerLocaleAPI {
    [MacleSdk registerExternApi:@"getAppLocale" handler:^(id dataParam, UIViewController *VC, MacleApiReqCallback callback) {
        NSString *language = [[NSLocale preferredLanguages] firstObject] ?: @"en";
        NSString *tag = [[language componentsSeparatedByString:@"-"] firstObject] ?: @"en";
        if (callback) {
            callback(0, @{ @"language": tag });
        }
    }];
}

/// getMiniAppToken：下发当前小程序的会话 token。
+ (void)registerTokenAPI {
    [MacleSdk registerExternApi:@"getMiniAppToken" handler:^(id dataParam, UIViewController *VC, MacleApiReqCallback callback) {
        if (callback) {
            callback(0, @{ @"token": [self sessionToken] });
        }
    }];
}

/// startPay：宿主自己的支付流程。
+ (void)registerPaymentAPI {
    [MacleSdk registerExternApi:@"startPay" handler:^(id dataParam, UIViewController *VC, MacleApiReqCallback callback) {
        [MacleSdk checkAuthority:ZKAuthorityPayment allowHandler:^{
            [self presentPaymentPasswordOnController:VC callback:callback];
        } denyHandler:^{
            if (callback) {
                callback(-1, @{ @"res": @"用户未授予支付权限" });
            }
        }];
    }];
}

+ (void)presentPaymentPasswordOnController:(UIViewController *)presenting
                                  callback:(nullable MacleApiReqCallback)callback {
    if (!presenting) {
        return;
    }
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:nil
                                                                   message:@"请输入支付密码"
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
        if (callback) {
            callback(-2, @{ @"res": @"用户取消支付" });
        }
    }]];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = @"支付密码";
        textField.secureTextEntry = YES;
        textField.keyboardType = UIKeyboardTypeNumberPad;
    }];

    __weak typeof(alert) weakAlert = alert;
    [alert addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        NSString *password = weakAlert.textFields.firstObject.text ?: @"";
        // 真实项目：把 password 交给宿主支付网关校验，绝不回传给小程序
        if (callback) {
            callback(0, @{
                @"token": password.length ? [self sessionToken] : @"",
                @"tradeType": @"zekunTest",
                @"lang": [[NSLocale preferredLanguages] firstObject] ?: @"en",
            });
        }
    }]];

    [presenting presentViewController:alert animated:YES completion:nil];
}

/// startAppPage：小程序可以反向拉起宿主的原生页面。
+ (void)registerHostPageAPI {
    [MacleSdk registerExternApi:@"startAppPage" handler:^(id dataParam, UIViewController *VC, MacleApiReqCallback callback) {
        if (!VC) {
            return;
        }
        SettingVC *settings = [[SettingVC alloc] init];
        [VC presentViewController:settings animated:YES completion:nil];
        if (callback) {
            callback(0, @{ @"resultCode": @"0" });
        }
    }];
}

/// getBackendServerUrl：把宿主业务后端地址交给小程序，
/// 避免小程序把域名写死，也便于按环境切换。
+ (void)registerBackendURLAPI {
    [MacleSdk registerExternApi:@"getBackendServerUrl" handler:^(id dataParam, UIViewController *VC, MacleApiReqCallback callback) {
        if (callback) {
            callback(0, @{ @"url": [AppConfig shared].jsServerUrl ?: @"" });
        }
    }];
}

/// 诊断类接口，仅 DEBUG 下注册。
+ (void)registerDiagnosticsAPI {
#if DEBUG
    [MacleSdk registerExternApi:@"simulateMemoryWarning" handler:^(id dataParam, UIViewController *VC, MacleApiReqCallback callback) {
        UIApplication *app = [UIApplication sharedApplication];
        if ([app respondsToSelector:@selector(_performMemoryWarning)]) {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
            [app performSelector:@selector(_performMemoryWarning)];
#pragma clang diagnostic pop
        }
    }];
#endif
}

/// 示例 token。真实项目请接宿主的会话管理，不要返回硬编码值。
+ (NSString *)sessionToken {
    return [[ZKStore shared] stringForKey:ZKKeyAccessToken] ?: @"";
}

@end
