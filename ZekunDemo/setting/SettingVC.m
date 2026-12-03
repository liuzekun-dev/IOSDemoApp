//
//  SettingVC.m
//  ZekunDemo
//

#import "SettingVC.h"
#import "MinipDownloader.h"
#import "SandboxPaths.h"
#import "DeveloperLogin.h"
#import <MacleKit/MacleSdk.h>
#import <Masonry/Masonry.h>
#import <MBProgressHUD/MBProgressHUD.h>

/// 基础库可选的下载源。索引与实际发布渠道对应，按需增减。
static NSArray<NSDictionary<NSString *, NSString *> *> *ZKFrameworkSources(void) {
    return @[
        @{ @"title": @"ES5（公有云）",   @"url": @"https://127.0.0.1:8443/framework/framework_es5/framework.zip" },
        @{ @"title": @"ES6（公有云）",   @"url": @"https://127.0.0.1:8443/framework/framework_es6/framework.zip" },
        @{ @"title": @"ES5（私有云）",   @"url": @"http://10.0.0.101/pkg/framework_es5.zip" },
        @{ @"title": @"ES6（私有云）",   @"url": @"http://10.0.0.101/pkg/framework_es6.zip" },
    ];
}

@interface SettingVC () <UITextFieldDelegate>

@property (nonatomic, strong) UISegmentedControl *environmentSegment;
@property (nonatomic, strong) UITextField *serviceHostField;
@property (nonatomic, strong) UITextField *frameworkUrlField;
@property (nonatomic, strong) UITextField *launchPathField;
@property (nonatomic, strong) UISwitch *homeButtonSwitch;
@property (nonatomic, strong) UISwitch *obsProxySwitch;
@property (nonatomic, strong) UITextView *statusTextView;

@end

@implementation SettingVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"设置";
    self.view.backgroundColor = [UIColor systemBackgroundColor];
    [self setupUI];
    [self refreshControls];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self refreshStatus];
}

#pragma mark - UI

- (void)setupUI {
    UIScrollView *scrollView = [[UIScrollView alloc] init];
    scrollView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    [self.view addSubview:scrollView];
    [scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];

    UIStackView *stack = [[UIStackView alloc] init];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 12;
    stack.alignment = UIStackViewAlignmentFill;
    [scrollView addSubview:stack];
    [stack mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(scrollView).inset(UIEdgeInsetsMake(16, 16, 32, 16));
        make.width.equalTo(scrollView).offset(-32);
    }];

    [stack addArrangedSubview:[self sectionLabel:@"运行环境"]];
    self.environmentSegment = [[UISegmentedControl alloc] init];
    NSArray<ZKEnvironment *> *environments = [AppConfig shared].environments;
    for (NSInteger index = 0; index < environments.count; index++) {
        [self.environmentSegment insertSegmentWithTitle:environments[index].name atIndex:index animated:NO];
    }
    [self.environmentSegment addTarget:self action:@selector(onEnvironmentChanged:)
                      forControlEvents:UIControlEventValueChanged];
    [stack addArrangedSubview:self.environmentSegment];

    [stack addArrangedSubview:[self sectionLabel:@"私有云域名（仅 Private 环境生效）"]];
    self.serviceHostField = [self textFieldWithPlaceholder:@"http://10.0.0.10" delegate:self];
    [stack addArrangedSubview:self.serviceHostField];

    [stack addArrangedSubview:[self sectionLabel:@"基础库地址"]];
    self.frameworkUrlField = [self textFieldWithPlaceholder:@"framework.zip 下载地址" delegate:self];
    [stack addArrangedSubview:self.frameworkUrlField];

    UIStackView *frameworkButtons = [self horizontalButtonsWithTitles:@[ @"选择常用源", @"更新基础库" ]
                                                              actions:@[ NSStringFromSelector(@selector(onChooseFrameworkSource)),
                                                                         NSStringFromSelector(@selector(onUpdateFramework)) ]];
    [stack addArrangedSubview:frameworkButtons];

    [stack addArrangedSubview:[self sectionLabel:@"启动时跳转的页面路径（留空则打开首页）"]];
    self.launchPathField = [self textFieldWithPlaceholder:@"/pages/index/index" delegate:self];
    [stack addArrangedSubview:self.launchPathField];

    [stack addArrangedSubview:[self switchRowWithTitle:@"跳转后显示回首页按钮" switchView:self.homeButtonSwitch]];
    [stack addArrangedSubview:[self switchRowWithTitle:@"私有云下载走 OBS 代理" switchView:self.obsProxySwitch]];

    [stack addArrangedSubview:[self sectionLabel:@"维护"]];
    UIStackView *maintenance = [self horizontalButtonsWithTitles:@[ @"清除包缓存", @"清除登录态" ]
                                                         actions:@[ NSStringFromSelector(@selector(onClearCache)),
                                                                    NSStringFromSelector(@selector(onClearLogin)) ]];
    [stack addArrangedSubview:maintenance];

    [stack addArrangedSubview:[self sectionLabel:@"当前状态"]];
    self.statusTextView = [[UITextView alloc] init];
    self.statusTextView.editable = NO;
    self.statusTextView.font = [UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightRegular];
    self.statusTextView.backgroundColor = [UIColor secondarySystemBackgroundColor];
    self.statusTextView.layer.cornerRadius = 8;
    self.statusTextView.textContainerInset = UIEdgeInsetsMake(8, 8, 8, 8);
    [self.statusTextView.heightAnchor constraintEqualToConstant:180].active = YES;
    [stack addArrangedSubview:self.statusTextView];
}

- (UILabel *)sectionLabel:(NSString *)text {
    UILabel *label = [[UILabel alloc] init];
    label.text = text;
    label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    label.textColor = [UIColor secondaryLabelColor];
    label.numberOfLines = 0;
    return label;
}

- (UITextField *)textFieldWithPlaceholder:(NSString *)placeholder delegate:(id<UITextFieldDelegate>)delegate {
    UITextField *field = [[UITextField alloc] init];
    field.placeholder = placeholder;
    field.font = [UIFont systemFontOfSize:14];
    field.borderStyle = UITextBorderStyleRoundedRect;
    field.delegate = delegate;
    field.autocorrectionType = UITextAutocorrectionTypeNo;
    field.autocapitalizationType = UITextAutocapitalizationTypeNone;
    field.returnKeyType = UIReturnKeyDone;
    [field.heightAnchor constraintEqualToConstant:40].active = YES;
    return field;
}

- (UIView *)switchRowWithTitle:(NSString *)title switchView:(UISwitch *)switchView {
    UILabel *label = [[UILabel alloc] init];
    label.text = title;
    label.font = [UIFont systemFontOfSize:14];

    UIStackView *row = [[UIStackView alloc] initWithArrangedItems:@[ label, switchView ]];
    row.axis = UILayoutConstraintAxisHorizontal;
    row.alignment = UIStackViewAlignmentCenter;
    row.distribution = UIStackViewDistributionEqualSpacing;
    return row;
}

- (UIStackView *)horizontalButtonsWithTitles:(NSArray<NSString *> *)titles actions:(NSArray<NSString *> *)actions {
    NSMutableArray *buttons = [NSMutableArray array];
    for (NSInteger index = 0; index < titles.count; index++) {
        UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
        button.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
        [button setTitle:titles[index] forState:UIControlStateNormal];
        SEL selector = NSSelectorFromString(actions[index]);
        [button addTarget:self action:selector forControlEvents:UIControlEventTouchUpInside];
        [buttons addObject:button];
    }
    UIStackView *row = [[UIStackView alloc] initWithArrangedItems:buttons];
    row.axis = UILayoutConstraintAxisHorizontal;
    row.distribution = UIStackViewDistributionFillEqually;
    return row;
}

#pragma mark - 状态同步

- (void)refreshControls {
    NSInteger index = [[AppConfig shared] environments].count > 0
                    ? [[[AppConfig shared] environments] indexOfObject:[AppConfig shared].current]
                    : 0;
    self.environmentSegment.selectedSegmentIndex = MAX(index, 0);
    self.serviceHostField.text = [ZKBackend shared].serviceHost;
    self.frameworkUrlField.text = [[ZKStore shared] stringForKey:ZKKeyFrameworkUrl]
                               ?: ZKFrameworkSources().firstObject[@"url"];
    self.launchPathField.text = [[ZKStore shared] stringForKey:ZKKeyLaunchPath] ?: @"";
    self.homeButtonSwitch.on = [[ZKStore shared] boolForKey:ZKKeyShowHomeButton];
    self.obsProxySwitch.on = [[ZKStore shared] boolForKey:ZKKeyUseObsProxy];
    [self refreshStatus];
}

- (void)refreshStatus {
    ZKEnvironment *environment = [AppConfig shared].current;
    NSMutableString *text = [NSMutableString string];

    [text appendFormat:@"环境: %@ (%@)\n",
        environment.name,
        environment.deployment == ZKDeploymentPrivate ? @"私有云" : @"公有云"];
    [text appendFormat:@"搜索接口: %@\n", [AppConfig shared].appQueryUrl];
    [text appendFormat:@"基础库地址: %@\n", [[ZKStore shared] stringForKey:ZKKeyFrameworkUrl] ?: @"(默认)"];
    [text appendFormat:@"登录状态: %@\n", [DeveloperLogin hasValidToken] ? @"已登录" : @"未登录"];
    [text appendFormat:@"OAuth 凭据: %@\n",
        ([ZKBackend oauthClientId].length ? @"已配置" : @"未配置（设置 ZK_OAUTH_* 环境变量）")];

    NSArray<MacleAppSnapshot *> *running = [MacleSdk getRunningApps];
    [text appendFormat:@"\n运行中实例: %lu\n", (unsigned long)running.count];
    for (MacleAppSnapshot *snapshot in running) {
        [text appendFormat:@"  - %@\n", snapshot.appId];
    }

    self.statusTextView.text = text;
}

#pragma mark - 动作

- (void)onEnvironmentChanged:(UISegmentedControl *)segment {
    [[AppConfig shared] selectEnvironmentAtIndex:segment.selectedSegmentIndex];
    [self refreshStatus];
}

- (void)textFieldDidEndEditing:(UITextField *)textField {
    if (textField == self.serviceHostField) {
        [[ZKStore shared] setString:textField.text forKey:ZKKeyServiceHost];
    } else if (textField == self.frameworkUrlField) {
        [[ZKStore shared] setString:textField.text forKey:ZKKeyFrameworkUrl];
    } else if (textField == self.launchPathField) {
        [[ZKStore shared] setString:textField.text forKey:ZKKeyLaunchPath];
    }
    [self refreshStatus];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    return YES;
}

- (void)onChooseFrameworkSource {
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"选择基础库源"
                                                                    message:nil
                                                             preferredStyle:UIAlertControllerStyleActionSheet];
    for (NSDictionary *source in ZKFrameworkSources()) {
        [sheet addAction:[UIAlertAction actionWithTitle:source[@"title"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            self.frameworkUrlField.text = source[@"url"];
            [[ZKStore shared] setString:source[@"url"] forKey:ZKKeyFrameworkUrl];
            [self refreshStatus];
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:sheet animated:YES completion:nil];
}

- (void)onUpdateFramework {
    NSString *url = self.frameworkUrlField.text;
    if (url.length == 0) {
        return;
    }
    [MBProgressHUD showHUDAddedTo:self.view animated:YES];

    __weak typeof(self) weakSelf = self;
    [[MinipDownloader shared] download:url progress:nil success:^(NSString *temporaryPath) {
        __strong typeof(weakSelf) self = weakSelf;
        BOOL ok = [MacleSdk releaseFrameworkFileToRunPath:temporaryPath];
        [MBProgressHUD hideHUDForView:self.view animated:YES];
        [self alertWithMessage:ok ? @"基础库更新成功" : @"基础库解压失败"];
    } failure:^(NSError *error) {
        __strong typeof(weakSelf) self = weakSelf;
        [MBProgressHUD hideHUDForView:self.view animated:YES];
        [self alertWithMessage:error.localizedDescription ?: @"下载失败"];
    }];
}

- (void)onClearCache {
    NSString *root = [SandboxPaths cacheRootPath];
    NSError *error = nil;
    [[NSFileManager defaultManager] removeItemAtPath:root error:&error];
    [[ZKStore shared] removeObjectForKey:ZKKeyLastLaunchedApps];
    if (error) {
        [self alertWithMessage:error.localizedDescription];
        return;
    }
    [self toast:@"包缓存已清除"];
}

- (void)onClearLogin {
    [DeveloperLogin clearToken];
    [self toast:@"登录态已清除"];
    [self refreshStatus];
}

#pragma mark - 轻提示

- (void)toast:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:nil
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [self presentViewController:alert animated:YES completion:nil];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [alert dismissViewControllerAnimated:YES completion:nil];
    });
}

- (void)alertWithMessage:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:nil
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"好" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
