@import iOSSnapshotTestCaseCore;

// Verifies a view against IntegrationTests/ReferenceImages, without the _64 folder suffix that FBSnapshotVerifyView adds.
// Tiles draw asynchronously, so a slow machine can snapshot a view that has not drawn yet: the verification is retried for a few seconds before it fails.
#define ARVerifySnapshot(view__, identifier__) \
    [self verifyEventually:^NSString * { \
        return [self snapshotVerifyViewOrLayer:view__ identifier:identifier__ suffixes:[NSOrderedSet orderedSetWithObject:@""] overallTolerance:0 defaultReferenceDirectory:(@FB_REFERENCE_IMAGE_DIR) defaultImageDiffDirectory:(@IMAGE_DIFF_DIR)]; \
    } file:@__FILE__ line:__LINE__]

// Base class for snapshot tests. Set the RECORD_SNAPSHOTS environment variable to record references, see CONTRIBUTING.
@interface ARSnapshotTestCase : FBSnapshotTestCase

// Spins the main run loop for the given number of seconds, so that tiles can load and draw.
- (void)waitForSeconds:(NSTimeInterval)seconds;

// Runs a verification that returns an error description, or nil, until it succeeds or about 10 seconds pass. Records a failure with the last description. Use ARVerifySnapshot.
- (void)verifyEventually:(NSString * (^)(void))verify file:(NSString *)file line:(NSUInteger)line;

@end
