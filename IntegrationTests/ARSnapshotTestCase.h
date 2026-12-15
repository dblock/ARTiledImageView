@import iOSSnapshotTestCaseCore;

// Verifies a view against IntegrationTests/ReferenceImages, without the _64 folder suffix that FBSnapshotVerifyView adds.
#define ARVerifySnapshot(view__, identifier__) FBSnapshotVerifyViewWithOptions(view__, identifier__, [NSOrderedSet orderedSetWithObject:@""], 0)

// Base class for snapshot tests. Set the RECORD_SNAPSHOTS environment variable to record references, see CONTRIBUTING.
@interface ARSnapshotTestCase : FBSnapshotTestCase

// Spins the main run loop for the given number of seconds, so that tiles can load and draw.
- (void)waitForSeconds:(NSTimeInterval)seconds;

@end
