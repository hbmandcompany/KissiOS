import SwiftUI

/// Dependency container for repositories and services. Swap mocks for production SDKs here.
@MainActor
final class AppEnvironment: ObservableObject {
    let authRepository: AuthRepository
    let kissRepository: KissRepository

    init(
        authRepository: AuthRepository? = nil,
        kissRepository: KissRepository? = nil
    ) {
        // MARK: - Production wiring
        // Replace MockAuthService with KissAuthAPI(baseURL:secureStorage:)
        // Replace MockKissGenerationService with KissInferenceClient (FLUX / ranking / identity embeddings)
        let kiss = kissRepository ?? KissRepository(generation: MockKissGenerationService())
        let auth = authRepository ?? AuthRepository(service: MockAuthService())

        self.authRepository = auth
        self.kissRepository = kiss
    }
}
