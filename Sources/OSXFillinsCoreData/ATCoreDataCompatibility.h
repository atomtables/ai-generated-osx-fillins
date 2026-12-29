#import <CoreData/CoreData.h>

#import "ATCompatibilityMacros.h"

#if !AT_SDK_HAS_10_10
typedef NS_ENUM(NSUInteger, NSBatchUpdateRequestResultType) {
    NSStatusOnlyResultType           = 0x0,
    NSUpdatedObjectIDsResultType     = 0x1,
    NSUpdatedObjectsCountResultType  = 0x2,
};

static const NSPersistentStoreRequestType NSBatchUpdateRequestType = (NSPersistentStoreRequestType)6;
#endif

typedef void (^NSPersistentStoreAsynchronousFetchResultCompletionBlock)(id result);

@interface NSPersistentStoreResult : NSObject
@end

@interface NSPersistentStoreAsynchronousResult : NSPersistentStoreResult
@property (readonly, strong) NSManagedObjectContext *managedObjectContext;
@property (readonly, strong) NSError *operationError;
- (void)cancel;
@end

@interface NSBatchUpdateResult : NSPersistentStoreResult
@property (readonly, strong) id result;
@property (readonly) NSBatchUpdateRequestResultType resultType;
@end

@interface NSAsynchronousFetchResult : NSPersistentStoreAsynchronousResult
@property (readonly, strong) id fetchRequest;
@property (readonly, strong) NSArray *finalResult;
@end

@interface NSBatchUpdateRequest : NSPersistentStoreRequest
+ (instancetype)batchUpdateRequestWithEntityName:(NSString *)entityName;
- (instancetype)initWithEntityName:(NSString *)entityName;
- (instancetype)initWithEntity:(NSEntityDescription *)entity;
@property (readonly, copy) NSString *entityName;
@property (readonly, strong) NSEntityDescription *entity;
@property (strong) NSPredicate *predicate;
@property BOOL includesSubentities;
@property NSBatchUpdateRequestResultType resultType;
@property (copy) NSDictionary *propertiesToUpdate;
@end

@interface NSAsynchronousFetchRequest : NSPersistentStoreRequest
- (instancetype)initWithFetchRequest:(NSFetchRequest *)request
                     completionBlock:(NSPersistentStoreAsynchronousFetchResultCompletionBlock)blk;
@property (readonly, strong) NSFetchRequest *fetchRequest;
@property (readonly, copy) NSPersistentStoreAsynchronousFetchResultCompletionBlock completionBlock;
@property NSInteger estimatedResultCount;
@end

@interface NSManagedObjectContext (ATOSXFillins)
@property (copy) NSString *name;
- (NSPersistentStoreResult *)executeRequest:(NSPersistentStoreRequest *)request
                                      error:(NSError **)error;
@end

@interface NSPersistentStoreCoordinator (ATOSXFillins)
@property (copy) NSString *name;
- (void)performBlock:(void (^)(void))block;
- (void)performBlockAndWait:(void (^)(void))block;
@end
