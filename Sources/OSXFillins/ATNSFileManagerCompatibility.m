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

    if (directoryURL == nil) {
        ATSetFileManagerError(error, NSFileReadNoSuchFileError,
                              @"The directory URL must not be nil.");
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

    NSURL *parentURL = otherURL;
    while (parentURL != nil) {
        id parentResource = nil;
        id parentVolume = nil;
        if (!ATGetFileIdentity(parentURL, &parentResource, &parentVolume, error)) {
            return NO;
        }
        if (ATFileIdentitiesMatch(directoryResource, directoryVolume, parentResource, parentVolume)) {
            *outRelationship = NSURLRelationshipContains;
            return YES;
        }

        NSURL *nextParentURL = [parentURL URLByDeletingLastPathComponent];
        if ([nextParentURL isEqual:parentURL]) {
            break;
        }
        parentURL = nextParentURL;
    }

    return YES;
}

- (BOOL)getRelationship:(NSURLRelationship *)outRelationship
          ofDirectory:(NSSearchPathDirectory)directory
             inDomain:(NSSearchPathDomainMask)domainMask
          toItemAtURL:(NSURL *)url
                error:(NSError **)error
{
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
