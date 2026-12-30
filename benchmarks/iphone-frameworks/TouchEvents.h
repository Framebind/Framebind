#import <UIKit/UIKit.h>

/// Sends one finger along a straight line at an even speed. XCTest's own gestures read the app's
/// element tree first, which makes the app build it; this one reads nothing. It rests `hold`
/// seconds before it moves. XCTest fills in the points between two moves; `rate` above 0 sends that
/// many a second instead. Returns NO, with the reason, when this XCTest has no such call.
BOOL SendTouch(CGPoint from, CGPoint to, NSTimeInterval hold, NSTimeInterval duration, double rate,
               NSString **problem);
