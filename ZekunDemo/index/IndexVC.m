//
//  IndexVC.m
//  ZekunDemo
//

#import "IndexVC.h"
#import "MinipAPI.h"
#import "MinipLauncher.h"
#import "MinipListDataSource.h"
#import "DeveloperLogin.h"
#import "EventReporter.h"
#import <Masonry/Masonry.h>
#import <MBProgressHUD/MBProgressHUD.h>
#import <Toast/Toast.h>
#import <MJRefresh/MJRefresh.h>
#import <ScanKitFrameWork/ScanKitFrameWork.h>

@interface IndexVC () <UISearchBarDelegate, DefaultScanDelegate>

@property (nonatomic, strong) UISearchBar *searchBar;
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) MinipListDataSource *listDataSource;
@property (nonatomic, strong) ZKMinipSearchRequest *searchRequest;
@property (nonatomic, strong) MinipLauncher *launcher;

/// 当前列表数据（分页累加）。
@property (nonatomic, strong) NSMutableArray<ZKMinipInfo *> *items;

@end

@implementation IndexVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"发现";
    self.view.backgroundColor = [UIColor systemBackgroundColor];
    self.items = [NSMutableArray array];

    [self setupNavigationBarItems];
    [self setupUI];

    // 启动时清掉上次残留的跳转路径，避免每次打开都跳到调试页
    [[ZKStore shared] removeObjectForKey:ZKKeyLaunchPath];
}

- (void)setupNavigationBarItems {
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[UIImage systemImageNamed:@"clock.arrow.circlepath"]
                                                                            style:UIBarButtonItemStylePlain
                                                                           target:self
                                                                           action:@selector(onHistoryTapped)];
    self.navigationItem.leftBarButtonItem.accessibilityLabel = @"最近打开";

    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[UIImage systemImageNamed:@"qrcode.viewfinder"]
                                                                             style:UIBarButtonItemStylePlain
                                                                            target:self
                                                                            action:@selector(onScanTapped)];
    self.navigationItem.rightBarButtonItem.accessibilityLabel = @"扫一扫";
}

#pragma mark - UI

- (void)setupUI {
    [self.view addSubview:self.searchBar];
    [self.searchBar mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop);
        make.left.right.equalTo(self.view).inset(12);
        make.height.mas_equalTo(40);
    }];

    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.searchBar.mas_bottom).offset(8);
        make.left.right.bottom.equalTo(self.view);
    }];

    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissKeyboard)];
    tap.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tap];
}

- (void)dismissKeyboard {
    [self.view endEditing:YES];
}

#pragma mark - 搜索

- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {
    NSString *keyword = [searchBar.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    if (keyword.length < 2) {
        [self toast:@"关键词至少 2 个字符"];
        return;
    }
    [searchBar resignFirstResponder];
    [self beginNewSearchWithKeyword:keyword];
}

- (void)beginNewSearchWithKeyword:(NSString *)keyword {
    [self.items removeAllObjects];
    [self.tableView reloadData];
    [self.searchRequest resetPaging];
    [self.searchRequest searchWithKeyword:keyword success:^(ZKMinipPage *page, BOOL hasMore) {
        [self appendPage:page hasMore:hasMore];
    } failure:^(NSError *error) {
        [self toast:error.localizedDescription];
    }];
}

- (void)loadMore {
    // 没有过首次搜索时，上拉不做任何事
    if (self.items.count == 0) {
        [self.tableView.mj_footer endRefreshing];
        return;
    }
    [self.searchRequest loadNextPageWithSuccess:^(ZKMinipPage *page, BOOL hasMore) {
        [self appendPage:page hasMore:hasMore];
    } failure:^(NSError *error) {
        [self.tableView.mj_footer endRefreshing];
        [self toast:error.localizedDescription];
    }];
}

- (void)appendPage:(ZKMinipPage *)page hasMore:(BOOL)hasMore {
    [self.items addObjectsFromArray:page.appInfos];
    self.listDataSource.items = self.items;
    [self.tableView reloadData];

    self.tableView.mj_footer = hasMore ? self.tableView.mj_footer : nil;
    [self.tableView.mj_footer endRefreshing];

    if (self.items.count == 0) {
        [self toast:@"没有找到相关小程序"];
    }
}

#pragma mark - 启动

- (void)openMinip:(ZKMinipInfo *)info isTrial:(BOOL)isTrial {
    if (info.package.url.length == 0) {
        [self toast:@"该小程序没有可用的包"];
        return;
    }
    self.launcher.info = info;
    [self.launcher startInViewController:self isTrial:isTrial completion:^(BOOL success, NSString *message) {
        if (!success) {
            [self toast:message ?: @"启动失败"];
        }
    }];
}

#pragma mark - 扫码

- (void)onScanTapped {
    __weak typeof(self) weakSelf = self;
    [DeveloperLogin ensureLoginOnViewController:self allowAnonymous:YES completion:^(BOOL loggedIn) {
        __strong typeof(weakSelf) self = weakSelf;
        [self presentScannerWithLoggedIn:loggedIn];
    }];
}

- (void)presentScannerWithLoggedIn:(BOOL)loggedIn {
    HmsScanOptions *options = [[HmsScanOptions alloc] initWithScanFormatType:ALL Photo:YES];
    HmsDefaultScanViewController *scanner = [[HmsDefaultScanViewController alloc]
                                             initDefaultScanWithFormatType:options];
    scanner.modalPresentationStyle = UIModalPresentationFullScreen;
    scanner.defaultScanDelegate = self;
    [self presentViewController:scanner animated:YES completion:nil];

    if (!loggedIn) {
        // 未登录也能扫码看页面，但拿体验包会失败，提前告知比事后再报错更友好
        NSLog(@"[Zekun] scan without developer token; trial package query may fail");
    }
}

- (void)defaultScanDelegateForDicResult:(NSDictionary *)resultDic {
    [self handleScanResult:resultDic];
}

- (void)defaultScanImagePickerDelegateForImage:(UIImage *)image {
    NSDictionary *info = [HmsBitMap bitMapForImage:image
                                       withOptions:[[HmsScanOptions alloc] initWithScanFormatType:ALL Photo:YES]];
    [self handleScanResult:info];
}

/// 扫码结果分支：
///   WebSite -> 直接把 URL 透传给服务端查询
///   小程序码 -> JSON 里带 app_id + version，去拉体验包
- (void)handleScanResult:(NSDictionary *)scanInfo {
    NSDictionary *parser = scanInfo[@"parserDic"];
    NSString *sceneType = parser[@"sceneType"];

    if ([sceneType isEqualToString:@"WebSite"]) {
        NSString *url = scanInfo[@"text"];
        if (url.length == 0) {
            return;
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            self.searchBar.text = url;
            [self beginNewSearchWithKeyword:url];
        });
        return;
    }

    NSString *payload = parser[@"result"];
    NSDictionary *json = [self JSONObjectFromString:payload];
    NSDictionary *data = [json[@"data"] isKindOfClass:[NSDictionary class]] ? json[@"data"] : @{};
    NSString *appId = data[@"app_id"];
    NSString *version = data[@"version"];

    if (appId.length == 0) {
        [self toast:@"二维码内容无法识别"];
        return;
    }

    [self fetchTrialPackageWithAppId:appId version:version];
}

- (NSDictionary *)JSONObjectFromString:(NSString *)string {
    if (![string isKindOfClass:[NSString class]]) {
        return @{};
    }
    NSData *data = [string dataUsingEncoding:NSUTF8StringEncoding];
    id json = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
    return [json isKindOfClass:[NSDictionary class]] ? json : @{};
}

- (void)fetchTrialPackageWithAppId:(NSString *)appId version:(NSString *)version {
    __weak typeof(self) weakSelf = self;
    ZKMinipTrialRequest *request = [[ZKMinipTrialRequest alloc] init];
    [request fetchTrialWithAppId:appId version:version success:^(ZKMinipInfo *info) {
        __strong typeof(weakSelf) self = weakSelf;
        if (!info.package.url.length) {
            [self toast:@"未找到对应的体验包"];
            return;
        }
        [[EventReporter shared] reportEvent:appId
                                  eventName:@"startDownloadPack"
                                     params:@{ @"appName": info.appName ?: @"",
                                               @"appVersion": version ?: @"",
                                               @"timestamp": @(llround([[NSDate date] timeIntervalSince1970] * 1000.0)) }];
        [self openMinip:info isTrial:YES];
    } failure:^(NSError *error) {
        __strong typeof(weakSelf) self = weakSelf;
        NSString *message = error.localizedDescription;
        if ([error.domain isEqualToString:@"invalid.cert.identity"]) {
            message = @"登录已过期，请重新登录";
            [DeveloperLogin clearToken];
        }
        [self toast:message];
    }];
}

#pragma mark - 最近打开

- (void)onHistoryTapped {
    NSDictionary *stored = [[ZKStore shared] objectForKey:ZKKeyLastLaunchedApps];
    if (![stored isKindOfClass:[NSDictionary class]] || stored.count == 0) {
        [self toast:@"还没有打开过小程序"];
        return;
    }

    NSMutableArray<ZKMinipInfo *> *history = [NSMutableArray array];
    for (NSData *data in [stored allValues]) {
        if (![data isKindOfClass:[NSData class]]) {
            continue;
        }
        NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
        ZKMinipInfo *info = [ZKMinipInfo fromDictionary:json];
        if (info) {
            [history addObject:info];
        }
    }

    [self.items removeAllObjects];
    [self.items addObjectsFromArray:history];
    self.listDataSource.items = self.items;
    [self.tableView reloadData];
    self.tableView.mj_footer = nil;
    self.searchBar.text = nil;
    [self.searchRequest resetPaging];
}

#pragma mark - 工具

- (void)toast:(NSString *)message {
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.view makeToast:message];
    });
}

#pragma mark - Lazy

- (UISearchBar *)searchBar {
    if (!_searchBar) {
        _searchBar = [[UISearchBar alloc] init];
        _searchBar.placeholder = @"搜索小程序";
        _searchBar.searchBarStyle = UISearchBarStyleMinimal;
        _searchBar.delegate = self;
        _searchBar.showsCancelButton = NO;
    }
    return _searchBar;
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
        _tableView.dataSource = self.listDataSource;
        _tableView.delegate = self.listDataSource;

        __weak typeof(self) weakSelf = self;
        _tableView.mj_footer = [MJRefreshAutoNormalFooter footerWithRefreshingBlock:^{
            __strong typeof(weakSelf) self = weakSelf;
            [self loadMore];
        }];
        _tableView.mj_footer.hidden = YES;
    }
    return _tableView;
}

- (MinipListDataSource *)listDataSource {
    if (!_listDataSource) {
        _listDataSource = [[MinipListDataSource alloc] init];
        __weak typeof(self) weakSelf = self;
        _listDataSource.openHandler = ^(ZKMinipInfo *info) {
            __strong typeof(weakSelf) self = weakSelf;
            [self openMinip:info isTrial:NO];
        };
    }
    return _listDataSource;
}

- (ZKMinipSearchRequest *)searchRequest {
    if (!_searchRequest) {
        _searchRequest = [[ZKMinipSearchRequest alloc] init];
    }
    return _searchRequest;
}

- (MinipLauncher *)launcher {
    if (!_launcher) {
        _launcher = [[MinipLauncher alloc] init];
    }
    return _launcher;
}

@end
