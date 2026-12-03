//
//  MinipCell.m
//  ZekunDemo
//

#import "MinipCell.h"
#import "UIColor+Hex.h"
#import <Masonry/Masonry.h>
#import <SDWebImage/SDWebImage.h>

@interface MinipCell ()
@property (nonatomic, strong) UIImageView *iconView;
@property (nonatomic, strong) UILabel *nameLabel;
@property (nonatomic, strong) UILabel *descLabel;
@property (nonatomic, strong) UIButton *openButton;
@property (nonatomic, strong) UIView *separator;
@end

@implementation MinipCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    self.selectionStyle = UITableViewCellSelectionStyleNone;
    self.contentView.backgroundColor = [UIColor systemBackgroundColor];

    [self.contentView addSubview:self.iconView];
    [self.contentView addSubview:self.nameLabel];
    [self.contentView addSubview:self.descLabel];
    [self.contentView addSubview:self.openButton];
    [self.contentView addSubview:self.separator];

    [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.contentView).offset(15);
        make.centerY.equalTo(self.contentView);
        make.size.mas_equalTo(CGSizeMake(52, 52));
    }];
    [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.iconView.mas_right).offset(12);
        make.top.equalTo(self.iconView).offset(2);
        make.right.lessThanOrEqualTo(self.openButton.mas_left).offset(-8);
    }];
    [self.descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLabel);
        make.bottom.equalTo(self.iconView).offset(-2);
        make.right.lessThanOrEqualTo(self.openButton.mas_left).offset(-8);
    }];
    [self.openButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.contentView).offset(-15);
        make.centerY.equalTo(self.contentView);
        make.size.mas_equalTo(CGSizeMake(64, 28));
    }];
    [self.separator mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLabel);
        make.right.bottom.equalTo(self.contentView);
        make.height.mas_equalTo(1.0 / [UIScreen mainScreen].scale);
    }];
}

- (void)setInfo:(ZKMinipInfo *)info {
    _info = info;
    [self.iconView sd_setImageWithURL:[NSURL URLWithString:info.appLogo ?: @""]
                     placeholderImage:[UIImage systemImageNamed:@"app"]];
    self.nameLabel.text = info.appName;
    self.descLabel.text = info.appDesc.length ? info.appDesc : info.appSlogan;

    // 服务暂停时置灰按钮并给出原因
    BOOL suspended = info.serviceStatus != 0;
    self.openButton.enabled = !suspended;
    [self.openButton setTitle:suspended ? @"不可用" : @"打开" forState:UIControlStateNormal];
    [self.openButton setTitleColor:suspended ? [UIColor tertiaryLabelColor] : [UIColor systemBlueColor]
                          forState:UIControlStateNormal];
}

- (void)onOpenTapped:(UIButton *)sender {
    if (self.openHandler) {
        self.openHandler(self.info);
    }
}

#pragma mark - Lazy

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.layer.cornerRadius = 12;
        _iconView.layer.masksToBounds = YES;
        _iconView.backgroundColor = [UIColor secondarySystemBackgroundColor];
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _iconView;
}

- (UILabel *)nameLabel {
    if (!_nameLabel) {
        _nameLabel = [[UILabel alloc] init];
        _nameLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
        _nameLabel.textColor = [UIColor labelColor];
        _nameLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    }
    return _nameLabel;
}

- (UILabel *)descLabel {
    if (!_descLabel) {
        _descLabel = [[UILabel alloc] init];
        _descLabel.font = [UIFont systemFontOfSize:13];
        _descLabel.textColor = [UIColor secondaryLabelColor];
        _descLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    }
    return _descLabel;
}

- (UIButton *)openButton {
    if (!_openButton) {
        _openButton = [UIButton buttonWithType:UIButtonTypeSystem];
        _openButton.backgroundColor = [UIColor colorWithHex:0xF1F1F1];
        _openButton.layer.cornerRadius = 14;
        _openButton.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
        [_openButton addTarget:self action:@selector(onOpenTapped:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _openButton;
}

- (UIView *)separator {
    if (!_separator) {
        _separator = [[UIView alloc] init];
        _separator.backgroundColor = [UIColor separatorColor];
    }
    return _separator;
}

@end
