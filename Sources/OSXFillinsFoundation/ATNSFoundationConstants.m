#import "ATNSFoundationConstants.h"

/* Calendar identifiers and NSURL file-resource keys live in CoreFoundation
 * (libOSXFillinsCoreFoundation.dylib) to match macOS two-level namespaces. */

const float NSURLSessionTaskPriorityDefault = 0.5f;
const float NSURLSessionTaskPriorityLow = 0.25f;
const float NSURLSessionTaskPriorityHigh = 0.75f;

NSString * const NSLocaleLanguageConfidenceHigh = @"high";
NSString * const NSLocaleLanguageConfidenceMedium = @"medium";
NSString * const NSLocaleLanguageConfidenceLow = @"low";

NSString * const NSMetadataItemContainerIdentifierKey = @"_kMDItemDisplayNameWithExtensions";
NSString * const NSMetadataItemContentTypeKey = @"kMDItemContentType";
NSString * const NSMetadataItemContentTypeTreeKey = @"kMDItemContentTypeTree";
NSString * const NSMetadataQueryAccessibleUbiquitousExternalDocumentsScope = @"NSMetadataQueryAccessibleUbiquitousExternalDocumentsScope";
NSString * const NSMetadataQueryExternalDocumentsScope = @"NSMetadataQueryExternalDocumentsScope";
NSString * const NSMetadataQueryPerAppExternalDocumentsScope = @"NSMetadataQueryPerAppExternalDocumentsScope";
NSString * const NSMetadataQueryUpdateAddedItemsKey = @"kMDQueryUpdateAddedItems";
NSString * const NSMetadataQueryUpdateChangedItemsKey = @"kMDQueryUpdateChangedItems";
NSString * const NSMetadataQueryUpdateRemovedItemsKey = @"kMDQueryUpdateRemovedItems";
NSString * const NSMetadataUbiquitousItemContainerDisplayNameKey = @"NSMetadataUbiquitousItemContainerDisplayNameKey";
NSString * const NSMetadataUbiquitousItemDownloadRequestedKey = @"NSMetadataUbiquitousItemDownloadRequestedKey";
NSString * const NSMetadataUbiquitousItemIsExternalDocumentKey = @"NSMetadataUbiquitousItemIsExternalDocumentKey";
NSString * const NSMetadataUbiquitousItemIsSharedKey = @"NSMetadataUbiquitousItemIsSharedKey";
NSString * const NSMetadataUbiquitousItemURLInLocalContainerKey = @"NSMetadataUbiquitousItemURLInLocalContainerKey";
NSString * const NSMetadataUbiquitousSharedItemOwnerNameKey = @"NSMetadataUbiquitousSharedItemOwnerNameKey";
NSString * const NSMetadataUbiquitousSharedItemPermissionsKey = @"NSMetadataUbiquitousSharedItemPermissionsKey";
NSString * const NSMetadataUbiquitousSharedItemReadOnlyPermissions = @"NSMetadataUbiquitousSharedItemReadOnlyPermissions";
NSString * const NSMetadataUbiquitousSharedItemReadWritePermissions = @"NSMetadataUbiquitousSharedItemReadWritePermissions";
NSString * const NSMetadataUbiquitousSharedItemRoleKey = @"NSMetadataUbiquitousSharedItemRoleKey";
NSString * const NSMetadataUbiquitousSharedItemRoleOwner = @"NSMetadataUbiquitousSharedItemRoleOwner";
NSString * const NSMetadataUbiquitousSharedItemRoleParticipant = @"NSMetadataUbiquitousSharedItemRoleParticipant";

NSString * const NSProgressFileOperationKindUploading = @"Uploading";
NSString * const NSProgressPhysicalFileURLKey = @"NSProgressPhysicalFileURLKey";
NSString * const NSProgressScriptProgressCategory = @"NSProgressScriptProgressCategory";
NSString * const NSProgressScriptTitleKey = @"NSProgressScriptTitleKey";

NSString * const NSStringEncodingDetectionSuggestedEncodingsKey = @"NSStringEncodingDetectionSuggestedEncodingsKey";
NSString * const NSStringEncodingDetectionDisallowedEncodingsKey = @"NSStringEncodingDetectionDisallowedEncodingsKey";
NSString * const NSStringEncodingDetectionUseOnlySuggestedEncodingsKey = @"NSStringEncodingDetectionUseOnlySuggestedEncodingsKey";
NSString * const NSStringEncodingDetectionAllowLossyKey = @"NSStringEncodingDetectionAllowLossyKey";
NSString * const NSStringEncodingDetectionFromWindowsKey = @"NSStringEncodingDetectionFromWindowsKey";
NSString * const NSStringEncodingDetectionLossySubstitutionKey = @"NSStringEncodingDetectionLossySubstitutionKey";
NSString * const NSStringEncodingDetectionLikelyLanguageKey = @"NSStringEncodingDetectionLikelyLanguageKey";

/* NSURL*Key file-resource constants are defined in ATCoreFoundationCompatibility.c */

NSString * const NSUserActivityTypeBrowsingWeb = @"NSUserActivityTypeBrowsingWeb";
NSString * const NSURLErrorBackgroundTaskCancelledReasonKey = @"NSURLErrorBackgroundTaskCancelledReasonKey";

NSString * const NSExtensionItemsAndErrorsKey = @"NSExtensionItemsAndErrorsKey";
NSString * const NSExtensionItemAttributedTitleKey = @"NSExtensionItemAttributedTitleKey";
NSString * const NSExtensionItemAttributedContentTextKey = @"NSExtensionItemAttributedContentTextKey";
NSString * const NSExtensionItemAttachmentsKey = @"NSExtensionItemAttachmentsKey";
NSString * const NSExtensionJavaScriptPreprocessingResultsKey = @"NSExtensionJavaScriptPreprocessingResultsKey";
NSString * const NSItemProviderPreferredImageSizeKey = @"NSItemProviderPreferredImageSizeKey";
NSString * const NSItemProviderErrorDomain = @"NSItemProviderErrorDomain";
