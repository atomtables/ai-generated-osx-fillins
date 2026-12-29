#import <Foundation/Foundation.h>

#import "ATCompatibilityMacros.h"

#if !AT_SDK_HAS_10_10
typedef NS_ENUM(NSInteger, NSItemProviderErrorCode) {
    NSItemProviderUnknownError                  = -1,
    NSItemProviderItemUnavailableError          = -1000,
    NSItemProviderUnexpectedValueClassError     = -1100,
    NSItemProviderUnavailableCoercionError      = -1200,
};
#endif

typedef void (^NSItemProviderCompletionHandler)(id<NSSecureCoding> item, NSError *error);
typedef void (^NSItemProviderLoadHandler)(NSItemProviderCompletionHandler completionHandler,
                                          Class expectedValueClass,
                                          NSDictionary *options);

@interface NSUserNotificationAction : NSObject <NSCopying>
+ (instancetype)actionWithIdentifier:(NSString *)identifier title:(NSString *)title;
@property (readonly, copy) NSString *identifier;
@property (readonly, copy) NSString *title;
@end

@interface NSUserNotification (ATOSXFillins)
@property (copy) NSArray *additionalActions;
@property (readonly, copy) NSUserNotificationAction *additionalActivationAction;
@end

@protocol NSUserActivityDelegate;

@interface NSUserActivity : NSObject
- (instancetype)initWithActivityType:(NSString *)activityType;
@property (readonly, copy) NSString *activityType;
@property (copy) NSString *title;
@property (copy) NSDictionary *userInfo;
- (void)addUserInfoEntriesFromDictionary:(NSDictionary *)otherDictionary;
@property BOOL needsSave;
@property (copy) NSURL *webpageURL;
@property BOOL supportsContinuationStreams;
@property (weak) id<NSUserActivityDelegate> delegate;
- (void)becomeCurrent;
- (void)invalidate;
- (void)getContinuationStreamsWithCompletionHandler:(void (^)(NSInputStream *inputStream,
                                                              NSOutputStream *outputStream,
                                                              NSError *error))completionHandler;
@end

@protocol NSUserActivityDelegate <NSObject>
@optional
- (void)userActivityWillSave:(NSUserActivity *)userActivity;
- (void)userActivityWasContinued:(NSUserActivity *)userActivity;
- (void)userActivity:(NSUserActivity *)userActivity
 didReceiveInputStream:(NSInputStream *)inputStream
          outputStream:(NSOutputStream *)outputStream;
@end

@interface NSExtensionItem : NSObject <NSCopying, NSSecureCoding>
@property (copy) NSAttributedString *attributedTitle;
@property (copy) NSAttributedString *attributedContentText;
@property (copy) NSArray *attachments;
@property (copy) NSDictionary *userInfo;
@end

@interface NSItemProvider : NSObject <NSCopying>
- (instancetype)initWithItem:(id<NSSecureCoding>)item typeIdentifier:(NSString *)typeIdentifier;
- (instancetype)initWithContentsOfURL:(NSURL *)fileURL;
- (void)registerItemForTypeIdentifier:(NSString *)typeIdentifier
                          loadHandler:(NSItemProviderLoadHandler)loadHandler;
@property (readonly, copy) NSArray *registeredTypeIdentifiers;
- (BOOL)hasItemConformingToTypeIdentifier:(NSString *)typeIdentifier;
- (void)loadItemForTypeIdentifier:(NSString *)typeIdentifier
                          options:(NSDictionary *)options
                completionHandler:(NSItemProviderCompletionHandler)completionHandler;
@property (copy) NSItemProviderLoadHandler previewImageHandler;
- (void)loadPreviewImageWithOptions:(NSDictionary *)options
                  completionHandler:(NSItemProviderCompletionHandler)completionHandler;
@end
