#import "ARSnapshotTestCase.h"

@implementation ARSnapshotTestCase

- (void)setUp
{
    [super setUp];
    self.recordMode = NSProcessInfo.processInfo.environment[@"RECORD_SNAPSHOTS"].length > 0;
}

- (void)waitForSeconds:(NSTimeInterval)seconds
{
    XCTestExpectation *expectation = [self expectationWithDescription:@"wait"];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t) (seconds * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [expectation fulfill];
    });
    [self waitForExpectations:@[ expectation ] timeout:seconds + 10];
}

@end
