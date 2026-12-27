// The list of saved moments (Shared/Player/SGBookmarks.m).
#import "Shared/Player/SGBookmarks.h"

NSArray *SGArray(NSString *key) { return [NSUserDefaults.standardUserDefaults arrayForKey:key]; }

static int failures;
static void check(BOOL ok, NSString *what) {
    if (!ok) failures++;
    printf("%s %s\n", ok ? "ok  " : "FAIL", what.UTF8String);
}

static NSDictionary *moment(NSString *song, double seconds) {
    return @{SGBookmarkURI: [@"spotify:track:" stringByAppendingString:song], SGBookmarkTitle: song, SGBookmarkArtist: @"Artist",
             SGBookmarkSeconds: @(seconds), SGBookmarkAdded: @1};
}

static NSString *listed(void) {
    NSMutableArray<NSString *> *all = [NSMutableArray array];
    for (NSDictionary *one in SGBookmarks()) [all addObject:[NSString stringWithFormat:@"%@ %@", one[SGBookmarkTitle], one[SGBookmarkSeconds]]];
    return [all componentsJoinedByString:@", "];
}

int main(void) {
    @autoreleasepool {
        NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
        [defaults removeObjectForKey:SGKeyBookmarks];
        check(!SGBookmarks().count, @"none at first");
        for (NSDictionary *one in @[moment(@"a", 10), moment(@"a", 60), moment(@"b", 10)]) SGAddBookmark(one);
        check([listed() isEqual:@"b 10, a 60, a 10"], [@"the last one saved stands first: " stringByAppendingString:listed()]);
        SGAddBookmark(moment(@"a", 11));
        check([listed() isEqual:@"a 11, b 10, a 60"], [@"a place within two seconds of one takes its place: " stringByAppendingString:listed()]);
        SGRemoveBookmark(moment(@"b", 10));
        SGRemoveBookmark(moment(@"c", 10));
        check([listed() isEqual:@"a 11, a 60"], @"one deleted leaves the others, and one that is gone changes nothing");
        check(SGBookmarkStart(moment(@"a", 11)) == 9 && SGBookmarkStart(moment(@"a", 1)) == 0, @"it plays from two seconds before, and never before the start");

        NSArray *list = @[];
        for (NSUInteger i = 0; i < SGBookmarksMost + 3; i++) list = SGBookmarksAdding(list, moment(@"a", i * 10.0));
        check(list.count == SGBookmarksMost && [[list firstObject][SGBookmarkSeconds] isEqual:@((SGBookmarksMost + 2) * 10.0)]
              && [[list lastObject][SGBookmarkSeconds] isEqual:@30.0], @"past the most the oldest goes");

        NSDictionary *good = moment(@"d", 5);
        NSMutableDictionary *text = [good mutableCopy], *without = [good mutableCopy], *before = [good mutableCopy];
        text[SGBookmarkSeconds] = @"5";
        before[SGBookmarkSeconds] = @-5;
        [without removeObjectForKey:SGBookmarkURI];
        [defaults setObject:@[@"text", @1, text, without, before, good, @[good]] forKey:SGKeyBookmarks];
        check([SGBookmarks() isEqual:@[good]], @"entries of another shape are left out");
        SGAddBookmark(@{SGBookmarkTitle: @"no song"});
        check([SGBookmarks() isEqual:@[good]], @"and none is added");
        [defaults setObject:@"no list" forKey:SGKeyBookmarks];
        check(!SGBookmarks().count, @"nor does a text in the list's place matter");
        [defaults removeObjectForKey:SGKeyBookmarks];
        printf(failures ? "%d failed\n" : "all hold\n", failures);
        return failures != 0;
    }
}
