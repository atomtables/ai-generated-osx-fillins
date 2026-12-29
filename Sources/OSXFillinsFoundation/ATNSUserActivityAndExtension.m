#import "ATNSUserActivityAndExtension.h"

#import "ATNSFoundationConstants.h"
#import <CoreServices/CoreServices.h>
#import <objc/runtime.h>

/* NSUserNotificationAction */

@implementation NSUserNotificationAction

+ (instancetype)actionWithIdentifier:(NSString *)identifier title:(NSString *)title
{
    NSUserNotificationAction *action = [[self alloc] init];
    action->_identifier = [identifier copy];
    action->_title = [title copy];
    return action;
}

- (id)copyWithZone:(NSZone *)zone
{
    (void)zone;
    return self;
}

@end

static char ATNSUserNotificationAdditionalActionsKey;
static char ATNSUserNotificationAdditionalActivationActionKey;

@implementation NSUserNotification (ATOSXFillins)

- (NSArray *)additionalActions
{
    return objc_getAssociatedObject(self, &ATNSUserNotificationAdditionalActionsKey);
}

- (void)setAdditionalActions:(NSArray *)additionalActions
{
    objc_setAssociatedObject(self,
                             &ATNSUserNotificationAdditionalActionsKey,
                             additionalActions,
                             OBJC_ASSOCIATION_COPY);
}

- (NSUserNotificationAction *)additionalActivationAction
{
    return objc_getAssociatedObject(self, &ATNSUserNotificationAdditionalActivationActionKey);
}

@end

/* NSUserActivity (local storage only; Handoff daemon unavailable on 10.9) */

@implementation NSUserActivity

- (instancetype)init
{
    return [self initWithActivityType:@"com.apple.useractivity.default"];
}

- (instancetype)initWithActivityType:(NSString *)activityType
{
    self = [super init];
    if (self != nil) {
        _activityType = [activityType copy] ?: @"";
        _userInfo = @{};
        _needsSave = NO;
        _supportsContinuationStreams = NO;
    }
    return self;
}

- (void)addUserInfoEntriesFromDictionary:(NSDictionary *)otherDictionary
{
    if (otherDictionary == nil || [otherDictionary count] == 0) {
        return;
    }
    NSMutableDictionary *merged = [_userInfo mutableCopy] ?: [NSMutableDictionary dictionary];
    [merged addEntriesFromDictionary:otherDictionary];
    _userInfo = [merged copy];
}

- (void)becomeCurrent
{
    /* No Handoff daemon (useractivityd) on OS X 10.9. */
}

- (void)invalidate
{
    _delegate = nil;
    _userInfo = nil;
}

- (void)getContinuationStreamsWithCompletionHandler:(void (^)(NSInputStream *inputStream,
                                                              NSOutputStream *outputStream,
                                                              NSError *error))completionHandler
{
    if (completionHandler == nil) {
        return;
    }
    NSError *error = [NSError errorWithDomain:NSCocoaErrorDomain
                                         code:NSUserActivityConnectionUnavailableError
                                     userInfo:@{ NSLocalizedDescriptionKey :
                                                     @"Handoff continuation streams are unavailable on OS X 10.9." }];
    dispatch_async(dispatch_get_main_queue(), ^{
        completionHandler(nil, nil, error);
    });
}

@end

/* NSExtensionItem */

@implementation NSExtensionItem

+ (BOOL)supportsSecureCoding
{
    return YES;
}

- (instancetype)initWithCoder:(NSCoder *)coder
{
    self = [super init];
    if (self != nil) {
        _attributedTitle = [coder decodeObjectOfClass:[NSAttributedString class]
                                               forKey:NSExtensionItemAttributedTitleKey];
        _attributedContentText = [coder decodeObjectOfClass:[NSAttributedString class]
                                                     forKey:NSExtensionItemAttributedContentTextKey];
        _attachments = [coder decodeObjectOfClass:[NSArray class]
                                           forKey:NSExtensionItemAttachmentsKey];
        _userInfo = [coder decodeObjectOfClass:[NSDictionary class]
                                        forKey:@"userInfo"];
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder
{
    if (_attributedTitle != nil) {
        [coder encodeObject:_attributedTitle forKey:NSExtensionItemAttributedTitleKey];
    }
    if (_attributedContentText != nil) {
        [coder encodeObject:_attributedContentText forKey:NSExtensionItemAttributedContentTextKey];
    }
    if (_attachments != nil) {
        [coder encodeObject:_attachments forKey:NSExtensionItemAttachmentsKey];
    }
    if (_userInfo != nil) {
        [coder encodeObject:_userInfo forKey:@"userInfo"];
    }
}

- (id)copyWithZone:(NSZone *)zone
{
    NSExtensionItem *copy = [[[self class] allocWithZone:zone] init];
    copy.attributedTitle = self.attributedTitle;
    copy.attributedContentText = self.attributedContentText;
    copy.attachments = self.attachments;
    copy.userInfo = self.userInfo;
    return copy;
}

@end

/* NSItemProvider */

@interface NSItemProvider ()
@property (nonatomic, strong) NSMutableDictionary *handlers;
@property (nonatomic, strong) NSMutableArray *typeOrder;
@end

@implementation NSItemProvider

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        _handlers = [NSMutableDictionary dictionary];
        _typeOrder = [NSMutableArray array];
    }
    return self;
}

- (instancetype)initWithItem:(id<NSSecureCoding>)item typeIdentifier:(NSString *)typeIdentifier
{
    self = [self init];
    if (self != nil && typeIdentifier != nil) {
        id<NSSecureCoding> stored = item;
        [self registerItemForTypeIdentifier:typeIdentifier
                                loadHandler:^(NSItemProviderCompletionHandler completionHandler,
                                              Class expectedValueClass,
                                              NSDictionary *options) {
            (void)options;
            if (completionHandler == nil) return;
            if (expectedValueClass != Nil && stored != nil &&
                ![(id)stored isKindOfClass:expectedValueClass]) {
                NSError *err = [NSError errorWithDomain:NSItemProviderErrorDomain
                                                   code:NSItemProviderUnexpectedValueClassError
                                               userInfo:nil];
                completionHandler(nil, err);
                return;
            }
            completionHandler(stored, nil);
        }];
    }
    return self;
}

- (instancetype)initWithContentsOfURL:(NSURL *)fileURL
{
    NSString *uti = (__bridge NSString *)kUTTypeFileURL;
    if (fileURL != nil) {
        NSString *ext = [fileURL pathExtension];
        if ([ext length] > 0) {
            CFStringRef inferred = UTTypeCreatePreferredIdentifierForTag(kUTTagClassFilenameExtension,
                                                                         (__bridge CFStringRef)ext,
                                                                         NULL);
            if (inferred != NULL) {
                uti = (__bridge_transfer NSString *)inferred;
            }
        }
    }
    return [self initWithItem:fileURL typeIdentifier:uti];
}

- (void)registerItemForTypeIdentifier:(NSString *)typeIdentifier
                          loadHandler:(NSItemProviderLoadHandler)loadHandler
{
    if (typeIdentifier == nil || loadHandler == nil) {
        return;
    }
    [_handlers setObject:[loadHandler copy] forKey:typeIdentifier];
    if (![_typeOrder containsObject:typeIdentifier]) {
        [_typeOrder addObject:[typeIdentifier copy]];
    }
}

- (NSArray *)registeredTypeIdentifiers
{
    return [_typeOrder copy];
}

- (BOOL)hasItemConformingToTypeIdentifier:(NSString *)typeIdentifier
{
    if (typeIdentifier == nil) {
        return NO;
    }
    for (NSString *registered in _typeOrder) {
        if ([registered isEqualToString:typeIdentifier] ||
            UTTypeConformsTo((__bridge CFStringRef)registered,
                             (__bridge CFStringRef)typeIdentifier)) {
            return YES;
        }
    }
    return NO;
}

- (void)loadItemForTypeIdentifier:(NSString *)typeIdentifier
                          options:(NSDictionary *)options
                completionHandler:(NSItemProviderCompletionHandler)completionHandler
{
    if (completionHandler == nil) {
        return;
    }
    NSItemProviderLoadHandler handler = (typeIdentifier != nil) ? _handlers[typeIdentifier] : nil;
    if (handler == nil && typeIdentifier != nil) {
        for (NSString *registered in _typeOrder) {
            if (UTTypeConformsTo((__bridge CFStringRef)registered,
                                 (__bridge CFStringRef)typeIdentifier)) {
                handler = _handlers[registered];
                break;
            }
        }
    }
    if (handler == nil) {
        NSError *err = [NSError errorWithDomain:NSItemProviderErrorDomain
                                           code:NSItemProviderItemUnavailableError
                                       userInfo:nil];
        completionHandler(nil, err);
        return;
    }
    handler(completionHandler, Nil, options);
}

- (void)loadPreviewImageWithOptions:(NSDictionary *)options
                  completionHandler:(NSItemProviderCompletionHandler)completionHandler
{
    if (completionHandler == nil) {
        return;
    }
    if (_previewImageHandler == nil) {
        NSError *err = [NSError errorWithDomain:NSItemProviderErrorDomain
                                           code:NSItemProviderItemUnavailableError
                                       userInfo:nil];
        completionHandler(nil, err);
        return;
    }
    _previewImageHandler(completionHandler, Nil, options);
}

- (id)copyWithZone:(NSZone *)zone
{
    NSItemProvider *copy = [[[self class] allocWithZone:zone] init];
    copy.handlers = [_handlers mutableCopy];
    copy.typeOrder = [_typeOrder mutableCopy];
    copy.previewImageHandler = _previewImageHandler;
    return copy;
}

@end
