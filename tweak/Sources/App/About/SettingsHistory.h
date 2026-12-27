// The settings as they were, kept on the phone so that a reset, an import or a day of trying things out can be undone:
// before each reset and import, and once a day when something changed. Backup.m keeps and restores them, and
// EarlierSettings.m is their page. Foundation only, so harness/settings-history runs it. Any thread.
#import <Foundation/Foundation.h>

// Why a state was kept, as it is stored.
extern NSString *const SGKeptDaily;
extern NSString *const SGKeptBeforeImport;
extern NSString *const SGKeptBeforeReset;
extern NSString *const SGKeptBeforeGoingBack;
enum { SGSettingsStatesKept = 12 };

@interface SGSettingsState : NSObject
@property (nonatomic, copy) NSDate *at;
@property (nonatomic, copy) NSString *reason, *version;   // the mod's version it was kept by
@property (nonatomic, copy) NSDictionary<NSString *, id> *settings;
@end

// The states in `folder`, the newest first. A file that cannot be read is left out.
NSArray<SGSettingsState *> *SGSettingsStates(NSString *folder);
// Keeps `settings`, and lets go of the oldest past SGSettingsStatesKept. NO when there is nothing to keep: no setting is
// set, the newest state has the same, or, for SGKeptDaily, the newest is less than a day old. Also when it was not written.
BOOL SGKeepSettingsState(NSString *folder, NSDictionary<NSString *, id> *settings, NSString *reason, NSString *version, NSDate *now);
// How many settings are set to something else, or in one of the two alone.
NSUInteger SGSettingsDiffering(NSDictionary<NSString *, id> *one, NSDictionary<NSString *, id> *other);
