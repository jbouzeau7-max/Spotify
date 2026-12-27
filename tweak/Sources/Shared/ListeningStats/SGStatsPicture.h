// A period of Listening stats as one picture, as tall as a phone's screen, to keep or to share: the listening time, the plays,
// and the five songs and artists at the top. Drawn on the phone; it goes nowhere until the listener picks where. Main thread.
#import <UIKit/UIKit.h>
#import "SGStats.h"

// `title` is the period's name and `dates` its days, both as the page writes them. The lists go by the time listened to
// with `byTime`, else by the plays.
UIImage *SGStatsPicture(NSString *title, NSString *dates, SGStats *stats, BOOL byTime);
