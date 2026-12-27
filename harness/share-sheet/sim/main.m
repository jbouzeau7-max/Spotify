// The share sheet as the mod's pages open it (SGShareFile, Settings/SGPageStyle.m), in the simulator: whether it is as wide
// as a phone's sheet is. It was a strip at the edge of the screen once.
//
//     THEOS=$HOME/theos ./build-sim.sh && xcrun simctl install <udid> build/sim/ShareSheetHarness.app
//     xcrun simctl launch <udid> com.vitrine.sharesheetharness [mod|plain|style|traits|source|window|late]
//
// mod is SGShareFile; the others present iOS's sheet themselves, with one thing changed: the style, the traits of its
// presentation, a row as its source, a window made in the scene, five seconds later.
#import <UIKit/UIKit.h>
#import "Core/SGGlass.h"
#import "Settings/SGPageStyle.h"

NSLocale *SGLanguageLocale(void) { return [NSLocale localeWithLocaleIdentifier:@"en_US"]; }
NSString *SGLanguageInUse(void) { return @"en"; }
NSString *SGLDuration(NSTimeInterval seconds, NSCalendarUnit units) { return @""; }

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property (nonatomic, strong) UIWindow *window;
@end

static void describe(UIView *view, int depth) {
    if (depth > 5) return;
    CGRect at = [view convertRect:view.bounds toView:nil];
    NSLog(@"[harness] %*s%@ %@%s", depth * 2, "", NSStringFromClass(view.class), NSStringFromCGRect(at), view.hidden ? " hidden" : "");
    for (UIView *sub in view.subviews) describe(sub, depth + 1);
}

@implementation AppDelegate

- (void)look:(NSString *)when {
    UIViewController *sheet = SGTopController();
    if (![sheet isKindOfClass:UIActivityViewController.class]) return NSLog(@"[harness] %@: no sheet, %@ on top", when, sheet.class);
    CGRect at = [sheet.view convertRect:sheet.view.bounds toView:nil];
    CGFloat whole = sheet.view.window.bounds.size.width;
    NSLog(@"[harness] %@: the sheet is %.0f of %.0f pt wide, at %@, preferred %@, %@, presenting %d", when, at.size.width, whole, NSStringFromCGRect(at), NSStringFromCGSize(sheet.preferredContentSize),
          NSStringFromClass(sheet.presentationController.class), sheet.isBeingPresented);
    describe(sheet.presentationController.containerView, 0);
}

- (void)share:(NSString *)kind {
    NSURL *file = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:@"Vitrine.txt"]];
    [@"A file to share." writeToURL:file atomically:YES encoding:NSUTF8StringEncoding error:nil];
    if ([kind isEqualToString:@"mod"]) return SGShareFile(file, nil);
    if ([kind isEqualToString:@"window"]) {
        UIWindow *window = [[UIWindow alloc] initWithWindowScene:self.window.windowScene];
        window.rootViewController = [UINavigationController new];
        window.rootViewController.view.backgroundColor = UIColor.darkGrayColor;
        self.window = window;
        [window makeKeyAndVisible];
    }
    UIActivityViewController *sheet = [[UIActivityViewController alloc] initWithActivityItems:@[file] applicationActivities:nil];
    if ([kind isEqualToString:@"style"]) sheet.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    if ([kind isEqualToString:@"traits"]) sheet.presentationController.overrideTraitCollection = [UITraitCollection traitCollectionWithUserInterfaceStyle:UIUserInterfaceStyleDark];
    if ([kind isEqualToString:@"source"]) sheet.popoverPresentationController.sourceView = self.window.rootViewController.view.subviews.lastObject;
    // appearance: iOS's own look is what these compare with
    [SGTopController() presentViewController:sheet animated:YES completion:nil];
}

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)options {
    NSArray<NSString *> *args = NSProcessInfo.processInfo.arguments;
    NSString *kind = args.count > 1 ? args[1] : @"mod";
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.window.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    UIViewController *page = [UIViewController new];
    page.title = kind;
    page.view.backgroundColor = UIColor.darkGrayColor;
    UILabel *row = [[UILabel alloc] initWithFrame:CGRectMake(20, 200, 200, 44)];
    row.text = kind;
    self.window.rootViewController = [[UINavigationController alloc] initWithRootViewController:page];
    [self.window makeKeyAndVisible];
    [self.window.rootViewController.view addSubview:row];
    double begins = [kind isEqualToString:@"late"] ? 5 : 1;
    void (^after)(double, void (^)(void)) = ^(double seconds, void (^block)(void)) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(seconds * NSEC_PER_SEC)), dispatch_get_main_queue(), block);
    };
    after(begins, ^{ [self share:kind]; });
    after(begins + 1.5, ^{ [self look:@"1.5 s on"]; });
    after(begins + 8, ^{ [self look:@"8 s on"]; });
    return YES;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass(AppDelegate.class));
    }
}
