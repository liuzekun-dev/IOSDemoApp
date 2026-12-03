//
//  RunningVC.m
//  ZekunDemo
//

#import "RunningVC.h"
#import "RunningDataSource.h"
#import "EventReporter.h"
#import <MacleKit/MacleSdk.h>
#import <Masonry/Masonry.h>

@interface RunningVC ()

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) RunningDataSource *listDataSource;
@property (nonatomic, strong) UISwitch *clearDataSwitch;
@property (nonatomic, strong) UITextView *appIdsTextView;
@property (nonatomic, strong) UILabel *emptyLabel;

@end

@implementation RunningVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"运行中";
    self.view.backgroundColor = [UIColor systemBackgroundColor];
    [self setupUI];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self reload];
}

#pragma mark - UI

- (void)setupUI {
    UILabel *tip = [self labelWithText:@"按 appId 批量停止（每行一个）："];
    [self.view addSubview:tip];

    [self.view addSubview:self.appIdsTextView];
    [self.view addSubview:self.clearDataSwitch];
    [self.view addSubview:self.tableView];
    [self.view addSubview:self.emptyLabel];

    UIButton *stopSelected = [self buttonWithTitle:@"停止指定小程序" action:@selector(onStopSelected)];
    UIButton *stopAll = [self buttonWithTitle:@"停止全部" action:@selector(onStopAll)];
    [self.view addSubview:stopSelected];
    [self.view addSubview:stopAll];

    [tip mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
        make.left.equalTo(self.view).offset(16);
    }];
    [self.appIdsTextView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(tip.mas_bottom).offset(8);
        make.left.right.equalTo(self.view).inset(16);
        make.height.mas_equalTo(64);
    }];
    [self.clearDataSwitch mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.appIdsTextView.mas_bottom).offset(8);
        make.left.equalTo(self.view).offset(16);
    }];
    [stopSelected mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.clearDataSwitch);
        make.left.equalTo(self.clearDataSwitch.mas_right).offset(16);
    }];
    [stopAll mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.clearDataSwitch);
        make.right.equalTo(self.view).offset(-16);
    }];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.clearDataSwitch.mas_bottom).offset(12);
        make.left.right.bottom.equalTo(self.view);
    }];
    [self.emptyLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self.tableView);
    }];
}

- (UILabel *)labelWithText:(NSString *)text {
    UILabel *label = [[UILabel alloc] init];
    label.text = text;
    label.font = [UIFont systemFontOfSize:13];
    label.textColor = [UIColor secondaryLabelColor];
    return label;
}

- (UIButton *)buttonWithTitle:(NSString *)title action:(SEL)action {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    [button setTitle:title forState:UIControlStateNormal];
    [button addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return button;
}

#pragma mark - 数据

- (void)reload {
    NSArray<MacleAppSnapshot *> *apps = [MacleSdk getRunningApps];
    self.listDataSource.snapshots = apps;
    [self.tableView reloadData];
    self.emptyLabel.hidden = apps.count > 0;
}

#pragma mark - 操作

- (void)onStopSelected {
    NSArray<NSString *> *appIds = [self appIdsFromTextView];
    if (appIds.count == 0) {
        return;
    }
    [MacleSdk stopAppWithAppIdList:appIds needClearData:self.clearDataSwitch.isOn];
    storeCleanup(appIds);
    [self reload];
}

- (void)onStopAll {
    [MacleSdk stopAllApps:self.clearDataSwitch.isOn];
    [[ZKStore shared] removeObjectForKey:ZKKeyLastLaunchedApps];
    [self reload];
}

- (NSArray<NSString *> *)appIdsFromTextView {
    NSString *text = self.appIdsTextView.text ?: @"";
    NSMutableArray<NSString *> *appIds = [NSMutableArray array];
    for (NSString *line in [text componentsSeparatedByCharactersInSet:[NSCharacterSet newlineCharacterSet]]) {
        NSString *trimmed = [line stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
        if (trimmed.length) {
            [appIds addObject:trimmed];
        }
    }
    return appIds;
}

/// 停止后要把"最近打开"里的记录一起清掉，否则首页历史里还能点到一个已删除的小程序。
static void storeCleanup(NSArray<NSString *> *appIds) {
    if (appIds.count == 0) {
        return;
    }
    NSDictionary *stored = [[ZKStore shared] objectForKey:ZKKeyLastLaunchedApps];
    if (![stored isKindOfClass:[NSDictionary class]]) {
        return;
    }
    NSMutableDictionary *updated = [stored mutableCopy];
    [updated removeObjectsForKeys:appIds];
    [[ZKStore shared] setObject:updated forKey:ZKKeyLastLaunchedApps];
}

#pragma mark - Lazy

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.dataSource = self.listDataSource;
        _tableView.delegate = self.listDataSource;
    }
    return _tableView;
}

- (RunningDataSource *)listDataSource {
    if (!_listDataSource) {
        _listDataSource = [[RunningDataSource alloc] init];
        __weak typeof(self) weakSelf = self;
        _listDataSource.onKill = ^(MacleAppSnapshot *snapshot) {
            __strong typeof(weakSelf) self = weakSelf;
            NSString *appId = snapshot.appId;
            if (appId.length == 0) {
                return;
            }
            [MacleSdk stopAppWithAppIdList:@[ appId ] needClearData:self.clearDataSwitch.isOn];
            storeCleanup(@[ appId ]);
            [[EventReporter shared] clearEventsForAppId:appId];
            [self reload];
        };
    }
    return _listDataSource;
}

- (UISwitch *)clearDataSwitch {
    if (!_clearDataSwitch) {
        _clearDataSwitch = [[UISwitch alloc] init];
        _clearDataSwitch.on = NO;
    }
    return _clearDataSwitch;
}

- (UITextView *)appIdsTextView {
    if (!_appIdsTextView) {
        _appIdsTextView = [[UITextView alloc] init];
        _appIdsTextView.font = [UIFont monospacedSystemFontOfSize:13 weight:UIFontWeightRegular];
        _appIdsTextView.backgroundColor = [UIColor secondarySystemBackgroundColor];
        _appIdsTextView.layer.cornerRadius = 8;
        _appIdsTextView.textContainerInset = UIEdgeInsetsMake(8, 8, 8, 8);
        _appIdsTextView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    }
    return _appIdsTextView;
}

- (UILabel *)emptyLabel {
    if (!_emptyLabel) {
        _emptyLabel = [[UILabel alloc] init];
        _emptyLabel.text = @"暂无运行中的小程序";
        _emptyLabel.font = [UIFont systemFontOfSize:15];
        _emptyLabel.textColor = [UIColor tertiaryLabelColor];
    }
    return _emptyLabel;
}

@end
