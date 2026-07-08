import Foundation
import LocalAuthentication

@MainActor
final class PrivacyLockManager {
    static let shared = PrivacyLockManager()
    
    private init() {}
    
    /// Checks if biometric or passcode authentication is available on the device.
    func canAuthenticate() -> Bool {
        let context = LAContext()
        var error: NSError?
        let result = context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
        if let error = error {
            print("Biometrics availability error: \(error.localizedDescription)")
        }
        return result
    }
    
    /// Requests the user to authenticate using Face ID, Touch ID, or device passcode.
    func authenticate(reason: String = "Unlock your MemoryCapsule memory vaults") async -> Bool {
        let context = LAContext()
        // Ensure the fallback button says "Enter Passcode" instead of custom options if biometric fails
        context.localizedFallbackTitle = ""
        
        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: reason
            )
            return success
        } catch {
            print("Authentication failed: \(error.localizedDescription)")
            return false
        }
    }
}
