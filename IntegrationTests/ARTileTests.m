//
//  ARTileTests.m
//  ARTiledImageView
//
//  Copyright (c) 2014 Artsy. All rights reserved.
//

#import <ARTiledImageView/ARTile.h>

// Xcode calls this by name, it is not part of the public header.
@interface ARTile (QuickLook)
- (id)debugQuickLookObject;
@end

@interface ARTileTests : XCTestCase
@end

@implementation ARTileTests

- (void)testQuickLookObjectIsTheTileImageWithABorder
{
    UIGraphicsBeginImageContext(CGSizeMake(64, 32));
    [[UIColor whiteColor] setFill];
    UIRectFill(CGRectMake(0, 0, 64, 32));
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();

    ARTile *tile = [[ARTile alloc] initWithImage:image rect:CGRectMake(512, 1024, 64, 32)];
    UIImage *preview = [tile debugQuickLookObject];

    XCTAssertTrue([preview isKindOfClass:[UIImage class]]);
    XCTAssertTrue(CGSizeEqualToSize(preview.size, image.size));
    XCTAssertNotEqualObjects(UIImagePNGRepresentation(preview), UIImagePNGRepresentation(image));
}

- (void)testQuickLookObjectWithoutAnImage
{
    ARTile *tile = [[ARTile alloc] initWithImage:nil rect:CGRectZero];
    XCTAssertNil([tile debugQuickLookObject]);
}

@end
