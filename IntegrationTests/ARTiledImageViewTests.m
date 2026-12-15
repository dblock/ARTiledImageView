//
//  ARTiledImageViewTests.m
//  ARTiledImageView
//
//  Copyright (c) 2014 Artsy. All rights reserved.
//

#import <ARTiledImageView/ARTiledImageView.h>
#import <ARTiledImageView/ARLocalTiledImageDataSource.h>

@interface ARTiledImageViewTests : XCTestCase
@end

@implementation ARTiledImageViewTests

- (void)testEnsuresAMinimumImageSize
{
    ARLocalTiledImageDataSource *ds = [[ARLocalTiledImageDataSource alloc] init];
    ds.maxTiledHeight = 400;
    ds.maxTiledWidth = 500;
    CGSize minimumSize = CGSizeMake(600, 700);
    ARTiledImageView *imageView = [[ARTiledImageView alloc] initWithDataSource:ds minimumSize:minimumSize];
    XCTAssertTrue(CGSizeEqualToSize(imageView.frame.size, minimumSize));
}

@end
