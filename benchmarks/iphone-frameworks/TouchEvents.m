#import "TouchEvents.h"
#import <XCTest/XCTest.h>

// XCTest's private event types, as WebDriverAgent declares them.
@protocol TouchPath <NSObject>
- (instancetype)initForTouchAtPoint:(CGPoint)point offset:(double)offset;
- (void)moveToPoint:(CGPoint)point atOffset:(double)offset;
- (void)liftUpAtOffset:(double)offset;
@end
@protocol EventRecord <NSObject>
- (instancetype)initWithName:(NSString *)name interfaceOrientation:(UIInterfaceOrientation)orientation;
- (void)addPointerEventPath:(id)path;
@end
@protocol EventSender <NSObject>
- (void)synthesizeEvent:(id)event completion:(void (^)(BOOL sent, NSError *error))completion;
@end
@protocol DeviceWithSender <NSObject>
- (id<EventSender>)eventSynthesizer;
@end

BOOL SendTouch(CGPoint from, CGPoint to, NSTimeInterval hold, NSTimeInterval duration, double rate,
               NSString **problem) {
  Class pathClass = NSClassFromString(@"XCPointerEventPath");
  Class recordClass = NSClassFromString(@"XCSynthesizedEventRecord");
  id device = XCUIDevice.sharedDevice;
  if (!pathClass || !recordClass || ![device respondsToSelector:@selector(eventSynthesizer)]) {
    *problem = @"no event classes";
    return NO;
  }
  id<TouchPath> path = [[pathClass alloc] initForTouchAtPoint:from offset:0];
  if (hold > 0) [path moveToPoint:from atOffset:hold];
  int steps = rate > 0 ? MAX(1, (int)round(duration * rate)) : 1;
  for (int step = 1; step <= steps && !CGPointEqualToPoint(from, to); step++) {
    double part = (double)step / steps;
    CGPoint point = CGPointMake(from.x + (to.x - from.x) * part, from.y + (to.y - from.y) * part);
    [path moveToPoint:point atOffset:hold + duration * part];
  }
  [path liftUpAtOffset:hold + duration];
  id<EventRecord> record = [[recordClass alloc] initWithName:@"touch"
                                        interfaceOrientation:UIInterfaceOrientationPortrait];
  [record addPointerEventPath:path];

  __block BOOL done = NO, ok = NO;
  __block NSString *reason = @"no answer in 10 s";
  [[device eventSynthesizer] synthesizeEvent:record
                                  completion:^(BOOL sent, NSError *error) {
                                    dispatch_async(dispatch_get_main_queue(), ^{
                                      ok = error == nil;
                                      reason = error.localizedDescription;
                                      done = YES;
                                    });
                                  }];
  NSDate *limit = [NSDate dateWithTimeIntervalSinceNow:10];
  while (!done && limit.timeIntervalSinceNow > 0) {
    [NSRunLoop.currentRunLoop runMode:NSDefaultRunLoopMode
                           beforeDate:[NSDate dateWithTimeIntervalSinceNow:0.01]];
  }
  if (!ok) *problem = reason;
  return ok;
}
