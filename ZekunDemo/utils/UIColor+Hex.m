//
//  UIColor+Hex.m
//  ZekunDemo
//

#import "UIColor+Hex.h"

@implementation UIColor (Hex)

+ (UIColor *)colorWithHex:(NSUInteger)hex {
    CGFloat red   = (CGFloat)((hex >> 16) & 0xFF) / 255.0;
    CGFloat green = (CGFloat)((hex >> 8)  & 0xFF) / 255.0;
    CGFloat blue  = (CGFloat)( hex        & 0xFF) / 255.0;
    CGFloat alpha = hex > 0xFFFFFF ? (CGFloat)((hex >> 24) & 0xFF) / 255.0 : 1.0;
    return [UIColor colorWithRed:red green:green blue:blue alpha:alpha];
}

@end
