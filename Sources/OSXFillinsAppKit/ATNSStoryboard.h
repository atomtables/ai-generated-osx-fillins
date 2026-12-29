#import <AppKit/AppKit.h>

@interface NSStoryboard : NSObject
+ (instancetype)storyboardWithName:(NSString *)name bundle:(NSBundle *)storyboardBundleOrNil;
- (id)instantiateInitialController;
- (id)instantiateControllerWithIdentifier:(NSString *)identifier;
@end

@interface NSStoryboardSegue : NSObject
+ (instancetype)segueWithIdentifier:(NSString *)identifier
                             source:(id)sourceController
                        destination:(id)destinationController
                     performHandler:(void (^)(void))performHandler;
- (instancetype)initWithIdentifier:(NSString *)identifier
                            source:(id)sourceController
                       destination:(id)destinationController;
@property (readonly, copy) NSString *identifier;
@property (readonly) id sourceController;
@property (readonly) id destinationController;
- (void)perform;
@end

@protocol NSSeguePerforming <NSObject>
@optional
- (void)prepareForSegue:(NSStoryboardSegue *)segue sender:(id)sender;
- (void)performSegueWithIdentifier:(NSString *)identifier sender:(id)sender;
- (BOOL)shouldPerformSegueWithIdentifier:(NSString *)identifier sender:(id)sender;
@end
