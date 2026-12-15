//
//  ARTiledImageViewControllerTests.m
//  ARTiledImageView
//
//  Copyright (c) 2014 Artsy. All rights reserved.
//

#import "ARSnapshotTestCase.h"
#import "ARStubTileURLProtocol.h"
#import "ARTiledImageDemoViewController.h"

@interface ARTiledImageDemoViewControllerTests : ARSnapshotTestCase
@property (nonatomic, strong) UIWindow *window;
@property (nonatomic, strong) ARTiledImageDemoViewController *vc;
@end

@implementation ARTiledImageDemoViewControllerTests

+ (void)setUp
{
    [super setUp];
    [ARStubTileURLProtocol install];
}

- (void)show:(ARTiledImageDemoViewController *)vc
{
    self.vc = vc;
    self.window = [[UIWindow alloc] initWithFrame:CGRectMake(0, 0, 320, 480)];
    self.window.rootViewController = vc;
    XCTAssertNotNil(vc.view);
    [self.window makeKeyAndVisible];
}

- (void)testRemoteDisplaysMap
{
    ARTiledImageDemoViewController *vc = [[ARTiledImageDemoViewController alloc] init];
    // https://artsy.net/artwork/francisco-jose-de-goya-y-lucientes-senora-sabasa-garcia
    // (Courtesy National Gallery of Art, Washington)
    // The tiles are served by ARStubTileURLProtocol from Tiles/SenoraSabasaGarcia.
    vc.tilesURL = [NSURL URLWithString:@"https://tiles.example.com/SenoraSabasaGarcia"];
    vc.tiledSize = CGSizeMake(2383, 2933);
    vc.minTileLevel = 11;
    vc.maxTileLevel = 12;
    [self show:vc];
    [self waitForSeconds:3.0];
    ARVerifySnapshot(self.vc.view, @"remote");
}

- (void)testLocalDisplaysMap
{
    ARTiledImageDemoViewController *vc = [[ARTiledImageDemoViewController alloc] init];
    vc.tilesPath = [[[NSBundle mainBundle] resourcePath] stringByAppendingPathComponent:@"Tiles/Armory2014"];
    vc.tiledSize = CGSizeMake(5000, 5389);
    vc.minTileLevel = 11;
    vc.maxTileLevel = 13;
    [self show:vc];
    [self waitForSeconds:2.0];
    ARVerifySnapshot(self.vc.view, @"local");
}

@end
