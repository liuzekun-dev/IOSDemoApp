//
//  MinipListDataSource.h
//  ZekunDemo
//

#import <UIKit/UIKit.h>
#import "MinipInfo.h"

NS_ASSUME_NONNULL_BEGIN

@interface MinipListDataSource : NSObject <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, strong, nullable) NSArray<ZKMinipInfo *> *items;
@property (nonatomic, copy, nullable) void (^openHandler)(ZKMinipInfo *info);
@end

NS_ASSUME_NONNULL_END
