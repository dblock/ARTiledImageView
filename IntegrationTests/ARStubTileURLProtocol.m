#import "ARStubTileURLProtocol.h"

static NSString *const ARStubTileHost = @"tiles.example.com";

@implementation ARStubTileURLProtocol

+ (void)install
{
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSURLSessionConfiguration *configuration = [NSURLSessionConfiguration ephemeralSessionConfiguration];
        configuration.protocolClasses = @[ self ];
        // SDWebImage lives inside the ARTiledImageView package product, so look it up at runtime instead of linking it.
        id config = [NSClassFromString(@"SDWebImageDownloaderConfig") valueForKey:@"defaultDownloaderConfig"];
        [config setValue:configuration forKey:@"sessionConfiguration"];
    });
}

+ (BOOL)canInitWithRequest:(NSURLRequest *)request
{
    return [request.URL.host isEqualToString:ARStubTileHost];
}

+ (NSURLRequest *)canonicalRequestForRequest:(NSURLRequest *)request
{
    return request;
}

- (void)startLoading
{
    NSURL *url = self.request.URL;
    NSString *path = [[[NSBundle mainBundle] resourcePath] stringByAppendingPathComponent:[@"Tiles" stringByAppendingString:url.path]];
    NSData *data = [NSData dataWithContentsOfFile:path];
    NSInteger status = data ? 200 : 404;
    NSHTTPURLResponse *response = [[NSHTTPURLResponse alloc] initWithURL:url statusCode:status HTTPVersion:@"HTTP/1.1" headerFields:@{ @"Content-Type" : @"image/jpeg" }];
    [self.client URLProtocol:self didReceiveResponse:response cacheStoragePolicy:NSURLCacheStorageNotAllowed];
    if (data) {
        [self.client URLProtocol:self didLoadData:data];
    }
    [self.client URLProtocolDidFinishLoading:self];
}

- (void)stopLoading
{
}

@end
