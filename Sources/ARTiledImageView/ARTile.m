//
//  ARTile.m
//  ARTiledImageView
//
//  Created by Daniel Doubrovkine on 4/1/14.
//  Copyright (c) 2014 Artsy. All rights reserved.
//

#import <ARTiledImageView/ARTile.h>

@implementation ARTile

- (instancetype)initWithImage:(UIImage *)anImage rect:(CGRect)rect
{
    self = [super init];
    if (self == nil) return nil;
    
    _tileImage = anImage;
    _tileRect = rect;
    
    return self;
}

- (void)drawInRect:(CGRect)rect blendMode:(CGBlendMode)blendMode alpha:(CGFloat)alpha
{
    [self.tileImage drawInRect:rect blendMode:blendMode alpha:alpha];
}

// The tile image with a border and the tile's rect, for Xcode's Quick Look.
- (id)debugQuickLookObject
{
    UIImage *image = self.tileImage;
    if (!image) {
        return nil;
    }

    UIGraphicsBeginImageContextWithOptions(image.size, NO, image.scale);
    [image drawAtPoint:CGPointZero];

    CGRect bounds = CGRectMake(0, 0, image.size.width, image.size.height);
    [[UIColor redColor] setStroke];
    UIBezierPath *border = [UIBezierPath bezierPathWithRect:CGRectInset(bounds, 0.5, 0.5)];
    border.lineWidth = 1;
    [border stroke];

    NSString *label = NSStringFromCGRect(self.tileRect);
    NSDictionary *attributes = @{ NSFontAttributeName : [UIFont boldSystemFontOfSize:12], NSForegroundColorAttributeName : [UIColor redColor] };
    [label drawAtPoint:CGPointMake(4, 4) withAttributes:attributes];

    UIImage *preview = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return preview;
}


@end

