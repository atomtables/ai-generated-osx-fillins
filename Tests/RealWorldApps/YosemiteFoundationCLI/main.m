/*
 * YosemiteFoundationCLI — Real-world OS X 10.10-only Objective-C utility.
 *
 * Exercises Foundation, CoreData, LocalAuthentication, and libobjc APIs added
 * in OS X 10.10 using only standard Apple headers from MacOSX10.10.sdk.
 */

#import <CoreData/CoreData.h>
#import <Foundation/Foundation.h>
#import <LocalAuthentication/LocalAuthentication.h>
#import <objc/runtime.h>
#import <stdio.h>
#import <string.h>

#define CHECK(cond, msg) do { \
    if (!(cond)) { \
        fprintf(stderr, "FAIL: %s (line %d)\n", (msg), __LINE__); \
        return 1; \
    } \
} while (0)

static int test_process_info_and_strings(BOOL require1010)
{
    NSProcessInfo *pi = [NSProcessInfo processInfo];
    NSOperatingSystemVersion ver = [pi operatingSystemVersion];
    printf("  [INFO] Reported OS version: %ld.%ld.%ld\n",
           (long)ver.majorVersion, (long)ver.minorVersion, (long)ver.patchVersion);

    NSOperatingSystemVersion mavericks = { 10, 9, 0 };
    CHECK([pi isOperatingSystemAtLeastVersion:mavericks], "OS must be >= 10.9.0");
    if (require1010) {
        NSOperatingSystemVersion yosemite = { 10, 10, 0 };
        CHECK([pi isOperatingSystemAtLeastVersion:yosemite], "OS must be >= 10.10.0");
    }

    NSString *sample = @"OS X Yosemite Compatibility Suite";
    CHECK([sample containsString:@"Yosemite"], "containsString failed");
    CHECK(![sample containsString:@"Mavericks"], "containsString false positive");
    CHECK([sample localizedCaseInsensitiveContainsString:@"yosemite"],
          "localizedCaseInsensitiveContainsString failed");
    CHECK(![sample localizedCaseInsensitiveContainsString:@"mavericks"],
          "localizedCaseInsensitiveContainsString false positive");

    CHECK(object_isClass([NSObject class]), "object_isClass(NSObject) should be true");
    CHECK(!object_isClass(sample), "object_isClass(NSString instance) should be false");
    printf("  [OK] NSProcessInfo, NSString search APIs, object_isClass\n");
    return 0;
}

static int test_url_components_and_formatters(void)
{
    NSURLComponents *comp = [[NSURLComponents alloc] initWithString:@"https://example.org/search"];
    comp.queryItems = @[
        [NSURLQueryItem queryItemWithName:@"q" value:@"hello world"],
        [NSURLQueryItem queryItemWithName:@"tag" value:@"swift"],
        [NSURLQueryItem queryItemWithName:@"tag" value:@"objc"],
        [NSURLQueryItem queryItemWithName:@"empty" value:nil],
    ];
    NSURL *builtURL = comp.URL;
    CHECK(builtURL != nil, "NSURLComponents.URL returned nil");

    NSURLComponents *reparsed = [[NSURLComponents alloc] initWithURL:builtURL resolvingAgainstBaseURL:NO];
    CHECK(reparsed.queryItems.count == 4, "round-trip queryItems count mismatch");
    CHECK([((NSURLQueryItem *)reparsed.queryItems[0]).name isEqualToString:@"q"], "queryItem[0].name mismatch");
    CHECK([((NSURLQueryItem *)reparsed.queryItems[0]).value isEqualToString:@"hello world"], "queryItem[0].value mismatch");
    CHECK([((NSURLQueryItem *)reparsed.queryItems[2]).value isEqualToString:@"objc"], "duplicate query key lost");
    CHECK([((NSURLQueryItem *)reparsed.queryItems[3]).name isEqualToString:@"empty"], "nil-value query item lost");

    NSLengthFormatter *lenFmt = [[NSLengthFormatter alloc] init];
    NSString *km = [lenFmt stringFromValue:5.0 unit:NSLengthFormatterUnitKilometer];
    NSString *mi = [lenFmt stringFromValue:3.1 unit:NSLengthFormatterUnitMile];
    CHECK(km.length > 0 && mi.length > 0, "NSLengthFormatter failed");

    NSMassFormatter *massFmt = [[NSMassFormatter alloc] init];
    NSString *kg = [massFmt stringFromValue:72.5 unit:NSMassFormatterUnitKilogram];
    CHECK(kg.length > 0, "NSMassFormatter failed");

    NSEnergyFormatter *enFmt = [[NSEnergyFormatter alloc] init];
    NSString *kcal = [enFmt stringFromValue:250.0 unit:NSEnergyFormatterUnitKilocalorie];
    CHECK(kcal.length > 0, "NSEnergyFormatter failed");

    NSDateComponents *dc = [[NSDateComponents alloc] init];
    dc.hour = 1;
    dc.minute = 30;
    NSString *dur = [NSDateComponentsFormatter localizedStringFromDateComponents:dc
                                                                      unitsStyle:NSDateComponentsFormatterUnitsStyleAbbreviated];
    CHECK(dur.length > 0, "NSDateComponentsFormatter failed");

    NSDateIntervalFormatter *intFmt = [[NSDateIntervalFormatter alloc] init];
    intFmt.dateStyle = NSDateIntervalFormatterShortStyle;
    intFmt.timeStyle = NSDateIntervalFormatterShortStyle;
    NSDate *start = [NSDate dateWithTimeIntervalSince1970:1413417600]; /* Oct 16, 2014 */
    NSDate *end = [start dateByAddingTimeInterval:7200];
    NSString *range = [intFmt stringFromDate:start toDate:end];
    CHECK(range.length > 0, "NSDateIntervalFormatter failed");

    printf("  [OK] NSURLComponents/QueryItem & 10.10 formatters\n");
    return 0;
}

static int test_queues_coordinator_and_extensions(void)
{
    dispatch_queue_t underlying = dispatch_queue_create("com.example.underlying", DISPATCH_QUEUE_SERIAL);
    NSOperationQueue *oq = [[NSOperationQueue alloc] init];
    oq.qualityOfService = NSQualityOfServiceUserInitiated;
    oq.underlyingQueue = underlying;

    __block BOOL opRan = NO;
    NSBlockOperation *op = [NSBlockOperation blockOperationWithBlock:^{
        opRan = YES;
    }];
    op.qualityOfService = NSQualityOfServiceUserInitiated;
    [oq addOperations:@[op] waitUntilFinished:YES];
    CHECK(opRan, "NSOperationQueue did not run operation");
    CHECK(oq.underlyingQueue == underlying, "underlyingQueue mismatch");

    NSString *tmpPath = [NSTemporaryDirectory() stringByAppendingPathComponent:@"yosemite_coord_test.txt"];
    NSURL *tmpURL = [NSURL fileURLWithPath:tmpPath];
    [@"test payload" writeToURL:tmpURL atomically:YES encoding:NSUTF8StringEncoding error:nil];

    NSFileAccessIntent *readIntent = [NSFileAccessIntent readingIntentWithURL:tmpURL
                                                                      options:NSFileCoordinatorReadingWithoutChanges];
    NSFileCoordinator *coord = [[NSFileCoordinator alloc] initWithFilePresenter:nil];
    dispatch_semaphore_t sem = dispatch_semaphore_create(0);
    __block NSError *coordErr = nil;
    __block NSString *readBack = nil;
    [coord coordinateAccessWithIntents:@[readIntent] queue:oq byAccessor:^(NSError *error) {
        coordErr = error;
        if (error == nil) {
            readBack = [NSString stringWithContentsOfURL:readIntent.URL
                                                encoding:NSUTF8StringEncoding
                                                   error:nil];
        }
        dispatch_semaphore_signal(sem);
    }];
    CHECK(dispatch_semaphore_wait(sem, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC)) == 0,
          "NSFileCoordinator timed out");
    CHECK(coordErr == nil && [readBack isEqualToString:@"test payload"],
          "NSFileCoordinator read mismatch");
    [[NSFileManager defaultManager] removeItemAtURL:tmpURL error:nil];

    NSBackgroundActivityScheduler *sched = [[NSBackgroundActivityScheduler alloc] initWithIdentifier:@"com.example.sync"];
    sched.interval = 60.0;
    CHECK([sched.identifier isEqualToString:@"com.example.sync"], "scheduler id mismatch");
    [sched invalidate];

    NSUserActivity *act = [[NSUserActivity alloc] initWithActivityType:@"com.example.notes.edit"];
    act.title = @"Draft Note";
    [act addUserInfoEntriesFromDictionary:@{ @"docId" : @42 }];
    CHECK([act.userInfo[@"docId"] isEqual:@42], "NSUserActivity userInfo mismatch");

    NSItemProvider *provider = [[NSItemProvider alloc] initWithItem:@"hello extension"
                                                     typeIdentifier:@"public.utf8-plain-text"];
    CHECK([provider hasItemConformingToTypeIdentifier:@"public.plain-text"],
          "NSItemProvider UTI conformance failed");
    NSExtensionItem *extItem = [[NSExtensionItem alloc] init];
    extItem.attachments = @[provider];
    CHECK(extItem.attachments.count == 1, "NSExtensionItem attachments mismatch");

    dispatch_semaphore_t itemSem = dispatch_semaphore_create(0);
    __block id loaded = nil;
    [provider loadItemForTypeIdentifier:@"public.utf8-plain-text"
                                options:nil
                      completionHandler:^(id<NSSecureCoding> item, NSError *error) {
        if (error == nil) {
            loaded = item;
        }
        dispatch_semaphore_signal(itemSem);
    }];
    CHECK(dispatch_semaphore_wait(itemSem, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC)) == 0,
          "NSItemProvider loadItem timed out");
    CHECK([loaded isEqual:@"hello extension"], "NSItemProvider loaded item mismatch");

    printf("  [OK] NSOperationQueue QoS, NSFileCoordinator, NSBackgroundActivityScheduler, NSUserActivity, NSItemProvider\n");
    return 0;
}

static int test_core_data_and_local_auth(void)
{
    NSManagedObjectModel *model = [[NSManagedObjectModel alloc] init];
    NSEntityDescription *noteEntity = [[NSEntityDescription alloc] init];
    noteEntity.name = @"Note";
    noteEntity.managedObjectClassName = @"NSManagedObject";

    NSAttributeDescription *titleAttr = [[NSAttributeDescription alloc] init];
    titleAttr.name = @"title";
    titleAttr.attributeType = NSStringAttributeType;

    NSAttributeDescription *archivedAttr = [[NSAttributeDescription alloc] init];
    archivedAttr.name = @"archived";
    archivedAttr.attributeType = NSBooleanAttributeType;

    noteEntity.properties = @[titleAttr, archivedAttr];
    model.entities = @[noteEntity];

    NSPersistentStoreCoordinator *psc = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:model];
    NSError *err = nil;
    NSPersistentStore *store = [psc addPersistentStoreWithType:NSInMemoryStoreType
                                                 configuration:nil
                                                           URL:nil
                                                       options:nil
                                                         error:&err];
    CHECK(store != nil && err == nil, "CoreData in-memory store failed");

    NSManagedObjectContext *ctx = [[NSManagedObjectContext alloc] init];
    ctx.persistentStoreCoordinator = psc;

    for (NSString *t in @[@"First", @"Second", @"Third"]) {
        NSManagedObject *obj = [NSEntityDescription insertNewObjectForEntityForName:@"Note"
                                                             inManagedObjectContext:ctx];
        [obj setValue:t forKey:@"title"];
        [obj setValue:@NO forKey:@"archived"];
    }
    CHECK([ctx save:&err], "CoreData save failed");

    NSBatchUpdateRequest *req = [NSBatchUpdateRequest batchUpdateRequestWithEntityName:@"Note"];
    req.propertiesToUpdate = @{ @"archived" : @YES };
    req.resultType = NSUpdatedObjectsCountResultType;
    CHECK(req.requestType == NSBatchUpdateRequestType, "NSBatchUpdateRequest type mismatch");

    LAContext *la = [[LAContext alloc] init];
    NSError *laErr = nil;
    BOOL canAuth = [la canEvaluatePolicy:(LAPolicy)kLAPolicyDeviceOwnerAuthenticationWithBiometrics error:&laErr];
    if (!canAuth) {
        CHECK(laErr != nil && [laErr.domain isEqualToString:@kLAErrorDomain],
              "LAContext error domain mismatch");
    }

    printf("  [OK] CoreData NSBatchUpdateRequest & LocalAuthentication LAContext\n");
    return 0;
}

int main(int argc, const char *argv[])
{
    @autoreleasepool {
        BOOL require1010 = NO;
        for (int i = 1; i < argc; i++) {
            if (strcmp(argv[i], "--require-10-10") == 0) {
                require1010 = YES;
            }
        }
        printf("YosemiteFoundationCLI (OS X 10.10-only ObjC app) starting...\n");
        if (test_process_info_and_strings(require1010) != 0) return 1;
        if (test_url_components_and_formatters() != 0) return 1;
        if (test_queues_coordinator_and_extensions() != 0) return 1;
        if (test_core_data_and_local_auth() != 0) return 1;
        printf("YosemiteFoundationCLI: ALL CHECKS PASSED\n");
    }
    return 0;
}
