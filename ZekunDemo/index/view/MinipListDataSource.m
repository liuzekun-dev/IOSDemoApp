//
//  MinipListDataSource.m
//  ZekunDemo
//

#import "MinipListDataSource.h"
#import "MinipCell.h"

@implementation MinipListDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.items.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 76;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return CGFLOAT_MIN;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return CGFLOAT_MIN;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    MinipCell *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([MinipCell class])];
    if (!cell) {
        cell = [[MinipCell alloc] initWithStyle:UITableViewCellStyleDefault
                                reuseIdentifier:NSStringFromClass([MinipCell class])];
    }
    cell.info = self.items[indexPath.row];

    __weak typeof(self) weakSelf = self;
    cell.openHandler = ^(ZKMinipInfo *info) {
        __strong typeof(weakSelf) self = weakSelf;
        if (self.openHandler) {
            self.openHandler(info);
        }
    };
    return cell;
}

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    [[[UIApplication sharedApplication] keyWindow] endEditing:YES];
}

@end
