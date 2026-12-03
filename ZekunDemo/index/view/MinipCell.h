//
//  MinipCell.h
//  ZekunDemo
//

#import <UIKit/UIKit.h>
#import "MinipInfo.h"

NS_ASSUME_NONNULL_BEGIN

@interface MinipCell : UITableViewCell
@property (nonatomic, strong) ZKMinipInfo *info;
/// 点击 open 按钮。由 controller 负责真正的启动流程。
@property (nonatomic, copy, nullable) void (^openHandler)(ZKMinipInfo *info);
@end

NS_ASSUME_NONNULL_END
