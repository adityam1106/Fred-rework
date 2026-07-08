import AuthenticationServices
import Foundation

protocol AppleSignInServicing {
    func makeRequest() -> ASAuthorizationAppleIDRequest
}

struct AppleSignInService: AppleSignInServicing {
    func makeRequest() -> ASAuthorizationAppleIDRequest {
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]
        return request
    }
}
