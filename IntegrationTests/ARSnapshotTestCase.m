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

- (void)verifyEventually:(NSString * (^)(void))verify file:(NSString *)file line:(NSUInteger)line
{
    NSString *failure = verify();
    // Recording fails on purpose, there is nothing to wait for.
    for (int attempt = 0; failure && !self.recordMode && attempt < 10; attempt++) {
        [self waitForSeconds:1.0];
        failure = verify();
    }
    if (failure) {
        XCTSourceCodeLocation *location = [[XCTSourceCodeLocation alloc] initWithFilePath:file lineNumber:line];
        XCTSourceCodeContext *context = [[XCTSourceCodeContext alloc] initWithLocation:location];
        XCTIssue *issue = [[XCTIssue alloc] initWithType:XCTIssueTypeAssertionFailure compactDescription:failure detailedDescription:nil sourceCodeContext:context associatedError:nil attachments:@[]];
        [self recordIssue:issue];
    }
}

@end
