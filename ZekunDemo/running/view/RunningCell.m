//
//  RunningCell.m
//  ZekunDemo
//

#import "RunningCell.h"
#import <Masonry/Masonry.h>

@interface RunningCell ()
@property (nonatomic, strong) UILabel *appIdLabel;
@property (nonatomic, strong) UIButton *killButton;
@property (nonatomic, strong) UIView *separator;
@end

@implementation RunningCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    self.selectionStyle = UITableViewCellSelectionStyleNone;

    [self.contentView addSubview:self.appIdLabel];
    [self.contentView addSubview:self.killButton];
    [self.contentView addSubview:self.separator];

    [self.appIdLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.contentView).offset(16);
        make.centerY.equalTo(self.contentView);
        make.right.equalTo(self.killButton.mas_left).offset(-12);
    }];
    [self.killButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.contentView).offset(-16);
        make.centerY.equalTo(self.contentView);
        make.size.mas_equalTo(CGSizeMake(64, 30));
    }];
    [self.separator mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.appIdLabel);
        make.right.bottom.equalTo(self.contentView);
        make.height.mas_equalTo(1.0 / [UIScreen mainScreen].scale);
    }];
}

- (void)setSnapshot:(MacleAppSnapshot *)snapshot {
    _snapshot = snapshot;
    self.appIdLabel.text = snapshot.appId;
}

- (void)onKillTapped {
    if (self.onKill) {
        self.onKill(self.snapshot);
    }
}

- (UILabel *)appIdLabel {
    if (!_appIdLabel) {
        _appIdLabel = [[UILabel alloc] init];
        _appIdLabel.font = [UIFont systemFontOfSize:15];
        _appIdLabel.textColor = [UIColor labelColor];
        _appIdLabel.lineBreakMode = NSLineBreakByTruncatingMiddle;
    }
    return _appIdLabel;
}

- (UIButton *)killButton {
    if (!_killButton) {
        _killButton = [UIButton buttonWithType:UIButtonTypeSystem];
        _killButton.backgroundColor = [UIColor secondarySystemBackgroundColor];
        _killButton.layer.cornerRadius = 15;
        _killButton.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
        [_killButton setTitle:@"停止" forState:UIControlStateNormal];
        [_killButton addTarget:self action:@selector(onKillTapped) forControlEvents:UIControlEventTouchUpInside];
    }
    return _killButton;
}

- (UIView *)separator {
    if (!_separator) {
        _separator = [[UIView alloc] init];
        _separator.backgroundColor = [UIColor separatorColor];
    }
    return _separator;
}

@end
