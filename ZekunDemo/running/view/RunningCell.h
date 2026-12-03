//
//  RunningCell.h
//  ZekunDemo
//

#import <UIKit/UIKit.h>
#import <MacleKit/MacleSdk.h>

NS_ASSUME_NONNULL_BEGIN

@interface RunningCell : UITableViewCell
@property (nonatomic, strong) MacleAppSnapshot *snapshot;
@property (nonatomic, copy, nullable) void (^onKill)(MacleAppSnapshot *snapshot);
@end

NS_ASSUME_NONNULL_END
