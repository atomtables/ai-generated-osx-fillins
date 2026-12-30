#import "ATNSFileManagerCompatibility.h"

static void ATSetFileManagerError(NSError **error, NSInteger code, NSString *description)
{
    if (error != NULL) {
        *error = [NSError errorWithDomain:NSCocoaErrorDomain
                                     code:code
                                 userInfo:@{ NSLocalizedDescriptionKey : description }];
    }
}

static BOOL ATGetFileIdentity(NSURL *url, id *resourceIdentifier, id *volumeIdentifier, NSError **error)
{
    if (url == nil || ![url isFileURL]) {
        ATSetFileManagerError(error, NSFileReadUnsupportedSchemeError,
                              @"The URL must identify a file-system item.");
        return NO;
    }

    if (![url getResourceValue:resourceIdentifier forKey:NSURLFileResourceIdentifierKey error:error]) {
        return NO;
    }
    if (![url getResourceValue:volumeIdentifier forKey:NSURLVolumeIdentifierKey error:error]) {
        return NO;
    }
    if (*resourceIdentifier == nil || *volumeIdentifier == nil) {
        ATSetFileManagerError(error, NSFileReadUnknownError,
                              @"The file-system item has no resource or volume identifier.");
        return NO;
    }

    return YES;
}

static BOOL ATFileIdentitiesMatch(id firstResource, id firstVolume, id secondResource, id secondVolume)
{
    return [firstVolume isEqual:secondVolume] && [firstResource isEqual:secondResource];
}

@implementation NSFileManager (ATOSXFillins)

- (BOOL)getRelationship:(NSURLRelationship *)outRelationship
      ofDirectoryAtURL:(NSURL *)directoryURL
            toItemAtURL:(NSURL *)otherURL
                  error:(NSError **)error
{
    if (outRelationship == NULL) {
        ATSetFileManagerError(error, NSFileReadUnknownError,
                              @"The relationship output pointer must not be NULL.");
        return NO;
    }

    *outRelationship = NSURLRelationshipOther;

    if (directoryURL == nil || otherURL == nil) {
        ATSetFileManagerError(error, NSFileReadNoSuchFileError,
                              @"Directory and target URLs must not be nil.");
        return NO;
    }

    NSNumber *isDirectory = nil;
    if (![directoryURL getResourceValue:&isDirectory forKey:NSURLIsDirectoryKey error:error]) {
        return NO;
    }
    if (![isDirectory boolValue]) {
        return YES;
    }

    id directoryResource = nil;
    id directoryVolume = nil;
    id itemResource = nil;
    id itemVolume = nil;
    if (!ATGetFileIdentity(directoryURL, &directoryResource, &directoryVolume, error) ||
        !ATGetFileIdentity(otherURL, &itemResource, &itemVolume, error)) {
        return NO;
    }

    if (ATFileIdentitiesMatch(directoryResource, directoryVolume, itemResource, itemVolume)) {
        *outRelationship = NSURLRelationshipSame;
        return YES;
    }

    NSURL *currentURL = [otherURL URLByStandardizingPath];
    id prevResource = itemResource;
    id prevVolume = itemVolume;
    while (currentURL != nil && ![[currentURL path] isEqualToString:@"/"]) {
        NSURL *parentURL = [[currentURL URLByDeletingLastPathComponent] URLByStandardizingPath];
        if (parentURL == nil ||
            [parentURL isEqual:currentURL] ||
            [[parentURL path] isEqualToString:[currentURL path]]) {
            break;
        }
        id parentResource = nil;
        id parentVolume = nil;
        if (!ATGetFileIdentity(parentURL, &parentResource, &parentVolume, error)) {
            return NO;
        }
        if (ATFileIdentitiesMatch(directoryResource, directoryVolume, parentResource, parentVolume)) {
            *outRelationship = NSURLRelationshipContains;
            return YES;
        }
        if (ATFileIdentitiesMatch(parentResource, parentVolume, prevResource, prevVolume) ||
            [[parentURL path] isEqualToString:@"/"]) {
            break;
        }
        prevResource = parentResource;
        prevVolume = parentVolume;
        currentURL = parentURL;
    }

    return YES;
}

- (BOOL)getRelationship:(NSURLRelationship *)outRelationship
          ofDirectory:(NSSearchPathDirectory)directory
             inDomain:(NSSearchPathDomainMask)domainMask
          toItemAtURL:(NSURL *)url
                error:(NSError **)error
{
    if (domainMask == 0) {
        NSSearchPathDomainMask masks[] = {
            NSUserDomainMask,
            NSLocalDomainMask,
            NSNetworkDomainMask,
            NSSystemDomainMask
        };
        for (NSUInteger i = 0; i < sizeof(masks) / sizeof(masks[0]); i++) {
            NSError *candidateError = nil;
            NSURL *dirURL = [self URLForDirectory:directory
                                         inDomain:masks[i]
                                appropriateForURL:url
                                           create:NO
                                            error:&candidateError];
            if (dirURL != nil) {
                NSURLRelationship rel = NSURLRelationshipOther;
                if ([self getRelationship:&rel ofDirectoryAtURL:dirURL toItemAtURL:url error:error]) {
                    if (outRelationship != NULL) {
                        *outRelationship = rel;
                    }
                    if (rel != NSURLRelationshipOther) {
                        return YES;
                    }
                }
            }
        }
        if (outRelationship != NULL) {
            *outRelationship = NSURLRelationshipOther;
        }
        return YES;
    }

    NSURL *directoryURL = [self URLForDirectory:directory
                                       inDomain:domainMask
                              appropriateForURL:url
                                         create:NO
                                          error:error];
    if (directoryURL == nil) {
        return NO;
    }

    return [self getRelationship:outRelationship
                ofDirectoryAtURL:directoryURL
                     toItemAtURL:url
                           error:error];
}

@end
