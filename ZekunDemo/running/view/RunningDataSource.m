//
//  RunningDataSource.m
//  ZekunDemo
//

#import "RunningDataSource.h"
#import "RunningCell.h"

@implementation RunningDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.snapshots.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 64;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return CGFLOAT_MIN;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return CGFLOAT_MIN;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    RunningCell *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([RunningCell class])];
    if (!cell) {
        cell = [[RunningCell alloc] initWithStyle:UITableViewCellStyleDefault
                                  reuseIdentifier:NSStringFromClass([RunningCell class])];
    }
    cell.snapshot = self.snapshots[indexPath.row];

    __weak typeof(self) weakSelf = self;
    cell.onKill = ^(MacleAppSnapshot *snapshot) {
        __strong typeof(weakSelf) self = weakSelf;
        if (self.onKill) {
            self.onKill(snapshot);
        }
    };
    return cell;
}

@end
