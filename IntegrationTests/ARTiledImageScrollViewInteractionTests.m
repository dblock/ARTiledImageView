//
//  ARTiledImageScrollViewInteractionTests.m
//  ARTiledImageView
//
//  Gestures, zoom and the background image of ARTiledImageScrollView, without snapshots.
//

#import <ARTiledImageView/ARLocalTiledImageDataSource.h>
#import <ARTiledImageView/ARTiledImageScrollView.h>
#import <ARTiledImageView/ARTiledImageView.h>
#import <ARTiledImageView/ARImageBackedTiledView.h>

// Not part of the public header.
@interface ARTiledImageScrollView (Private)
@property (nonatomic, readonly) ARTiledImageView *tiledImageView;
@property (nonatomic, readonly) UIImageView *backgroundImageView;
- (CGFloat)zoomLevel;
- (CGRect)rectAroundPoint:(CGPoint)point atZoomScale:(CGFloat)zoomScale;
- (void)handleDoubleTap:(UIGestureRecognizer *)gestureRecognizer;
- (void)handleTwoFingerTap:(UIGestureRecognizer *)gestureRecognizer;
- (void)mapPanGestureHandler:(UIPanGestureRecognizer *)panGesture;
@end

// Reports the tile zoom level changes.
@interface ARRecordingScrollView : ARTiledImageScrollView
@property (nonatomic, assign) NSInteger zoomLevelChanges;
@end

@implementation ARRecordingScrollView

- (void)tileZoomLevelDidChange
{
    self.zoomLevelChanges++;
}

@end

// A pan gesture that is always in the given state.
@interface ARStatePanGestureRecognizer : UIPanGestureRecognizer
@property (nonatomic, assign) UIGestureRecognizerState fixedState;
@end

@implementation ARStatePanGestureRecognizer

- (UIGestureRecognizerState)state
{
    return self.fixedState;
}

@end

@interface ARTiledImageScrollViewInteractionTests : XCTestCase
@property (nonatomic, strong) UIWindow *window;
@property (nonatomic, strong) ARLocalTiledImageDataSource *ds;
@property (nonatomic, strong) ARRecordingScrollView *scrollView;
@end

@implementation ARTiledImageScrollViewInteractionTests

- (void)setUp
{
    [super setUp];
    self.ds = [[ARLocalTiledImageDataSource alloc] init];
    self.ds.maxTiledWidth = 5000;
    self.ds.maxTiledHeight = 5389;
    self.ds.minTileLevel = 11;
    self.ds.maxTileLevel = 13;
    self.ds.tileFormat = @"jpg";
    self.ds.tileBasePath = [[[NSBundle mainBundle] resourcePath] stringByAppendingPathComponent:@"Tiles/Armory2014/tiles"];

    self.window = [[UIWindow alloc] initWithFrame:CGRectMake(0, 0, 320, 480)];
    self.scrollView = [[ARRecordingScrollView alloc] initWithFrame:self.window.bounds];
    self.scrollView.dataSource = self.ds;
    [self.window addSubview:self.scrollView];
    [self.window makeKeyAndVisible];
}

- (void)waitForSeconds:(NSTimeInterval)seconds
{
    XCTestExpectation *expectation = [self expectationWithDescription:@"wait"];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t) (seconds * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [expectation fulfill];
    });
    [self waitForExpectations:@[ expectation ] timeout:seconds + 10];
}

- (void)testSetup
{
    XCTAssertEqual(self.scrollView.delegate, self.scrollView);
    XCTAssertTrue(self.scrollView.centerOnZoomOut);
    XCTAssertNotNil(self.scrollView.doubleTapGesture);
    XCTAssertTrue(CGSizeEqualToSize(self.scrollView.originalSize, CGSizeMake(5000, 5389)));
    XCTAssertEqualWithAccuracy(self.scrollView.maximumZoomScale, 0.6, 0.0001);
    XCTAssertTrue([[self.scrollView viewForZoomingInScrollView:self.scrollView] isKindOfClass:[ARImageBackedTiledView class]]);
}

- (void)testMinimumZoomScaleFillsTheBounds
{
    // Fills vertically by default: the larger of the two scales.
    XCTAssertEqualWithAccuracy(self.scrollView.minimumZoomScale, 480.0 / 5389.0, 0.0001);

    self.scrollView.contentMode = UIViewContentModeScaleAspectFit;
    [self.scrollView setMaxMinZoomScalesForCurrentBounds];
    XCTAssertEqualWithAccuracy(self.scrollView.minimumZoomScale, 320.0 / 5000.0, 0.0001);
}

- (void)testMinimumZoomScaleDoesNotExceedOne
{
    self.ds.maxTiledWidth = 100;
    self.ds.maxTiledHeight = 100;
    [self.scrollView setMaxMinZoomScalesForCurrentBounds];
    XCTAssertEqualWithAccuracy(self.scrollView.minimumZoomScale, 1.0, 0.0001);
}

- (void)testZoomToFit
{
    self.scrollView.minimumZoomScale = 0.01;
    self.scrollView.zoomScale = 0.3;
    [self.scrollView setMaxMinZoomScalesForCurrentBounds];
    [self.scrollView zoomToFit:NO];
    XCTAssertEqualWithAccuracy(self.scrollView.zoomScale, self.scrollView.minimumZoomScale, 0.0001);
}

- (void)testZoomLevelIsRelativeToTheMaximumZoomScale
{
    self.scrollView.minimumZoomScale = 0.01;
    self.scrollView.zoomScale = 0.3;
    XCTAssertEqualWithAccuracy(self.scrollView.zoomLevel, 0.5, 0.0001);
}

- (void)testZoomRelativePoint
{
    self.scrollView.originalSize = CGSizeMake(1000, 1000);
    self.scrollView.contentSize = CGSizeMake(500, 250);
    CGPoint point = [self.scrollView zoomRelativePoint:CGPointMake(100, 100)];
    XCTAssertTrue(CGPointEqualToPoint(point, CGPointMake(50, 25)));
}

- (void)testCenterOnPoint
{
    self.scrollView.minimumZoomScale = 0.01;
    self.scrollView.zoomScale = 0.5;
    self.scrollView.contentSize = CGSizeMake(5000, 5000);
    [self.scrollView centerOnPoint:CGPointMake(1000, 1000) animated:NO];
    XCTAssertTrue(CGPointEqualToPoint(self.scrollView.centerPoint, CGPointMake(1000, 1000)));
    // 1000 * 0.5 - half of the 320 x 480 frame.
    XCTAssertTrue(CGPointEqualToPoint(self.scrollView.contentOffset, CGPointMake(340, 260)));
}

- (void)testPanningClearsTheCenterPoint
{
    self.scrollView.centerPoint = CGPointMake(10, 20);
    ARStatePanGestureRecognizer *pan = [[ARStatePanGestureRecognizer alloc] init];

    pan.fixedState = UIGestureRecognizerStateChanged;
    [self.scrollView mapPanGestureHandler:pan];
    XCTAssertTrue(CGPointEqualToPoint(self.scrollView.centerPoint, CGPointMake(10, 20)));

    pan.fixedState = UIGestureRecognizerStateBegan;
    [self.scrollView mapPanGestureHandler:pan];
    XCTAssertTrue(CGPointEqualToPoint(self.scrollView.centerPoint, CGPointZero));
}

- (void)testResizingKeepsTheCenterPoint
{
    self.scrollView.minimumZoomScale = 0.01;
    self.scrollView.zoomScale = 0.5;
    self.scrollView.contentSize = CGSizeMake(5000, 5000);
    [self.scrollView centerOnPoint:CGPointMake(1000, 1000) animated:NO];

    self.scrollView.frame = CGRectMake(0, 0, 200, 300);
    XCTAssertTrue(CGPointEqualToPoint(self.scrollView.centerPoint, CGPointMake(1000, 1000)));
    // 1000 * 0.5 - half of the new 200 x 300 frame.
    XCTAssertTrue(CGPointEqualToPoint(self.scrollView.contentOffset, CGPointMake(400, 350)));
}

- (void)testCenterContentInsetsASmallContent
{
    self.scrollView.contentSize = CGSizeMake(100, 200);
    [self.scrollView scrollViewDidZoom:self.scrollView];
    XCTAssertTrue(UIEdgeInsetsEqualToEdgeInsets(self.scrollView.contentInset, UIEdgeInsetsMake(140, 110, 140, 110)));
}

- (void)testCenterContentLeavesALargeContent
{
    self.scrollView.contentSize = CGSizeMake(1000, 2000);
    [self.scrollView scrollViewDidZoom:self.scrollView];
    XCTAssertTrue(UIEdgeInsetsEqualToEdgeInsets(self.scrollView.contentInset, UIEdgeInsetsZero));
}

- (void)testCenterOnZoomOutCanBeDisabled
{
    self.scrollView.centerOnZoomOut = NO;
    self.scrollView.contentSize = CGSizeMake(100, 200);
    [self.scrollView scrollViewDidZoom:self.scrollView];
    XCTAssertTrue(UIEdgeInsetsEqualToEdgeInsets(self.scrollView.contentInset, UIEdgeInsetsZero));
}

- (void)testRectAroundPoint
{
    CGRect rect = [self.scrollView rectAroundPoint:CGPointMake(100, 100) atZoomScale:0.5];
    XCTAssertTrue(CGRectEqualToRect(rect, CGRectMake(100 - 320, 100 - 480, 640, 960)));
}

- (void)testDoubleTapZoomsIn
{
    self.scrollView.minimumZoomScale = 0.01;
    self.scrollView.zoomScale = 0.1;
    [self.scrollView handleDoubleTap:self.scrollView.doubleTapGesture];
    [self waitForSeconds:1.0];
    XCTAssertEqualWithAccuracy(self.scrollView.zoomScale, 0.15, 0.01);
}

- (void)testDoubleTapUsesTheZoomStep
{
    self.scrollView.minimumZoomScale = 0.01;
    self.scrollView.zoomStep = 2;
    self.scrollView.zoomScale = 0.1;
    [self.scrollView handleDoubleTap:self.scrollView.doubleTapGesture];
    [self waitForSeconds:1.0];
    XCTAssertEqualWithAccuracy(self.scrollView.zoomScale, 0.2, 0.01);
}

- (void)testDoubleTapAtTheMaximumZoomsOut
{
    self.scrollView.minimumZoomScale = 0.01;
    self.scrollView.zoomScale = self.scrollView.maximumZoomScale;
    [self.scrollView handleDoubleTap:self.scrollView.doubleTapGesture];
    [self waitForSeconds:1.0];
    XCTAssertEqualWithAccuracy(self.scrollView.zoomScale, 0.01, 0.01);
}

- (void)testTwoFingerTapZoomsOut
{
    self.scrollView.minimumZoomScale = 0.01;
    self.scrollView.zoomScale = 0.3;
    [self.scrollView handleTwoFingerTap:nil];
    [self waitForSeconds:1.0];
    XCTAssertEqualWithAccuracy(self.scrollView.zoomScale, 0.2, 0.01);
}

- (void)testTwoFingerTapAtTheMinimumZoomsIn
{
    self.scrollView.minimumZoomScale = 0.1;
    self.scrollView.zoomScale = 0.1;
    [self.scrollView handleTwoFingerTap:nil];
    [self waitForSeconds:1.0];
    XCTAssertEqualWithAccuracy(self.scrollView.zoomScale, self.scrollView.maximumZoomScale, 0.01);
}

- (void)testZoomingReportsTheTileZoomLevelChange
{
    XCTAssertEqual(self.scrollView.zoomLevelChanges, 0);

    // The tiled image view learns its zoom level when it draws.
    UIGraphicsBeginImageContext(CGSizeMake(512, 512));
    [self.scrollView.tiledImageView drawRect:CGRectMake(0, 0, 512, 512)];
    UIGraphicsEndImageContext();
    XCTAssertEqual(self.scrollView.tiledImageView.currentZoomLevel, 13);

    [self.scrollView scrollViewDidZoom:self.scrollView];
    XCTAssertEqual(self.scrollView.tileZoomLevel, 13);
    XCTAssertEqual(self.scrollView.zoomLevelChanges, 1);

    // The same level is not a change.
    [self.scrollView scrollViewDidZoom:self.scrollView];
    XCTAssertEqual(self.scrollView.zoomLevelChanges, 1);
}

- (void)testDisplayTileBordersIsPassedToTheTiledImageView
{
    XCTAssertFalse(self.scrollView.tiledImageView.displayTileBorders);
    self.scrollView.displayTileBorders = YES;
    XCTAssertTrue(self.scrollView.displayTileBorders);
    XCTAssertTrue(self.scrollView.tiledImageView.displayTileBorders);
}

- (void)testBackgroundImage
{
    UIGraphicsBeginImageContext(CGSizeMake(8, 8));
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();

    self.scrollView.backgroundImage = image;
    XCTAssertEqual(self.scrollView.backgroundImage, image);
    XCTAssertEqual(self.scrollView.backgroundImageView.image, image);
}

- (void)testBackgroundImageURL
{
    NSString *path = [[[NSBundle mainBundle] resourcePath] stringByAppendingPathComponent:@"Tiles/Armory2014/large.jpg"];
    NSURL *url = [NSURL fileURLWithPath:path];
    self.scrollView.backgroundImageURL = url;
    XCTAssertEqualObjects(self.scrollView.backgroundImageURL, url);

    NSPredicate *loaded = [NSPredicate predicateWithBlock:^BOOL(id view, NSDictionary *bindings) {
        return [(UIImageView *) view image] != nil;
    }];
    [self waitForExpectations:@[ [self expectationForPredicate:loaded evaluatedWithObject:self.scrollView.backgroundImageView handler:nil] ] timeout:10];
}

@end
