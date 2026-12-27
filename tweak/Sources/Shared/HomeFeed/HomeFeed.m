// A feed is one container field of sections, each a field 1 message. The ones Home hides go, and everything else is
// written back untouched.
#import "Core/SGCore.h"
#import "Core/Protobuf.h"
#import "HomeFeed.h"

NSData *SGStripFeed(NSURL *url, NSData *body) {
    if (!SGHomeHidesFeedSections(url)) return nil;
    NSMutableArray<SGPBField *> *fields = SGPBParse(body);
    SGPBField *container = fields.firstObject;
    if (container.number != 1 || container.wire != 2) return nil;
    NSMutableArray<SGPBField *> *sections = SGPBParse(container.payload);
    if (!sections) return nil;
    NSMutableArray<SGPBField *> *kept = [NSMutableArray arrayWithCapacity:sections.count];
    for (SGPBField *section in sections) {
        if (section.number != 1 || section.wire != 2) return nil;
        if (!SGHomeHidesFeedSection(section.payload)) [kept addObject:section];
    }
    if (kept.count == sections.count) return nil;
    SGLog(@"home: dropped %lu previews of %lu feed sections", (unsigned long)(sections.count - kept.count), (unsigned long)sections.count);
    container.payload = SGPBSerialize(kept);
    return SGPBSerialize(fields);
}

// Spotify asks for every flag it has as it starts, so the running app's answer reads the switch once; the All flags
// page reads it as it is stored now.
static NSNumber *searchVideos(NSString *key, BOOL hidden) {
    return hidden && [key isEqualToString:@"ios-feature-search.video_carousel_section_enabled"] ? @NO : nil;
}

__attribute__((constructor)) static void registerForcer(void) {
    SGRegisterFlagForcer(NO, ^id(NSString *key) {
        static BOOL atLaunch;
        static dispatch_once_t once;
        dispatch_once(&once, ^{ atLaunch = SGHidden(SGKeyHideSearchVideos); });
        return atLaunch ? searchVideos(key, YES) : nil;
    }, ^id(NSString *key) { return searchVideos(key, SGHidden(SGKeyHideSearchVideos)); });
}
