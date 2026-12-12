#import "../Amber/Header.h"
#import <Flipswitch/FSSwitchDataSource.h>
#import <Flipswitch/FSSwitchPanel.h>
#import <UIKit/UIKit.h>

static CFStringRef const bothKey = CFSTR("PSAllLEDs");

@interface AmberSwitch : NSObject <FSSwitchDataSource>
@end

@implementation AmberSwitch

static PSAmberMode currentMode(void) {
    return (PSAmberMode)CFPreferencesGetAppIntegerValue(amberModeKey, kDomain, NULL);
}

static BOOL bothActive(void) {
    PSAmberMode mode = currentMode();
    if (mode == PSAmberModeBoth)
        return YES;
    if (mode == PSAmberModeOrange)
        return NO;
    return CFPreferencesGetAppBooleanValue(bothKey, kDomain, NULL);
}

static void setBoth(BOOL both) {
    CFPreferencesSetAppValue(bothKey, both ? kCFBooleanTrue : kCFBooleanFalse, kDomain);
}

static void setMode(PSAmberMode mode) {
    CFNumberRef numberRef = CFNumberCreate(NULL, kCFNumberSInt32Type, &mode);
    CFPreferencesSetAppValue(amberModeKey, numberRef, kDomain);
    CFRelease(numberRef);
}

static void publish(NSString *switchIdentifier) {
    CFPreferencesAppSynchronize(kDomain);
    [[FSSwitchPanel sharedPanel] stateDidChangeForSwitchIdentifier:switchIdentifier];
}

- (FSSwitchState)stateForSwitchIdentifier:(NSString *)switchIdentifier {
    return currentMode() == PSAmberModeDefault ? FSSwitchStateOff : FSSwitchStateOn;
}

- (void)applyState:(FSSwitchState)newState forSwitchIdentifier:(NSString *)switchIdentifier {
    if (newState == FSSwitchStateIndeterminate)
        return;
    if (newState == FSSwitchStateOff) {
        PSAmberMode mode = currentMode();
        if (mode != PSAmberModeDefault)
            setBoth(mode == PSAmberModeBoth);
        setMode(PSAmberModeDefault);
    } else {
        setMode(bothActive() ? PSAmberModeBoth : PSAmberModeOrange);
    }
    publish(switchIdentifier);
}

- (UIColor *)primaryColorForSwitchIdentifier:(NSString *)switchIdentifier {
    if (bothActive())
        return [UIColor colorWithRed:1.00 green:0.84 blue:0.59 alpha:1.0];
    return [UIColor colorWithRed:1.0 green:0.584 blue:0.0 alpha:1.0];
}

- (BOOL)hasAlternateActionForSwitchIdentifier:(NSString *)switchIdentifier {
    return YES;
}

- (void)applyAlternateActionForSwitchIdentifier:(NSString *)switchIdentifier {
    BOOL both = !bothActive();
    setBoth(both);
    if (currentMode() != PSAmberModeDefault)
        setMode(both ? PSAmberModeBoth : PSAmberModeOrange);
    publish(switchIdentifier);
}

@end
