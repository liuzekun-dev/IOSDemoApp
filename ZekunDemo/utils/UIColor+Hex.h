//
//  UIColor+Hex.h
//  ZekunDemo
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UIColor (Hex)

/// 0xRRGGBB 或 0xAARRGGBB。
+ (UIColor *)colorWithHex:(NSUInteger)hex;

@end

NS_ASSUME_NONNULL_END
