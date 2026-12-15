//
//  ARWebTiledImageDataSourceTests.m
//  ARTiledImageView
//
//  Copyright (c) 2014 Artsy. All rights reserved.
//

#import <ARTiledImageView/ARWebTiledImageDataSource.h>

@interface ARWebTiledImageDataSourceTests : XCTestCase
@property (nonatomic, strong) ARWebTiledImageDataSource *ds;
@end

@implementation ARWebTiledImageDataSourceTests

- (void)setUp
{
    [super setUp];
    self.ds = [[ARWebTiledImageDataSource alloc] init];
    self.ds.maxTiledHeight = 5389;
    self.ds.maxTiledWidth = 5000;
    self.ds.minTileLevel = 11;
    self.ds.maxTileLevel = 13;
    self.ds.tileSize = 512;
    self.ds.tileFormat = @"jpg";
    self.ds.tileBaseURL = [NSURL URLWithString:@"https://example.com/tiles"];
}

- (void)testUrlForImageTile
{
    XCTAssertEqualObjects([self.ds tiledImageView:nil urlForImageTileAtLevel:1 x:2 y:3], [NSURL URLWithString:@"https://example.com/tiles/1/2_3.jpg"]);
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
    ARWebTiledImageDataSource *ds = [[ARWebTiledImageDataSource alloc] init];
    XCTAssertTrue(CGSizeEqualToSize([ds tileSizeForImageView:nil], CGSizeMake(512, 512)));
}

@end
