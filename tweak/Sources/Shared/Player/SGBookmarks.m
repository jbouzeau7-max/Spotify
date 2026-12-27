#import "SGBookmarks.h"
#import "Core/SGPrefs.h"

NSString *const SGBookmarkURI = @"uri";
NSString *const SGBookmarkTitle = @"title";
NSString *const SGBookmarkArtist = @"artist";
NSString *const SGBookmarkSeconds = @"seconds";
NSString *const SGBookmarkAdded = @"added";

const double SGBookmarkSame = 2;
const NSUInteger SGBookmarksMost = 500;
static const double kLead = 2;

static BOOL fits(id item) {
    if (![item isKindOfClass:NSDictionary.class]) return NO;
    for (NSString *field in @[SGBookmarkURI, SGBookmarkTitle, SGBookmarkArtist]) if (![item[field] isKindOfClass:NSString.class]) return NO;
    for (NSString *field in @[SGBookmarkSeconds, SGBookmarkAdded]) if (![item[field] isKindOfClass:NSNumber.class]) return NO;
    double at = [item[SGBookmarkSeconds] doubleValue];
    return isfinite(at) && at >= 0;
}

NSArray<NSDictionary *> *SGBookmarks(void) {
    NSArray *list = SGArray(SGKeyBookmarks) ?: @[];
    return [list objectsAtIndexes:[list indexesOfObjectsPassingTest:^BOOL(id item, NSUInteger i, BOOL *stop) { return fits(item); }]];
}

NSArray<NSDictionary *> *SGBookmarksAdding(NSArray<NSDictionary *> *list, NSDictionary *bookmark) {
    NSMutableArray<NSDictionary *> *all = [NSMutableArray arrayWithObject:bookmark];
    for (NSDictionary *other in list) {
        BOOL same = [other[SGBookmarkURI] isEqual:bookmark[SGBookmarkURI]]
            && fabs([other[SGBookmarkSeconds] doubleValue] - [bookmark[SGBookmarkSeconds] doubleValue]) < SGBookmarkSame;
        if (!same && all.count < SGBookmarksMost) [all addObject:other];
    }
    return all;
}

static void store(NSArray<NSDictionary *> *list) {
    [NSUserDefaults.standardUserDefaults setObject:list forKey:SGKeyBookmarks];
}

void SGAddBookmark(NSDictionary *bookmark) {
    if (fits(bookmark)) store(SGBookmarksAdding(SGBookmarks(), bookmark));
}

void SGRemoveBookmark(NSDictionary *bookmark) {
    NSMutableArray<NSDictionary *> *list = [SGBookmarks() mutableCopy];
    NSUInteger at = [list indexOfObject:bookmark];
    if (at == NSNotFound) return;
    [list removeObjectAtIndex:at];
    store(list);
}

double SGBookmarkStart(NSDictionary *bookmark) {
    return MAX(0, [bookmark[SGBookmarkSeconds] doubleValue] - kLead);
}
