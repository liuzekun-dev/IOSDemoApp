//
//  RunningDataSource.h
//  ZekunDemo
//

#import <UIKit/UIKit.h>
#import <MacleKit/MacleSdk.h>

NS_ASSUME_NONNULL_BEGIN

@interface RunningDataSource : NSObject <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, copy) NSArray<MacleAppSnapshot *> *snapshots;
@property (nonatomic, copy, nullable) void (^onKill)(MacleAppSnapshot *snapshot);
@end

NS_ASSUME_NONNULL_END
