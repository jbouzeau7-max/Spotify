#import "Core/SGCore.h"
#import "SGStatsPicture.h"
#import "StatsPages.h"

static const CGFloat kWide = 1080, kTall = 1920, kSide = 96, kPlace = 72, kGap = 32;
enum { kLines = 5 };

// The app font at the picture's own size, which the phone's text size does not change.
static UIFont *font(CGFloat size, BOOL bold) { return [SGPageFont(20, bold) fontWithSize:size]; }

static NSDictionary<NSAttributedStringKey, id> *style(UIFont *font, UIColor *color, NSTextAlignment alignment) {
    NSMutableParagraphStyle *line = [NSMutableParagraphStyle new];
    line.lineBreakMode = NSLineBreakByTruncatingTail;
    line.alignment = alignment;
    return @{NSFontAttributeName: font, NSForegroundColorAttributeName: color, NSParagraphStyleAttributeName: line};
}

UIImage *SGStatsPicture(NSString *title, NSString *dates, SGStats *stats, BOOL byTime) {
    UIGraphicsImageRendererFormat *format = [UIGraphicsImageRendererFormat new];
    format.scale = 1;
    format.opaque = YES;
    format.preferredRange = UIGraphicsImageRendererFormatRangeStandard;
    UIColor *accent = SGAccentFill(), *mark = SGAccentMark(), *white = UIColor.whiteColor, *gray = [UIColor colorWithWhite:1 alpha:0.66];
    BOOL mirrored = UIApplication.sharedApplication.userInterfaceLayoutDirection == UIUserInterfaceLayoutDirectionRightToLeft;
    NSTextAlignment leading = mirrored ? NSTextAlignmentRight : NSTextAlignmentLeft, trailing = mirrored ? NSTextAlignmentLeft : NSTextAlignmentRight;
    CGFloat across = kWide - 2 * kSide;
    // `x` and `width` are measured from the leading edge of the text's column.
    CGFloat (^draw)(NSString *, UIFont *, UIColor *, NSTextAlignment, CGFloat, CGFloat, CGFloat) =
        ^CGFloat(NSString *text, UIFont *with, UIColor *color, NSTextAlignment alignment, CGFloat x, CGFloat y, CGFloat width) {
        CGFloat height = ceil(with.lineHeight);
        [text drawInRect:CGRectMake(mirrored ? kWide - kSide - x - width : kSide + x, y, width, height) withAttributes:style(with, color, alignment)];
        return y + height;
    };
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(kWide, kTall) format:format];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext *context) {
        [UIColor.blackColor setFill];
        [context fillRect:CGRectMake(0, 0, kWide, kTall)];
        CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
        NSArray *colors = @[(id)[accent colorWithAlphaComponent:0.5].CGColor, (id)[accent colorWithAlphaComponent:0.14].CGColor, (id)[accent colorWithAlphaComponent:0].CGColor];
        CGGradientRef glow = CGGradientCreateWithColors(space, (__bridge CFArrayRef)colors, (CGFloat[]){0, 0.45, 1});
        if (glow) CGContextDrawLinearGradient(context.CGContext, glow, CGPointZero, CGPointMake(0, kTall), 0);
        CGGradientRelease(glow);
        CGColorSpaceRelease(space);

        CGFloat y = draw(title, font(68, YES), white, leading, 0, 120, across);
        if (dates.length) y = draw(dates, font(38, NO), gray, leading, 0, y + 6, across);

        // The plays of other devices alone can have no time: then the number of them stands in its place.
        NSString *total = stats.ms ? SGStatsDuration(stats.ms) : SGStatsPlays(stats.plays);
        UIFont *large = font(156, YES);
        CGFloat wide = ceil([total sizeWithAttributes:@{NSFontAttributeName: large}].width);
        if (wide > across) large = font(floor(156 * across / wide), YES);
        y = draw(total, large, white, leading, 0, y + 40, across);
        if (stats.ms) y = draw(SGStatsPlays(stats.plays), font(44, NO), gray, leading, 0, y, across);

        UIFont *heading = font(38, YES), *name = font(46, YES), *under = font(34, NO), *number = font(38, NO);
        CGFloat (^list)(NSString *, NSArray<SGStatEntry *> *, CGFloat) = ^CGFloat(NSString *called, NSArray<SGStatEntry *> *entries, CGFloat top) {
            if (!entries.count) return top;
            CGFloat at = draw(called, heading, mark, leading, 0, top + 52, across) + 14;
            for (NSUInteger i = 0; i < MIN(entries.count, (NSUInteger)kLines); i++) {
                SGStatEntry *entry = entries[i];
                NSString *value = !byTime ? SGStatsPlays(entry.plays) : entry.ms ? SGStatsDuration(entry.ms) : SGStatsNoTime;
                CGFloat ends = MIN(ceil([value sizeWithAttributes:@{NSFontAttributeName: number}].width) + 2, across / 2);
                CGFloat middle = at + (name.lineHeight - number.lineHeight) / 2;
                draw(value, number, gray, trailing, across - ends, middle, ends);
                draw(SGStatsNumber(i + 1), name, gray, leading, 0, at, kPlace);
                at = draw(entry.name, name, white, leading, kPlace, at, across - kPlace - ends - kGap);
                if (entry.detail.length) at = draw(entry.detail, under, gray, leading, kPlace, at - 4, across - kPlace);
                at += 14;
            }
            return at;
        };
        y = list(SGL(@"Top artists"), stats.artists, y);
        list(SGL(@"Top tracks"), stats.tracks, y);
        draw(@"Vitrine", font(34, YES), gray, leading, 0, kTall - 96, across);
    }];
}
