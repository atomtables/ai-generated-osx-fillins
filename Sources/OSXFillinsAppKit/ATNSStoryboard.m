#import "ATNSStoryboard.h"

#import <objc/runtime.h>

@interface NSStoryboard ()
@property (nonatomic, copy) NSString *name;
@property (nonatomic, strong) NSBundle *bundle;
@property (nonatomic, strong) NSDictionary *infoPlist;
@property (nonatomic, copy) NSString *storyboardPath;
@end

@implementation NSStoryboard

+ (instancetype)storyboardWithName:(NSString *)name bundle:(NSBundle *)storyboardBundleOrNil
{
    if (name == nil || [name length] == 0) {
        return nil;
    }
    NSBundle *bundle = storyboardBundleOrNil ?: [NSBundle mainBundle];
    NSString *path = [bundle pathForResource:name ofType:@"storyboardc"];
    if (path == nil) {
        return nil;
    }
    NSStoryboard *storyboard = [[self alloc] init];
    storyboard.name = name;
    storyboard.bundle = bundle;
    storyboard.storyboardPath = path;
    NSString *infoPath = [path stringByAppendingPathComponent:@"Info.plist"];
    storyboard.infoPlist = [NSDictionary dictionaryWithContentsOfFile:infoPath];
    return storyboard;
}

- (id)instantiateInitialController
{
    NSString *initialID = _infoPlist[@"NSStoryboardDesignatedEntryPointIdentifier"];
    if (initialID == nil) {
        return nil;
    }
    return [self instantiateControllerWithIdentifier:initialID];
}

- (id)instantiateControllerWithIdentifier:(NSString *)identifier
{
    if (identifier == nil || _storyboardPath == nil) {
        return nil;
    }
    NSDictionary *idMap = _infoPlist[@"NSStoryboardIdentifierToNibNameMap"];
    NSString *nibName = idMap[identifier] ?: identifier;
    NSString *nibPath = [_storyboardPath stringByAppendingPathComponent:
                         [nibName hasSuffix:@".nib"] ? nibName : [nibName stringByAppendingPathExtension:@"nib"]];
    NSData *nibData = [NSData dataWithContentsOfFile:nibPath];
    if (nibData == nil) {
        return nil;
    }
    NSNib *nib = [[NSNib alloc] initWithNibData:nibData bundle:_bundle];
    NSArray *topLevel = nil;
    if (![nib instantiateWithOwner:nil topLevelObjects:&topLevel]) {
        return nil;
    }
    for (id obj in topLevel) {
        if ([obj isKindOfClass:[NSWindowController class]]) {
            objc_setAssociatedObject(obj, "ATWCStoryboardKey", self, OBJC_ASSOCIATION_RETAIN);
            return obj;
        }
        if ([obj isKindOfClass:[NSViewController class]]) {
            objc_setAssociatedObject(obj, "ATVCStoryboardKey", self, OBJC_ASSOCIATION_RETAIN);
            return obj;
        }
    }
    return [topLevel firstObject];
}

@end

@interface NSStoryboardSegue ()
@property (nonatomic, copy) void (^performHandler)(void);
@end

@implementation NSStoryboardSegue

+ (instancetype)segueWithIdentifier:(NSString *)identifier
                             source:(id)sourceController
                        destination:(id)destinationController
                     performHandler:(void (^)(void))performHandler
{
    NSStoryboardSegue *segue = [[self alloc] initWithIdentifier:identifier
                                                         source:sourceController
                                                    destination:destinationController];
    segue.performHandler = performHandler;
    return segue;
}

- (instancetype)initWithIdentifier:(NSString *)identifier
                            source:(id)sourceController
                       destination:(id)destinationController
{
    self = [super init];
    if (self != nil) {
        _identifier = [identifier copy];
        _sourceController = sourceController;
        _destinationController = destinationController;
    }
    return self;
}

- (void)perform
{
    if (_performHandler != nil) {
        _performHandler();
    }
}

@end
