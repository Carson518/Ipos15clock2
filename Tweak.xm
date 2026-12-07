#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <CoreText/CoreText.h>
#import <objc/runtime.h>
#ifdef __cplusplus
extern "C" {
#endif
void MSHookMessageEx(Class _class, SEL message, IMP hook, IMP *old);
#ifdef __cplusplus
}
#endif
#define PLIST_PATH @"/var/jb/var/mobile/Library/Preferences/com.yourname.ipados15clock.plist"
#define NOTIFY_NAME "com.yourname.ipados15clock/ReloadPrefs"
static BOOL kEnabled = YES;
static NSInteger kSelectedModel = 0;
static const void *kTimeLabelKey = &kTimeLabelKey;
static const void *kDateLabelKey = &kDateLabelKey;
static const void *kTimerKey = &kTimerKey;
typedef NS_ENUM(NSInteger, iPadModelType) {
iPadModel_Auto = 0,
iPadModel_Air3_Pro105,
iPadModel_iPad6_Pro97,
iPadModel_iPad7_8_9,
iPadModel_Mini5,
iPadModel_Pro11_All,
iPadModel_Pro129_New,
iPadModel_Pro129_Old,
iPadModel_Mini6,
iPadModel_Air4_5
};
typedef struct {
CGFloat timeFontSize;
CGFloat dateFontSize;
CGFloat topPaddingPortrait;
CGFloat topPaddingLandscape;
CGFloat timeDateSpacing;
BOOL hasFaceID;
} ClockLayoutConfig;
static ClockLayoutConfig GetConfigForModel(iPadModelType model) {
ClockLayoutConfig config;
if (model == iPadModel_Auto) {
CGSize screenSize = [UIScreen mainScreen].nativeBounds.size;
CGFloat maxDim = MAX(screenSize.width, screenSize.height);
if (maxDim == 2732) model = iPadModel_Pro129_New;
else if (maxDim == 2388) model = iPadModel_Pro11_All;
else if (maxDim == 2360) model = iPadModel_Air4_5;
else if (maxDim == 2266) model = iPadModel_Mini6;
else if (maxDim == 2224) model = iPadModel_Air3_Pro105;
else if (maxDim == 2160) model = iPadModel_iPad7_8_9;
else model = iPadModel_iPad6_Pro97;
}
switch (model) {
case iPadModel_Pro129_New:
config = (ClockLayoutConfig){88.0, 23.0, 78.0, 56.0, 4.0, YES};
break;
case iPadModel_Pro129_Old:
config = (ClockLayoutConfig){88.0, 23.0, 64.0, 48.0, 4.0, NO};
break;
case iPadModel_Pro11_All:
config = (ClockLayoutConfig){82.0, 21.0, 74.0, 52.0, 3.0, YES};
break;
case iPadModel_Air4_5:
config = (ClockLayoutConfig){82.0, 21.0, 72.0, 50.0, 3.0, YES};
break;
case iPadModel_Mini6:
config = (ClockLayoutConfig){76.0, 19.5, 66.0, 44.0, 2.0, YES};
break;
case iPadModel_Air3_Pro105:
config = (ClockLayoutConfig){80.0, 21.0, 60.0, 45.0, 3.0, NO};
break;
case iPadModel_iPad7_8_9:
config = (ClockLayoutConfig){80.0, 21.0, 60.0, 45.0, 3.0, NO};
break;
case iPadModel_Mini5:
config = (ClockLayoutConfig){74.0, 19.0, 52.0, 38.0, 2.0, NO};
break;
case iPadModel_iPad6_Pro97:
default:
config = (ClockLayoutConfig){78.0, 20.5, 58.0, 44.0, 3.0, NO};
break;
}
return config;
}
static void LoadPreferences(void) {
NSDictionary *prefs = [NSDictionary dictionaryWithContentsOfFile:PLIST_PATH];
if (prefs) {
kEnabled = prefs[@"enabled"] ? [prefs[@"enabled"] boolValue] : YES;
kSelectedModel = prefs[@"ipadModel"] ? [prefs[@"ipadModel"] integerValue] : 0;
}
}
static void UpdateClassicClockForView(UIView *view) {
if (!kEnabled || !view) return;
UILabel *timeLabel = objc_getAssociatedObject(view, kTimeLabelKey);
UILabel *dateLabel = objc_getAssociatedObject(view, kDateLabelKey);
if (!timeLabel || !dateLabel) return;
ClockLayoutConfig cfg = GetConfigForModel((iPadModelType)kSelectedModel);
CGSize boundsSize = view.bounds.size;
if (boundsSize.width == 0) {
boundsSize = [UIScreen mainScreen].bounds.size;
}
BOOL isLandscape = boundsSize.width > boundsSize.height;
NSDate *now = [NSDate date];
NSDateFormatter *timeFormatter = [[NSDateFormatter alloc] init];
[timeFormatter setDateFormat:[NSDateFormatter dateFormatFromTemplate:@"j:mm" options:0 locale:[NSLocale currentLocale]]];
NSString *timeStr = [[timeFormatter stringFromDate:now] stringByReplacingOccurrencesOfString:@"AM" withString:@""];
timeStr = [timeStr stringByReplacingOccurrencesOfString:@"PM" withString:@""];
timeStr = [timeStr stringByReplacingOccurrencesOfString:@"上午" withString:@""];
timeStr = [timeStr stringByReplacingOccurrencesOfString:@"下午" withString:@""];
timeStr = [timeStr stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
[dateFormatter setLocalizedDateFormatFromTemplate:@"MMMMdEEEE"];
NSString *dateStr = [dateFormatter stringFromDate:now];
timeLabel.font = [UIFont systemFontOfSize:cfg.timeFontSize weight:UIFontWeightLight];
dateLabel.font = [UIFont systemFontOfSize:cfg.dateFontSize weight:UIFontWeightRegular];
timeLabel.text = timeStr;
dateLabel.text = dateStr;
CGFloat topY = isLandscape ? cfg.topPaddingLandscape : cfg.topPaddingPortrait;
CGFloat width = boundsSize.width;
[timeLabel sizeToFit];
[dateLabel sizeToFit];
CGFloat timeHeight = timeLabel.frame.size.height;
CGFloat dateHeight = dateLabel.frame.size.height;
timeLabel.frame = CGRectMake(0, topY, width, timeHeight);
dateLabel.frame = CGRectMake(0, topY + timeHeight + cfg.timeDateSpacing, width, dateHeight);
}
static void HandleDateViewDidMoveToWindow(UIView *view) {
if (!kEnabled || !view) return;
UILabel *timeLabel = objc_getAssociatedObject(view, kTimeLabelKey);
if (!timeLabel) {
timeLabel = [[UILabel alloc] init];
timeLabel.textColor = [UIColor whiteColor];
timeLabel.textAlignment = NSTextAlignmentCenter;
timeLabel.layer.shadowColor = [UIColor blackColor].CGColor;
timeLabel.layer.shadowOpacity = 0.25;
timeLabel.layer.shadowRadius = 4.0;
timeLabel.layer.shadowOffset = CGSizeMake(0, 1);
[view addSubview:timeLabel];
objc_setAssociatedObject(view, kTimeLabelKey, timeLabel, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
UILabel *dateLabel = [[UILabel alloc] init];
dateLabel.textColor = [UIColor whiteColor];
dateLabel.textAlignment = NSTextAlignmentCenter;
dateLabel.layer.shadowColor = [UIColor blackColor].CGColor;
dateLabel.layer.shadowOpacity = 0.25;
dateLabel.layer.shadowRadius = 3.0;
dateLabel.layer.shadowOffset = CGSizeMake(0, 1);
[view addSubview:dateLabel];
objc_setAssociatedObject(view, kDateLabelKey, dateLabel, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
__weak UIView *weakView = view;
NSTimer *timer = [NSTimer scheduledTimerWithTimeInterval:1.0 repeats:YES block:^(NSTimer * _Nonnull t) {
UIView *strongView = weakView;
if (strongView && strongView.window) {
UpdateClassicClockForView(strongView);
}
}];
objc_setAssociatedObject(view, kTimerKey, timer, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
UpdateClassicClockForView(view);
}
static void HandleDateViewLayoutSubviews(UIView *view) {
if (!view) return;
UILabel *timeLabel = objc_getAssociatedObject(view, kTimeLabelKey);
UILabel *dateLabel = objc_getAssociatedObject(view, kDateLabelKey);
if (!kEnabled) {
if (timeLabel) timeLabel.hidden = YES;
if (dateLabel) dateLabel.hidden = YES;
for (UIView *subview in view.subviews) {
if (subview != timeLabel && subview != dateLabel) {
subview.hidden = NO;
subview.alpha = 1.0;
}
}
return;
}
for (UIView *subview in view.subviews) {
if (subview != timeLabel && subview != dateLabel) {
subview.hidden = YES;
subview.alpha = 0.0;
}
}
if (timeLabel) timeLabel.hidden = NO;
if (dateLabel) dateLabel.hidden = NO;
UpdateClassicClockForView(view);
}
static BOOL ShouldForceShowProudLock(void) {
return kEnabled && GetConfigForModel((iPadModelType)kSelectedModel).hasFaceID;
}
static void HandleProudLockDidMoveToWindow(UIView *view) {
if (!view || !ShouldForceShowProudLock()) return;
view.hidden = NO;
view.alpha = 1.0;
}
static void HandleProudLockLayoutSubviews(UIView *view) {
if (!view || !ShouldForceShowProudLock() || !view.superview) return;
CGFloat parentWidth = view.superview.bounds.size.width;
if (parentWidth > 0) {
CGRect frame = view.frame;
frame.origin.x = (parentWidth - frame.size.width) / 2.0;
frame.origin.y = 22.0;
view.frame = frame;
}
}
static void HandleFocusActivityLayoutSubviews(UIView *view) {
if (!kEnabled || !view) return;
ClockLayoutConfig cfg = GetConfigForModel((iPadModelType)kSelectedModel);
BOOL isLandscape = [UIScreen mainScreen].bounds.size.width > [UIScreen mainScreen].bounds.size.height;
CGFloat clockBottomY = (isLandscape ? cfg.topPaddingLandscape : cfg.topPaddingPortrait) + cfg.timeFontSize + cfg.dateFontSize + 28.0;
CGRect frame = view.frame;
if (frame.origin.y < clockBottomY) {
frame.origin.y = clockBottomY;
view.frame = frame;
}
}
static UIEdgeInsets AdjustedListInsets(UIEdgeInsets insets) {
if (kEnabled) {
ClockLayoutConfig cfg = GetConfigForModel((iPadModelType)kSelectedModel);
BOOL isLandscape = [UIScreen mainScreen].bounds.size.width > [UIScreen mainScreen].bounds.size.height;
CGFloat minTopInset = (isLandscape ? cfg.topPaddingLandscape : cfg.topPaddingPortrait) + cfg.timeFontSize + cfg.dateFontSize + 65.0;
if (insets.top < minTopInset) {
insets.top = minTopInset;
}
}
return insets;
}
static void (*orig_DateView_didMoveToWindow)(id self, SEL _cmd);
static void hook_DateView_didMoveToWindow(id self, SEL _cmd) {
orig_DateView_didMoveToWindow(self, _cmd);
HandleDateViewDidMoveToWindow((UIView *)self);
}
static void (*orig_DateView_layoutSubviews)(id self, SEL _cmd);
static void hook_DateView_layoutSubviews(id self, SEL _cmd) {
orig_DateView_layoutSubviews(self, _cmd);
HandleDateViewLayoutSubviews((UIView *)self);
}
static void (*orig_ProudLock_didMoveToWindow)(id self, SEL _cmd);
static void hook_ProudLock_didMoveToWindow(id self, SEL _cmd) {
orig_ProudLock_didMoveToWindow(self, _cmd);
HandleProudLockDidMoveToWindow((UIView *)self);
}
static void (*orig_ProudLock_setHidden)(id self, SEL _cmd, BOOL hidden);
static void hook_ProudLock_setHidden(id self, SEL _cmd, BOOL hidden) {
if (ShouldForceShowProudLock()) {
orig_ProudLock_setHidden(self, _cmd, NO);
return;
}
orig_ProudLock_setHidden(self, _cmd, hidden);
}
static void (*orig_ProudLock_layoutSubviews)(id self, SEL _cmd);
static void hook_ProudLock_layoutSubviews(id self, SEL _cmd) {
orig_ProudLock_layoutSubviews(self, _cmd);
HandleProudLockLayoutSubviews((UIView *)self);
}
static BOOL (*orig_ProudLockVC_canShowWhileLocked)(id self, SEL _cmd);
static BOOL hook_ProudLockVC_canShowWhileLocked(id self, SEL _cmd) {
return YES;
}
static void (*orig_FocusActivity_layoutSubviews)(id self, SEL _cmd);
static void hook_FocusActivity_layoutSubviews(id self, SEL _cmd) {
orig_FocusActivity_layoutSubviews(self, _cmd);
HandleFocusActivityLayoutSubviews((UIView *)self);
}
static UIEdgeInsets (*orig_CombinedList_defaultContentInsets)(id self, SEL _cmd);
static UIEdgeInsets hook_CombinedList_defaultContentInsets(id self, SEL _cmd) {
UIEdgeInsets insets = orig_CombinedList_defaultContentInsets(self, _cmd);
return AdjustedListInsets(insets);
}
static void PreferencesChangedCallback(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
LoadPreferences();
dispatch_async(dispatch_get_main_queue(), ^{
for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
if ([scene isKindOfClass:[UIWindowScene class]]) {
UIWindowScene *windowScene = (UIWindowScene *)scene;
for (UIWindow *window in windowScene.windows) {
[window setNeedsLayout];
[window layoutIfNeeded];
}
}
}
});
}
**attribute**((constructor))
static void InitIPadOS15LockClock(void) {
LoadPreferences();
CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),
NULL,
PreferencesChangedCallback,
CFSTR(NOTIFY_NAME),
NULL,
CFNotificationSuspensionBehaviorDeliverImmediately);
Class dateViewCls = objc_getClass("SBFLockScreenDateView");
if (dateViewCls) {
MSHookMessageEx(dateViewCls, @selector(didMoveToWindow), (IMP)hook_DateView_didMoveToWindow, (IMP *)&orig_DateView_didMoveToWindow);
MSHookMessageEx(dateViewCls, @selector(layoutSubviews), (IMP)hook_DateView_layoutSubviews, (IMP *)&orig_DateView_layoutSubviews);
}
Class proudLockCls = objc_getClass("SBUIProudLockIconView");
if (proudLockCls) {
MSHookMessageEx(proudLockCls, @selector(didMoveToWindow), (IMP)hook_ProudLock_didMoveToWindow, (IMP *)&orig_ProudLock_didMoveToWindow);
MSHookMessageEx(proudLockCls, @selector(setHidden:), (IMP)hook_ProudLock_setHidden, (IMP *)&orig_ProudLock_setHidden);
MSHookMessageEx(proudLockCls, @selector(layoutSubviews), (IMP)hook_ProudLock_layoutSubviews, (IMP *)&orig_ProudLock_layoutSubviews);
}
Class proudLockVCCls = objc_getClass("CSProudLockViewController");
if (proudLockVCCls) {
MSHookMessageEx(proudLockVCCls, @selector(_canShowWhileLocked), (IMP)hook_ProudLockVC_canShowWhileLocked, (IMP *)&orig_ProudLockVC_canShowWhileLocked);
}
Class focusActivityCls = objc_getClass("CSFocusActivityView");
if (focusActivityCls) {
MSHookMessageEx(focusActivityCls, @selector(layoutSubviews), (IMP)hook_FocusActivity_layoutSubviews, (IMP *)&orig_FocusActivity_layoutSubviews);
}
Class combinedListCls = objc_getClass("CSCombinedListViewController");
if (combinedListCls) {
MSHookMessageEx(combinedListCls, @selector(_listViewDefaultContentInsets), (IMP)hook_CombinedList_defaultContentInsets, (IMP *)&orig_CombinedList_defaultContentInsets);
}
}
