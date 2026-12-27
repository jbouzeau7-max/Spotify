// Marks the ⋯ of an album or a playlist immediately before its menu action runs, for the menu's batch translation row
// (Shared/LyricsTranslation/BatchTranslation.x). Both UIKit dispatch paths are already used by
// Shared/Haptics/ControlHaptics.x: target/selector and UIAction. The redesign marks its own buttons (Kit/SGRActionRow.m).
#import "Core/SGCore.h"
#import "Shared/LyricsTranslation/BatchTranslation.h"

static const UIControlEvents kActivationEvents = UIControlEventTouchUpInside | UIControlEventPrimaryActionTriggered;

static BOOL isMenuButton(UIControl *control) {
    return [control.accessibilityIdentifier hasPrefix:@"Components.UI.ContextMenuButton"];
}

%hook UIControl
- (void)sendAction:(SEL)selector to:(id)target forEvent:(UIEvent *)event {
    if (isMenuButton(self)) {
        __block BOOL activates = NO;
        [self enumerateEventHandlers:^(UIAction *action, id registeredTarget, SEL registeredSelector, UIControlEvents events, BOOL *stop) {
            if (!action && registeredSelector == selector && (!registeredTarget || registeredTarget == target) && (events & kActivationEvents)) activates = YES;
        }];
        if (activates) SGBatchTranslationMarkSource(self);
    }
    %orig;
}
- (void)sendAction:(UIAction *)action {
    if (isMenuButton(self)) {
        __block BOOL activates = NO;
        [self enumerateEventHandlers:^(UIAction *registered, id target, SEL selector, UIControlEvents events, BOOL *stop) {
            if (registered == action && (events & kActivationEvents)) activates = YES;
        }];
        if (activates) SGBatchTranslationMarkSource(self);
    }
    %orig;
}
%end

%ctor {
    if (!SGNativeUI()) return;
    %init;
}
