#import <Foundation/Foundation.h>

// Serves https://tiles.example.com/<name>/... from the Tiles/<name>/... folder of the app bundle, so tests need no network.
@interface ARStubTileURLProtocol : NSURLProtocol

// Makes SDWebImage downloads go through this protocol, call before the first download.
+ (void)install;

@end
