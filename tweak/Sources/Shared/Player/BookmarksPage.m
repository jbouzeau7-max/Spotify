// The Saved moments page: a row that keeps the place now, and the moments kept, the last one first. A tap plays one, a
// swipe or its VoiceOver action deletes it. SGBookmarks.h has the rest.
#import "Core/SGCore.h"
#import "Settings/SGPage.h"
#import "Settings/SGPageStyle.h"
#import "PlayerState.h"
#import "SGAlbumPlaces.h"
#import "SGBookmarks.h"
#import "SGFollowing.h"

enum { kSave, kKept, kSections };

@interface SGBookmarksPageController : SGPage <SGPlayerStateObserver>
@end

@implementation SGBookmarksPageController {
    NSArray<NSDictionary *> *_kept;
}

- (instancetype)init {
    if (!(self = [super initWithStyle:UITableViewStyleInsetGrouped])) return nil;
    self.title = SGL(@"Saved moments");
    _kept = SGBookmarks();
    SGAddPlayerStateObserver(self);
    return self;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self reload];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    SGInsetForBars(self.tableView);
}

- (void)reload {
    _kept = SGBookmarks();
    [self.tableView reloadData];
}

// The song the first row is about. One saved with a gesture meanwhile shows too.
- (void)playerStateDidChange:(SPTPlayerState *)state {
    if (!self.viewIfLoaded.window || self.tableView.isEditing) return;
    if ([_kept isEqualToArray:SGBookmarks()]) [self.tableView reloadSections:[NSIndexSet indexSetWithIndex:kSave] withRowAnimation:UITableViewRowAnimationNone];
    else [self reload];
}

- (NSString *)note {
    return SGRedesignedUI() ? SGL(@"Also in the player's ⋯ menu, and as a double tap or a hold you set in Player settings. Each moment plays from 2 seconds before it.")
                            : SGL(@"Also as a double tap or a hold you set in Player settings. Each moment plays from 2 seconds before it.");
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)table { return kSections; }

- (NSInteger)tableView:(UITableView *)table numberOfRowsInSection:(NSInteger)section {
    return section == kSave ? 1 : (NSInteger)MAX(_kept.count, 1u);
}

- (UIView *)tableView:(UITableView *)table viewForHeaderInSection:(NSInteger)section { return nil; }
- (CGFloat)tableView:(UITableView *)table heightForHeaderInSection:(NSInteger)section { return SGSectionGap; }

- (UIView *)tableView:(UITableView *)table viewForFooterInSection:(NSInteger)section {
    return section == kSave ? SGSectionFooter(table, self.note) : nil;
}

- (CGFloat)tableView:(UITableView *)table heightForFooterInSection:(NSInteger)section {
    return section == kSave ? SGSectionFooterHeight(table, self.note) : CGFLOAT_MIN;
}

- (UITableViewCell *)tableView:(UITableView *)table cellForRowAtIndexPath:(NSIndexPath *)path {
    if (path.section == kSave) {
        UITableViewCell *cell = SGDequeueCell(table, @"save");
        NSDictionary *now = SGBookmarkNow();
        SGFillActionCell(cell, SGL(@"Save this moment"), now ? now[SGBookmarkTitle] : SGL(@"Nothing playing"), NO);
        cell.contentView.alpha = now ? 1 : SGWaitingAlpha;
        cell.accessibilityTraits = now ? UIAccessibilityTraitButton : UIAccessibilityTraitButton | UIAccessibilityTraitNotEnabled;
        return cell;
    }
    if (!_kept.count) {
        UITableViewCell *cell = SGDequeueCell(table, @"none");
        SGFillCell(cell, SGL(@"No moments yet"), nil, SGGrey(), nil);
        return cell;
    }
    NSDictionary *moment = _kept[(NSUInteger)path.row];
    double seconds = [moment[SGBookmarkSeconds] doubleValue];
    NSString *artist = moment[SGBookmarkArtist];
    UITableViewCell *cell = SGDequeueCell(table, @"moment");
    // Text that large has the row to itself.
    BOOL large = SGAccessibilityTextSize();
    NSString *time = SGPlaceTime(seconds), *both = artist.length ? [NSString stringWithFormat:@"%@\n%@", artist, time] : time;
    SGFillCell(cell, moment[SGBookmarkTitle], large ? both : artist.length ? artist : nil, nil, nil);
    cell.accessoryView = large ? nil : SGValueLabel(time);
    cell.selectionStyle = UITableViewCellSelectionStyleDefault;
    cell.accessibilityTraits = UIAccessibilityTraitButton;
    cell.accessibilityLabel = artist.length ? [NSString stringWithFormat:@"%@, %@", moment[SGBookmarkTitle], artist] : moment[SGBookmarkTitle];
    cell.accessibilityValue = SGSpokenTime(seconds);
    return cell;
}

- (BOOL)tableView:(UITableView *)table shouldHighlightRowAtIndexPath:(NSIndexPath *)path {
    return path.section == kSave ? SGBookmarkNow() != nil : _kept.count > 0;
}

- (void)tableView:(UITableView *)table didSelectRowAtIndexPath:(NSIndexPath *)path {
    [table deselectRowAtIndexPath:path animated:YES];
    if (path.section == kKept) {
        if (_kept.count) SGPlayBookmark(_kept[(NSUInteger)path.row]);
        return;
    }
    if (SGSaveBookmark()) [self reload];
}

- (BOOL)tableView:(UITableView *)table canEditRowAtIndexPath:(NSIndexPath *)path { return path.section == kKept && _kept.count; }

- (void)tableView:(UITableView *)table commitEditingStyle:(UITableViewCellEditingStyle)style forRowAtIndexPath:(NSIndexPath *)path {
    if (style != UITableViewCellEditingStyleDelete || path.section != kKept || (NSUInteger)path.row >= _kept.count) return;
    SGRemoveBookmark(_kept[(NSUInteger)path.row]);
    [self reload];
}

@end

UIViewController *SGBookmarksPage(void) { return [SGBookmarksPageController new]; }
