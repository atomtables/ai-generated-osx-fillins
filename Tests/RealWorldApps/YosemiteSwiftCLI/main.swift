//
// YosemiteSwiftCLI — Real-world OS X 10.10-only Swift 1.2/2.0 command-line app.
//
// Uses only standard Apple OS X 10.10 frameworks (Foundation, CoreData,
// LocalAuthentication, Dispatch) with no compatibility headers.
//

import CoreData
import Dispatch
import Foundation
import LocalAuthentication

func check(condition: Bool, message: String) {
    if !condition {
        fputs("FAIL: \(message)\n", stderr)
        exit(1)
    }
}

print("YosemiteSwiftCLI (OS X 10.10 Swift app) starting...")

let processInfo = NSProcessInfo.processInfo()
let version = processInfo.operatingSystemVersion
print("  [INFO] Reported OS version: \(version.majorVersion).\(version.minorVersion).\(version.patchVersion)")

let mavericks = NSOperatingSystemVersion(majorVersion: 10, minorVersion: 9, patchVersion: 0)
check(processInfo.isOperatingSystemAtLeastVersion(mavericks), message: "OS must be >= 10.9.0")

let components = NSURLComponents(string: "https://example.org/items")!
components.queryItems = [
    NSURLQueryItem(name: "lang", value: "swift"),
    NSURLQueryItem(name: "os", value: "10.10 Yosemite"),
    NSURLQueryItem(name: "flag", value: nil)
]
let reparsed = NSURLComponents(URL: components.URL!, resolvingAgainstBaseURL: false)!
check(reparsed.queryItems?.count == 3, message: "NSURLQueryItem round-trip count mismatch")
check(reparsed.queryItems?[1].value == "10.10 Yosemite", message: "NSURLQueryItem value mismatch")

let lengthFormatter = NSLengthFormatter()
let formattedLength = lengthFormatter.stringFromValue(10.0, unit: .Kilometer)
check(!formattedLength.isEmpty, message: "NSLengthFormatter returned empty string")

let dateComponents = NSDateComponents()
dateComponents.hour = 2
dateComponents.minute = 15
let formattedDuration = NSDateComponentsFormatter.localizedStringFromDateComponents(
    dateComponents,
    unitsStyle: .Abbreviated
)
check(!formattedDuration.isEmpty, message: "NSDateComponentsFormatter returned empty string")

let qosAttr = dispatch_queue_attr_make_with_qos_class(DISPATCH_QUEUE_SERIAL, QOS_CLASS_USER_INITIATED, 0)
let workerQueue = dispatch_queue_create("com.example.swift.worker", qosAttr)
let opQueue = NSOperationQueue()
opQueue.qualityOfService = .UserInitiated
opQueue.underlyingQueue = workerQueue

var ran = false
let op = NSBlockOperation {
    ran = true
}
opQueue.addOperations([op], waitUntilFinished: true)
check(ran, message: "NSOperationQueue did not execute operation")

let batch = NSBatchUpdateRequest(entityName: "Note")
batch.propertiesToUpdate = ["archived": true]
batch.resultType = .UpdatedObjectsCountResultType
check(batch.entityName == "Note", message: "NSBatchUpdateRequest entityName mismatch")

let authContext = LAContext()
var authError: NSError?
let canAuth = authContext.canEvaluatePolicy(LAPolicy(rawValue: Int(kLAPolicyDeviceOwnerAuthenticationWithBiometrics))!, error: &authError)
if !canAuth {
    check(authError?.domain == kLAErrorDomain, message: "LAContext error domain mismatch")
}

print("YosemiteSwiftCLI: ALL CHECKS PASSED")
