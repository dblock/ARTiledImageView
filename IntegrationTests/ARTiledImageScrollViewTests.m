//
//  ARTiledImageScrollViewTests.m
//  ARTiledImageView
//
//  Copyright (c) 2014 Artsy. All rights reserved.
//

#import <ARTiledImageView/ARLocalTiledImageDataSource.h>
#import <ARTiledImageView/ARTiledImageScrollView.h>
#import "ARSnapshotTestCase.h"
#import "ARTiledImageDemoViewController.h"

@interface ARTiledImageScrollViewTests : ARSnapshotTestCase
@property (nonatomic, strong) UIWindow *window;
@property (nonatomic, strong) ARTiledImageDemoViewController *vc;
@end

@implementation ARTiledImageScrollViewTests

- (void)setUp
{
    [super setUp];
    self.window = [[UIWindow alloc] initWithFrame:CGRectMake(0, 0, 320, 480)];
    self.vc = [[ARTiledImageDemoViewController alloc] init];
    self.vc.tilesPath = [[[NSBundle mainBundle] resourcePath] stringByAppendingPathComponent:@"Tiles/Armory2014"];
    self.vc.tiledSize = CGSizeMake(5000, 5389);
    self.vc.minTileLevel = 11;
    self.vc.maxTileLevel = 13;
    self.window.rootViewController = self.vc;
    XCTAssertNotNil(self.vc.view);
    [self.window makeKeyAndVisible];
}

- (void)testCentersByDefault
{
    [self.vc.scrollView setMinimumZoomScale:0.01];
    [self.vc.scrollView setZoomScale:0.2 animated:NO];
    [self waitForSeconds:2.0];
    ARVerifySnapshot(self.vc.view, @"centered");
}

- (void)testCentersToTheTopIfNeeded
{
    [self.vc.scrollView setMinimumZoomScale:0.01];
    [self.vc.scrollView setCenterOnZoomOut:NO];
    [self.vc.scrollView setZoomScale:0.2 animated:NO];
    [self waitForSeconds:2.0];
    ARVerifySnapshot(self.vc.view, @"top-aligned");
}

- (void)testFillsVerticallyByDefault
{
    [self.vc.scrollView zoomToFit:NO];
    [self waitForSeconds:2.0];
    ARVerifySnapshot(self.vc.view, @"fills-vertically");
}

- (void)testFillsHorizontallyIfSetToAspectFit
{
    self.vc.scrollView.contentMode = UIViewContentModeScaleAspectFit;
    [self.vc.scrollView setMaxMinZoomScalesForCurrentBounds];
    [self.vc.scrollView zoomToFit:NO];
    [self waitForSeconds:2.0];
    ARVerifySnapshot(self.vc.view, @"fills-horizontally");
}

@end
