//
//  ARTiledImageViewDrawingTests.m
//  ARTiledImageView
//
//  Drawing, tile caching and downloading of ARTiledImageView, with a data source that records what it is asked.
//

#import <ARTiledImageView/ARTiledImageView.h>
#import <ARTiledImageView/ARTiledImageViewDataSource.h>
#import "ARStubTileURLProtocol.h"

// A 128 x 128 image of 64 x 64 tiles at zoom levels 0 and 1, served from a block.
@interface ARRecordingDataSource : NSObject <ARTiledImageViewDataSource>
@property (nonatomic, strong) UIImage *tileImage;
@property (nonatomic, assign) CGSize tileSize;
@property (nonatomic, strong) NSMutableArray<NSString *> *requestedTiles;
@end

@implementation ARRecordingDataSource

- (instancetype)init
{
    self = [super init];
    if (self) {
        _tileSize = CGSizeMake(64, 64);
        _requestedTiles = [NSMutableArray array];
    }
    return self;
}

- (UIImage *)tiledImageView:(ARTiledImageView *)imageView imageTileForLevel:(NSInteger)level x:(NSInteger)x y:(NSInteger)y
{
    [self.requestedTiles addObject:[NSString stringWithFormat:@"%@/%@_%@", @(level), @(x), @(y)]];
    return self.tileImage;
}

- (CGSize)imageSizeForImageView:(ARTiledImageView *)imageView
{
    return CGSizeMake(128, 128);
}

- (CGSize)tileSizeForImageView:(ARTiledImageView *)imageView
{
    return self.tileSize;
}

- (NSInteger)minimumImageZoomLevelForImageView:(ARTiledImageView *)imageView
{
    return 0;
}

- (NSInteger)maximumImageZoomLevelForImageView:(ARTiledImageView *)imageView
{
    return 1;
}

@end

// Also downloads tiles, always the same one.
@interface ARRemoteRecordingDataSource : ARRecordingDataSource
@property (nonatomic, strong) NSURL *tileURL;
@property (nonatomic, strong) XCTestExpectation *downloaded;
@property (nonatomic, strong) NSMutableArray<NSURL *> *downloadedURLs;
@end

@implementation ARRemoteRecordingDataSource

- (NSURL *)tiledImageView:(ARTiledImageView *)imageView urlForImageTileAtLevel:(NSInteger)level x:(NSInteger)x y:(NSInteger)y
{
    return self.tileURL;
}

- (void)tiledImageView:(ARTiledImageView *)imageView didDownloadTiledImage:(UIImage *)image atURL:(NSURL *)url
{
    if (!self.downloadedURLs) {
        self.downloadedURLs = [NSMutableArray array];
    }
    [self.downloadedURLs addObject:url];
    [self.downloaded fulfill];
}

@end

@interface ARTiledImageView (Private)
@property (nonatomic, readonly) NSMutableDictionary *downloadOperations;
@end

@interface ARTiledImageViewDrawingTests : XCTestCase
@end

@implementation ARTiledImageViewDrawingTests

+ (void)setUp
{
    [super setUp];
    [ARStubTileURLProtocol install];
}

- (UIImage *)solidImage
{
    UIGraphicsBeginImageContext(CGSizeMake(64, 64));
    [[UIColor blueColor] setFill];
    UIRectFill(CGRectMake(0, 0, 64, 64));
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return image;
}

// Draws the top left 128 x 128 rect, as the tiled layer does.
- (void)draw:(ARTiledImageView *)view
{
    UIGraphicsBeginImageContext(CGSizeMake(128, 128));
    [view drawRect:CGRectMake(0, 0, 128, 128)];
    UIGraphicsEndImageContext();
}

- (void)waitForSeconds:(NSTimeInterval)seconds
{
    XCTestExpectation *expectation = [self expectationWithDescription:@"wait"];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t) (seconds * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [expectation fulfill];
    });
    [self waitForExpectations:@[ expectation ] timeout:seconds + 10];
}

- (void)testConfiguresTheLayer
{
    ARRecordingDataSource *ds = [[ARRecordingDataSource alloc] init];
    ARTiledImageView *view = [[ARTiledImageView alloc] initWithDataSource:ds];
    CATiledLayer *layer = (CATiledLayer *) view.layer;
    XCTAssertTrue([layer isKindOfClass:[CATiledLayer class]]);
    XCTAssertTrue(CGSizeEqualToSize(layer.tileSize, CGSizeMake(64, 64)));
    XCTAssertEqual(layer.levelsOfDetail, 2);
    XCTAssertTrue(CGSizeEqualToSize(view.frame.size, CGSizeMake(128, 128)));
    XCTAssertEqual(view.dataSource, ds);
}

- (void)testKeepsTheDefaultLayerTileSizeWithoutATileSize
{
    ARRecordingDataSource *ds = [[ARRecordingDataSource alloc] init];
    ds.tileSize = CGSizeZero;
    ARTiledImageView *view = [[ARTiledImageView alloc] initWithDataSource:ds];
    CATiledLayer *layer = (CATiledLayer *) view.layer;
    XCTAssertFalse(CGSizeEqualToSize(layer.tileSize, CGSizeZero));
}

- (void)testIgnoresTheContentScaleFactor
{
    ARTiledImageView *view = [[ARTiledImageView alloc] initWithDataSource:[[ARRecordingDataSource alloc] init]];
    view.contentScaleFactor = 3;
    XCTAssertEqual(view.contentScaleFactor, 1);
}

- (void)testTracksTheBoundsForThreadSafety
{
    ARTiledImageView *view = [[ARTiledImageView alloc] initWithDataSource:[[ARRecordingDataSource alloc] init]];
    XCTAssertTrue(CGRectEqualToRect([[view valueForKey:@"threadSafeBounds"] CGRectValue], CGRectMake(0, 0, 128, 128)));
    view.bounds = CGRectMake(0, 0, 256, 512);
    XCTAssertTrue(CGRectEqualToRect([[view valueForKey:@"threadSafeBounds"] CGRectValue], CGRectMake(0, 0, 256, 512)));
    view.frame = CGRectMake(10, 20, 300, 400);
    XCTAssertTrue(CGRectEqualToRect([[view valueForKey:@"threadSafeBounds"] CGRectValue], CGRectMake(0, 0, 300, 400)));
}

- (void)testDrawingRequestsTheVisibleTilesAndTheZoomLevel
{
    ARRecordingDataSource *ds = [[ARRecordingDataSource alloc] init];
    ds.tileImage = [self solidImage];
    ARTiledImageView *view = [[ARTiledImageView alloc] initWithDataSource:ds];
    [self draw:view];

    XCTAssertEqual(view.currentZoomLevel, 1);
    NSSet *expected = [NSSet setWithObjects:@"1/0_0", @"1/1_0", @"1/0_1", @"1/1_1", nil];
    XCTAssertEqualObjects([NSSet setWithArray:ds.requestedTiles], expected);
}

- (void)testDrawsTilesWithBorders
{
    ARRecordingDataSource *ds = [[ARRecordingDataSource alloc] init];
    ds.tileImage = [self solidImage];
    ARTiledImageView *view = [[ARTiledImageView alloc] initWithDataSource:ds];
    view.displayTileBorders = YES;
    XCTAssertTrue(view.displayTileBorders);

    UIGraphicsBeginImageContext(CGSizeMake(128, 128));
    [view drawRect:CGRectMake(0, 0, 128, 128)];
    UIImage *drawn = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();

    UIGraphicsBeginImageContext(CGSizeMake(128, 128));
    ARTiledImageView *plain = [[ARTiledImageView alloc] initWithDataSource:ds];
    [plain drawRect:CGRectMake(0, 0, 128, 128)];
    UIImage *withoutBorders = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();

    XCTAssertNotEqualObjects(UIImagePNGRepresentation(drawn), UIImagePNGRepresentation(withoutBorders));
}

- (void)testDrawsATileThatArrivesAfterTheFirstDraw
{
    ARRecordingDataSource *ds = [[ARRecordingDataSource alloc] init];
    ARTiledImageView *view = [[ARTiledImageView alloc] initWithDataSource:ds];

    // Without a tile image the tile is cached, but blank.
    UIGraphicsBeginImageContext(CGSizeMake(128, 128));
    [view drawRect:CGRectMake(0, 0, 128, 128)];
    UIImage *blank = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();

    ds.tileImage = [self solidImage];
    UIGraphicsBeginImageContext(CGSizeMake(128, 128));
    [view drawRect:CGRectMake(0, 0, 128, 128)];
    UIImage *drawn = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();

    XCTAssertNotEqualObjects(UIImagePNGRepresentation(blank), UIImagePNGRepresentation(drawn));
}

- (void)testDownloadsMissingTiles
{
    ARRemoteRecordingDataSource *ds = [[ARRemoteRecordingDataSource alloc] init];
    ds.tileURL = [NSURL URLWithString:@"https://tiles.example.com/SenoraSabasaGarcia/tiles/12/0_0.jpg"];
    ds.downloaded = [self expectationWithDescription:@"downloaded"];
    ds.downloaded.assertForOverFulfill = NO;
    ARTiledImageView *view = [[ARTiledImageView alloc] initWithDataSource:ds];

    [self draw:view];
    // Another draw before the downloads complete must not start a second download of the same tiles.
    [self draw:view];
    XCTAssertEqual(view.downloadOperations.count, 4);

    [self waitForExpectations:@[ ds.downloaded ] timeout:10];
    XCTAssertEqualObjects(ds.downloadedURLs.firstObject, ds.tileURL);

    [view cancelConcurrentDownloads];
}

- (void)testCancelsConcurrentDownloads
{
    ARRemoteRecordingDataSource *ds = [[ARRemoteRecordingDataSource alloc] init];
    ds.tileURL = [NSURL URLWithString:@"https://tiles.example.com/SenoraSabasaGarcia/tiles/12/0_0.jpg"];
    ARTiledImageView *view = [[ARTiledImageView alloc] initWithDataSource:ds];

    [self draw:view];
    XCTAssertEqual(view.downloadOperations.count, 4);
    [view cancelConcurrentDownloads];
    XCTAssertEqual(view.downloadOperations.count, 0);
}

- (void)testFailedDownloadsAreNotReported
{
    ARRemoteRecordingDataSource *ds = [[ARRemoteRecordingDataSource alloc] init];
    ds.tileURL = [NSURL URLWithString:@"https://tiles.example.com/SenoraSabasaGarcia/tiles/12/missing.jpg"];
    ARTiledImageView *view = [[ARTiledImageView alloc] initWithDataSource:ds];

    [self draw:view];
    // Long enough for the failure and the retry after a second.
    [self waitForSeconds:2.5];
    XCTAssertEqual(ds.downloadedURLs.count, 0);
    [view cancelConcurrentDownloads];
}

@end
