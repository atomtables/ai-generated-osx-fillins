#import "ATCoreDataCompatibility.h"

#import <objc/runtime.h>

static char ATMOCNameKey;
static char ATPSCNameKey;
static char ATPSCQueueKey;

@implementation NSPersistentStoreResult
@end

@interface NSPersistentStoreAsynchronousResult ()
@property (readwrite, strong) NSManagedObjectContext *managedObjectContext;
@property (readwrite, strong) NSError *operationError;
@property (atomic) BOOL cancelled;
@end

@implementation NSPersistentStoreAsynchronousResult

- (void)cancel
{
    _cancelled = YES;
}

@end

@interface NSBatchUpdateResult ()
@property (readwrite, strong) id result;
@property (readwrite) NSBatchUpdateRequestResultType resultType;
@end

@implementation NSBatchUpdateResult
@end

@interface NSAsynchronousFetchResult ()
@property (readwrite, strong) id fetchRequest;
@property (readwrite, strong) NSArray *finalResult;
@end

@implementation NSAsynchronousFetchResult
@end

@implementation NSBatchUpdateRequest

+ (instancetype)batchUpdateRequestWithEntityName:(NSString *)entityName
{
    return [[self alloc] initWithEntityName:entityName];
}

- (instancetype)initWithEntityName:(NSString *)entityName
{
    self = [super init];
    if (self != nil) {
        _entityName = [entityName copy];
        _includesSubentities = YES;
        _resultType = NSStatusOnlyResultType;
    }
    return self;
}

- (instancetype)initWithEntity:(NSEntityDescription *)entity
{
    self = [self initWithEntityName:[entity name]];
    if (self != nil) {
        _entity = entity;
    }
    return self;
}

- (NSPersistentStoreRequestType)requestType
{
    return NSBatchUpdateRequestType;
}

@end

@implementation NSAsynchronousFetchRequest

- (instancetype)initWithFetchRequest:(NSFetchRequest *)request
                     completionBlock:(NSPersistentStoreAsynchronousFetchResultCompletionBlock)blk
{
    self = [super init];
    if (self != nil) {
        _fetchRequest = request;
        _completionBlock = [blk copy];
        _estimatedResultCount = 0;
    }
    return self;
}

- (NSPersistentStoreRequestType)requestType
{
    return NSFetchRequestType;
}

@end

@implementation NSManagedObjectContext (ATOSXFillins)

- (NSString *)name
{
    return objc_getAssociatedObject(self, &ATMOCNameKey);
}

- (void)setName:(NSString *)name
{
    objc_setAssociatedObject(self, &ATMOCNameKey, name, OBJC_ASSOCIATION_COPY);
}

- (NSPersistentStoreResult *)executeRequest:(NSPersistentStoreRequest *)request
                                      error:(NSError **)error
{
    if ([request isKindOfClass:[NSBatchUpdateRequest class]]) {
        NSBatchUpdateRequest *batch = (NSBatchUpdateRequest *)request;
        NSFetchRequest *fetch = [[NSFetchRequest alloc] init];
        if ([batch entity] != nil) {
            [fetch setEntity:[batch entity]];
        } else if ([batch entityName] != nil) {
            NSEntityDescription *desc = [NSEntityDescription entityForName:[batch entityName]
                                                    inManagedObjectContext:self];
            [fetch setEntity:desc];
        }
        [fetch setPredicate:[batch predicate]];
        [fetch setIncludesSubentities:[batch includesSubentities]];

        NSArray *objects = [self executeFetchRequest:fetch error:error];
        if (objects == nil) {
            return nil;
        }
        NSDictionary *updates = [batch propertiesToUpdate];
        NSMutableArray *updatedIDs = [NSMutableArray arrayWithCapacity:[objects count]];
        for (NSManagedObject *obj in objects) {
            [updates enumerateKeysAndObjectsUsingBlock:^(id key, id value, __unused BOOL *stop) {
                NSString *keyPath = [key isKindOfClass:[NSPropertyDescription class]]
                    ? [(NSPropertyDescription *)key name]
                    : key;
                id resolved = [value isKindOfClass:[NSExpression class]]
                    ? [(NSExpression *)value expressionValueWithObject:obj context:nil]
                    : value;
                if (keyPath != nil) {
                    [obj setValue:resolved forKey:keyPath];
                }
            }];
            [updatedIDs addObject:[obj objectID]];
        }
        NSBatchUpdateResult *result = [[NSBatchUpdateResult alloc] init];
        result.resultType = [batch resultType];
        if ([batch resultType] == NSUpdatedObjectIDsResultType) {
            result.result = updatedIDs;
        } else if ([batch resultType] == NSUpdatedObjectsCountResultType) {
            result.result = @([updatedIDs count]);
        } else {
            result.result = @YES;
        }
        return result;
    }

    if ([request isKindOfClass:[NSAsynchronousFetchRequest class]]) {
        NSAsynchronousFetchRequest *asyncReq = (NSAsynchronousFetchRequest *)request;
        NSAsynchronousFetchResult *asyncResult = [[NSAsynchronousFetchResult alloc] init];
        asyncResult.managedObjectContext = self;
        asyncResult.fetchRequest = asyncReq;
        [self performBlock:^{
            if (asyncResult.cancelled) {
                return;
            }
            NSError *fetchError = nil;
            NSArray *fetched = [self executeFetchRequest:[asyncReq fetchRequest] error:&fetchError];
            asyncResult.finalResult = fetched;
            asyncResult.operationError = fetchError;
            if ([asyncReq completionBlock] != nil) {
                [asyncReq completionBlock](asyncResult);
            }
        }];
        return asyncResult;
    }

    if (error != NULL) {
        *error = [NSError errorWithDomain:NSCocoaErrorDomain
                                     code:NSFeatureUnsupportedError
                                 userInfo:@{ NSLocalizedDescriptionKey : @"Unsupported NSPersistentStoreRequest subclass on OS X 10.9." }];
    }
    return nil;
}

@end

@implementation NSPersistentStoreCoordinator (ATOSXFillins)

- (NSString *)name
{
    return objc_getAssociatedObject(self, &ATPSCNameKey);
}

- (void)setName:(NSString *)name
{
    objc_setAssociatedObject(self, &ATPSCNameKey, name, OBJC_ASSOCIATION_COPY);
}

- (dispatch_queue_t)ATSerialQueue
{
    @synchronized(self) {
        dispatch_queue_t queue = objc_getAssociatedObject(self, &ATPSCQueueKey);
        if (queue == nil) {
            queue = dispatch_queue_create("com.atomtables.osxfillins.psc", DISPATCH_QUEUE_SERIAL);
            objc_setAssociatedObject(self, &ATPSCQueueKey, queue, OBJC_ASSOCIATION_RETAIN);
        }
        return queue;
    }
}

- (void)performBlock:(void (^)(void))block
{
    if (block == nil) {
        return;
    }
    dispatch_async([self ATSerialQueue], block);
}

- (void)performBlockAndWait:(void (^)(void))block
{
    if (block == nil) {
        return;
    }
    dispatch_sync([self ATSerialQueue], block);
}

@end
