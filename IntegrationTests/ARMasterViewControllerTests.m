//
//  ARMasterViewControllerTests.m
//  ARTiledImageView
//
//  Copyright (c) 2014 Artsy. All rights reserved.
//

#import "ARMasterViewController.h"

@interface ARMasterViewControllerTests : XCTestCase
@end

@implementation ARMasterViewControllerTests

- (void)testDisplaysTheMasterMenu
{
    ARMasterViewController *vc = [[ARMasterViewController alloc] initWithNibName:@"ARMasterViewController" bundle:nil];
    XCTAssertNotNil(vc.view);
}

@end
