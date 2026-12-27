// Home's feeds on their way in, through the URLSession delegates Spotify reads them by: SPTDataLoaderService and
// HttpClientURLSession. A feed Home hides sections of is kept back until it is whole, then handed on without them
// (HomeFeed.m). Every other request passes untouched, and is told apart once, on its first data.
#import "Core/SGCore.h"
#import "Core/SGSpotifyBuild.h"
#import "Core/SGUIMode.h"
#import "HomeFeed.h"

static char kBufferKey, kPassKey, kKindKey;

// Worked out once per URL the task is on: its data comes in many chunks, and a redirect moves it to another.
static BOOL isStripped(NSURLSessionTask *task) {
    NSURL *url = task.currentRequest.URL;
    NSArray *stored = objc_getAssociatedObject(task, &kKindKey);   // @[url, stripped]
    if (!stored || (stored[0] != url && ![stored[0] isEqual:url])) {
        stored = @[url ?: NSNull.null, @(url && SGHomeHidesFeedSections(url))];
        objc_setAssociatedObject(task, &kKindKey, stored, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return [stored[1] boolValue];
}

// YES when the data is not the delegate's to see yet.
static BOOL holds(NSURLSessionTask *task, NSData *data) {
    if (!isStripped(task) || objc_getAssociatedObject(task, &kPassKey)) return NO;
    NSMutableData *buffer = objc_getAssociatedObject(task, &kBufferKey);
    if (!buffer) objc_setAssociatedObject(task, &kBufferKey, (buffer = [NSMutableData data]), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    [buffer appendData:data];
    return YES;
}

// What was kept back goes through the delegate's hooked didReceiveData like Spotify's own, with the pass mark on the
// task so the hook lets it by. A request that failed part way hands on what came, as it would have without the hook.
static void release(id<NSURLSessionDataDelegate> delegate, NSURLSession *session, NSURLSessionTask *task, NSError *error) {
    NSMutableData *buffer = objc_getAssociatedObject(task, &kBufferKey);
    if (!buffer) return;   // not a feed, or a 304 with nothing in it
    objc_setAssociatedObject(task, &kBufferKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    NSURL *url = task.currentRequest.URL;
    NSData *body = error || !url ? buffer : SGStripFeed(url, buffer) ?: buffer;
    objc_setAssociatedObject(task, &kPassKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    [delegate URLSession:session dataTask:(NSURLSessionDataTask *)task didReceiveData:body];
    objc_setAssociatedObject(task, &kPassKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

%group DataLoader
%hook SPTDataLoaderService
- (void)URLSession:(NSURLSession *)session dataTask:(NSURLSessionDataTask *)task didReceiveData:(NSData *)data {
    if (!holds(task, data)) %orig;
}
- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task didCompleteWithError:(NSError *)error {
    release((id)self, session, task, error);
    %orig;
}
%end
%end

%group HttpClient
%hook _TtC26Connectivity_HttpClientKit20HttpClientURLSession
- (void)URLSession:(NSURLSession *)session dataTask:(NSURLSessionDataTask *)task didReceiveData:(NSData *)data {
    if (!holds(task, data)) %orig;
}
- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task didCompleteWithError:(NSError *)error {
    release((id)self, session, task, error);
    %orig;
}
%end
%end

static Class delegateNamed(NSString *name) {
    Class cls = NSClassFromString(name);
    return cls && class_getInstanceMethod(cls, @selector(URLSession:dataTask:didReceiveData:))
        && class_getInstanceMethod(cls, @selector(URLSession:task:didCompleteWithError:)) ? cls : Nil;
}

%ctor {
    SGMigrateKey(@"spotifyglass.adblock.searchVideos", SGKeyHideSearchVideos);
    SGHomeCheckSavedFeeds();
    // The redesign's switch can come on while Spotify runs; the native look's is read at launch.
    if (!SGRedesignedUI() && !SGHomeHidesPreviews()) return;
    NSString *httpName = @"_TtC26Connectivity_HttpClientKit20HttpClientURLSession";
    Class dataLoader = delegateNamed(@"SPTDataLoaderService"), httpClient = delegateNamed(httpName);
    if (dataLoader) {
        %init(DataLoader, SPTDataLoaderService = dataLoader);
    }
    if (httpClient) {
        %init(HttpClient, _TtC26Connectivity_HttpClientKit20HttpClientURLSession = httpClient);
    }
    if (!SGSpotifyUses92Architecture()) SGRequireClasses(@[@"SPTDataLoaderService", httpName]);
    else if (!dataLoader && !httpClient) SGLog(@"home: no request delegate to read the feed by, its previews stay");
}
