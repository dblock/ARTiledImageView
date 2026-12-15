//
//  ARLocalTiledImageDataSourceTests.m
//  ARTiledImageView
//
//  Copyright (c) 2014 Artsy. All rights reserved.
//

#import <ARTiledImageView/ARLocalTiledImageDataSource.h>

@interface ARLocalTiledImageDataSourceTests : XCTestCase
@property (nonatomic, strong) ARLocalTiledImageDataSource *ds;
@end

@implementation ARLocalTiledImageDataSourceTests

- (void)setUp
{
    [super setUp];
    self.ds = [[ARLocalTiledImageDataSource alloc] init];
    self.ds.maxTiledHeight = 5389;
    self.ds.maxTiledWidth = 5000;
    self.ds.minTileLevel = 11;
    self.ds.maxTileLevel = 13;
    self.ds.tileSize = 512;
    self.ds.tileFormat = @"jpg";
    self.ds.tileBasePath = [[[NSBundle mainBundle] resourcePath] stringByAppendingPathComponent:@"Tiles/Armory2014/tiles"];
}

- (void)testImageTileForLevel
{
    // tile level doesn't exist
    XCTAssertNil([self.ds tiledImageView:nil imageTileForLevel:5 x:1 y:2]);
    // tile level exists
    XCTAssertTrue([[self.ds tiledImageView:nil imageTileForLevel:12 x:1 y:2] isKindOfClass:[UIImage class]]);
}

- (void)testImageSize
{
    XCTAssertTrue(CGSizeEqualToSize([self.ds imageSizeForImageView:nil], CGSizeMake(5000, 5389)));
}

- (void)testTileSize
{
    XCTAssertTrue(CGSizeEqualToSize([self.ds tileSizeForImageView:nil], CGSizeMake(512, 512)));
}

- (void)testMinimumImageZoomLevel
{
    XCTAssertEqual([self.ds minimumImageZoomLevelForImageView:nil], 11);
}

- (void)testMaximumImageZoomLevel
{
    XCTAssertEqual([self.ds maximumImageZoomLevelForImageView:nil], 13);
}

- (void)testDefaultTileSize
{
    ARLocalTiledImageDataSource *ds = [[ARLocalTiledImageDataSource alloc] init];
    XCTAssertTrue(CGSizeEqualToSize([ds tileSizeForImageView:nil], CGSizeMake(512, 512)));
}

@end
