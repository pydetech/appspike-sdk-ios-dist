import AppSpikeSDKRemoteConfig
import AppSpikeSDKCore
import SwiftUI

@main
struct SampleApp: App {
    @StateObject private var initState = AppSpikeInitState()
    @StateObject private var viewModel = RemoteConfigViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
                .environmentObject(initState)
                .onAppear {
                    initState.start(onSessionReady: { [viewModel] in
                        // A session arrived, at launch or later from the SDK's
                        // own retry: run the fetch an offline start skipped.
                        viewModel.fetchAndActivate()
                    }, onStoredConfigLoaded: { [viewModel] in
                        viewModel.refreshAllEntries()
                    })
                }
        }
    }
}

@MainActor
final class AppSpikeInitState: ObservableObject {
    @Published var status: String = "Not initialized"
    @Published var isInitialized = false
    @Published var isSessionReady = AppSpike.shared.isSessionReady
    /// True once Remote Config has loaded what this device stored: from then
    /// on reads serve the last activated config, online or not.
    @Published var isConfigLoaded = false

    private var hasStarted = false

    var sessionStatus: String {
        isSessionReady ? "Session ready" : "No session yet"
    }

    /// Reads the API key from the single documented constant. There is no
    /// runtime key-entry field: the key belongs in `ApiKey.swift` at build
    /// time, the way a real app ships it.
    func start(
        onSessionReady: @escaping @MainActor () -> Void,
        onStoredConfigLoaded: @escaping @MainActor () -> Void
    ) {
        guard !hasStarted else { return }
        hasStarted = true

        guard appSpikeApiKey != apiKeyPlaceholder else {
            status = "No API key — replace \(apiKeyPlaceholder) in \(apiKeyLocation)"
            return
        }
        SampleDefaults.apply()

        // Registered before initialize, so it never misses the session. It
        // runs once, on the main thread, whichever attempt gets the session:
        // this launch's initialize or a retry the SDK makes by itself after
        // an offline start, which calls no initialize callback.
        AppSpike.shared.addOnSessionReadyListener { [weak self] in
            Task { @MainActor in
                self?.isSessionReady = true
                onSessionReady()
            }
        }

        initialize(apiKey: appSpikeApiKey)

        // Initialize starts loading the stored config at once; the sample
        // waits for that, never for the server's answer, before its first
        // read, so an offline start shows the stored values or the defaults.
        Task { [weak self] in
            try? await AppSpikeRemoteConfig.shared.ensureInitialized()
            self?.isConfigLoaded = true
            onStoredConfigLoaded()
        }
    }

    private func initialize(apiKey: String) {
        AppSpike.shared.initialize(
            apiKey: apiKey,
            modules: [AppSpikeRemoteConfig.shared]
        ) { [weak self] result in
            Task { @MainActor in
                switch result {
                case .success:
                    self?.status = "Initialized"
                    self?.isInitialized = true
                case .error(let message):
                    // On an offline start this says the SDK keeps retrying.
                    self?.status = "Error: \(message)"
                }
            }
        }
    }
}
