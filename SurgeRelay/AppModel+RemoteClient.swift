import Foundation

extension AppModel {
    private static let ignoredVersionMismatchKey = "SurgeRelay.ignoredVersionMismatch.v1"

    var isClientMode: Bool { deviceMode == .client }

    var hasConfiguredRemoteServer: Bool { remoteManagementURL != nil }

    var isRemoteServerOperational: Bool {
        isClientMode && remoteConnectionState.isOperational
    }

    func startRemoteSessionIfNeeded(force: Bool = false) {
        guard isClientMode else { return }

        guard let baseURL = remoteManagementURL else {
            remoteSessionTask?.cancel()
            remoteSessionTask = nil
            remoteConnectionState = .idle
            clearRemoteProjection()
            isWorking = false
            statusMessage = "请设置服务器 Ponte 地址"
            presentedError = nil
            return
        }

        // An existing session loop already retries with backoff. Restarting it
        // on every path flap clears the UI once per second.
        if !force, remoteSessionTask != nil {
            return
        }

        remoteSessionTask?.cancel()
        remoteSessionTask = nil

        if case .unavailable = remoteConnectionState {
            remoteConnectionState = .connecting
        } else if remoteConnectionState != .connected, remoteConnectionState != .reconnecting {
            remoteConnectionState = .connecting
        }
        statusMessage = remoteConnectionState == .reconnecting ? "正在重新连接服务器…" : "正在连接服务器…"
        presentedError = nil
        let client = RemoteManagementClient(baseURL: baseURL)
        remoteSessionTask = Task { [weak self] in
            await self?.runRemoteSession(client: client)
        }
    }

    func stopRemoteSession() {
        remoteSessionTask?.cancel()
        remoteSessionTask = nil
        remoteConnectionState = .idle
    }

    func refreshRemoteState() async {
        guard isClientMode, let baseURL = remoteManagementURL else { return }
        do {
            let state = try await RemoteManagementClient(baseURL: baseURL).fetchState()
            applyRemoteState(state, baseURL: baseURL)
            remoteConnectionState = .connected
        } catch {
            if Task.isCancelled || error is CancellationError { return }
            // Keep the current projection on a one-shot refresh failure; the
            // session loop decides when to surface a full unavailable page.
            if remoteConnectionState.isOperational {
                remoteConnectionState = .reconnecting
                statusMessage = "正在重新连接服务器…"
            } else {
                markRemoteUnavailable(error.localizedDescription)
            }
        }
    }

    private func runRemoteSession(client: RemoteManagementClient) async {
        var retryDelay: TimeInterval = 2
        let maxDelay: TimeInterval = 30
        var hadSuccessfulSync = false
        var softDisconnect = false

        while !Task.isCancelled, isClientMode {
            if hadSuccessfulSync {
                remoteConnectionState = .reconnecting
                if !isWorking {
                    statusMessage = "正在重新连接服务器…"
                }
            } else if !remoteConnectionState.isOperational {
                remoteConnectionState = .connecting
                statusMessage = "正在连接服务器…"
            }
            presentedError = nil

            do {
                let state = try await client.fetchState()
                applyRemoteState(state, baseURL: client.baseURL)
                remoteConnectionState = .connected
                hadSuccessfulSync = true
                softDisconnect = false
                retryDelay = 2

                // Keep a low-frequency activity fallback beside SSE. The idle
                // interval is intentionally conservative for Cloudflare Workers
                // Free; active updates temporarily poll faster for useful progress.
                do {
                    try await withThrowingTaskGroup(of: Void.self) { group in
                        group.addTask {
                            try await client.listenForStateEvents { state in
                                self.applyRemoteState(state, baseURL: client.baseURL)
                                self.remoteConnectionState = .connected
                            }
                        }
                        group.addTask {
                            try await self.pollRemoteActivity(using: client)
                        }
                        _ = try await group.next()
                        group.cancelAll()
                    }
                } catch is CancellationError {
                    return
                } catch {
                    if Task.isCancelled { return }
                    softDisconnect = true
                    remoteConnectionState = .reconnecting
                    // Reconcile immediately so a finished update can't leave the
                    // sidebar stuck on e.g. 47% after the SSE socket dies.
                    if let activity = try? await client.fetchActivity() {
                        applyRemoteActivity(activity)
                    }
                    if !isWorking {
                        statusMessage = "实时同步中断，正在重连…"
                    }
                }
            } catch is CancellationError {
                return
            } catch {
                if Task.isCancelled { return }
                markRemoteUnavailable(error.localizedDescription)
                hadSuccessfulSync = false
                softDisconnect = false
            }

            guard !Task.isCancelled, isClientMode else { return }

            let delay = softDisconnect && hadSuccessfulSync ? 0.5 : retryDelay
            let jitter = Double.random(in: 0...0.25) * delay
            try? await Task.sleep(for: .seconds(delay + jitter))
            if !softDisconnect {
                retryDelay = min(maxDelay, max(2, retryDelay * 2))
            }
        }
    }

    /// Keeps progress/status truthful even when the SSE stream is wedged.
    private func pollRemoteActivity(using client: RemoteManagementClient) async throws {
        var workingTicks = 0
        while !Task.isCancelled {
            let activity = try await client.fetchActivity()
            applyRemoteActivity(activity)
            remoteConnectionState = .connected

            if activity.isWorking {
                workingTicks += 1
                // While the server is busy, also refresh the full projection so
                // module rows move past "updating" even if SSE events are delayed.
                if workingTicks % 5 == 0 {
                    let state = try await client.fetchState()
                    applyRemoteState(state, baseURL: client.baseURL)
                }
                try await Task.sleep(for: .seconds(1))
            } else {
                workingTicks = 0
                try await Task.sleep(for: .seconds(15))
            }
        }
        throw CancellationError()
    }

    func markRemoteUnavailable(_ message: String) {
        remoteConnectionState = .unavailable(message)
        clearRemoteProjection()
        statusMessage = "无法连接服务器"
        presentedError = nil
    }

    func runRemoteUpdateAll() async {
        guard remoteConnectionState.isOperational else {
            presentedError = "服务器无响应，无法执行此操作。"
            return
        }

        do {
            let client = try remoteClient()
            isWorking = true
            statusMessage = "正在请求服务器更新…"
            presentedError = nil
            synchronizationCompletedCount = 0
            synchronizationTotalCount = 0
            synchronizingModuleID = nil

            try await client.updateAll()
            try await monitorRemoteUpdate(using: client)

            // Refresh the complete projection once after completion. During
            // execution only the lightweight activity endpoint is polled.
            let state = try await client.fetchState()
            applyRemoteState(state, baseURL: client.baseURL)
            remoteConnectionState = .connected
        } catch is CancellationError {
            return
        } catch {
            isWorking = false
            presentedError = error.localizedDescription
            if case .connected = remoteConnectionState {
                remoteConnectionState = .reconnecting
            }
            startRemoteSessionIfNeeded()
        }
    }

    private func monitorRemoteUpdate(using client: RemoteManagementClient) async throws {
        var observedRunning = false
        var initialIdleSamples = 0

        while !Task.isCancelled {
            let activity = try await client.fetchActivity()

            if activity.isWorking {
                applyRemoteActivity(activity)
                observedRunning = true
                initialIdleSamples = 0
            } else if observedRunning {
                applyRemoteActivity(activity)
                return
            } else {
                // The server schedules update-all asynchronously. Allow up to
                // two seconds for the work token to become active; a no-op
                // update will remain idle and then finish here. Keep the local
                // pending indicator visible instead of briefly flashing idle.
                initialIdleSamples += 1
                if initialIdleSamples >= 5 {
                    applyRemoteActivity(activity)
                    return
                }
            }

            try await Task.sleep(for: .milliseconds(400))
        }
        throw CancellationError()
    }

    func clearRemoteProjection() {
        modules = []
        airportSubscriptions = []
        surgeConfigurationTargets = []
        remoteAirportCacheIDs = []
        airportConfigurationPreviewCache = nil
        airportConfigurationPreviewRevision &+= 1
        if selectedModuleID != AirportSubscriptionSummary.selectionID {
            selectedModuleID = RelayPlatform.ios.selectionID
        }
        isWorking = false
        synchronizingModuleID = nil
        synchronizationTotalCount = 0
        synchronizationCompletedCount = 0
    }

    func applyRemoteState(_ state: RemoteStatePayload, baseURL: URL) {
        guard isClientMode else { return }

        evaluateRemoteVersion(state.settings.appVersion)

        let previousSelection = selectedModuleID
        modules = state.modules.compactMap { $0.asRelayModule(baseURL: baseURL) }
        if let airports = state.airports {
            airportSubscriptions = airports.subscriptions.compactMap { payload in
                guard let id = UUID(uuidString: payload.id) else { return nil }
                return AirportSubscription(
                    id: id,
                    name: payload.name,
                    sourceURL: payload.sourceURL,
                    policyRegexFilter: payload.policyRegexFilter,
                    nodeNameTemplate: payload.nodeNameTemplate ?? "",
                    nodeNameOptimization: payload.nodeNameOptimization ?? AirportNodeNameOptimization(),
                    nodeProcessing: payload.nodeProcessing ?? AirportNodeProcessingOptions(),
                    iconURL: payload.iconURL,
                    isEnabled: payload.isEnabled,
                    lastUpdatedAt: payload.lastUpdatedAt,
                    lastError: payload.lastError
                )
            }
            surgeConfigurationTargets = airports.configurations.compactMap { payload in
                guard let id = UUID(uuidString: payload.id) else { return nil }
                return SurgeConfigurationTarget(
                    id: id,
                    path: payload.path,
                    isEnabled: payload.isEnabled,
                    lastWrittenAt: payload.lastWrittenAt
                )
            }
            remoteAirportCacheIDs = Set(
                airports.subscriptions.compactMap { payload in
                    guard payload.hasCache else { return nil }
                    return UUID(uuidString: payload.id)
                }
            )
            airportConfigurationPreviewCache = airports.configurationPreview
            airportConfigurationPreviewRevision &+= 1
        }
        applyRemoteSettings(state.settings, platforms: state.platforms)
        publishLintIssues = state.settings.publishLintIssues ?? []
        updateHistory = state.settings.updateHistory
        upstreamState.sourceURL = state.settings.scriptHubSourceURL
        upstreamState.revision = state.settings.scriptHubRevision
        upstreamState.lastCheckedAt = state.settings.scriptHubLastCheckedAt
        upstreamState.lastError = state.settings.scriptHubLastError

        applyRemoteActivity(state.activity)

        if let previousSelection,
           modules.contains(where: { $0.id == previousSelection })
            || RelayPlatform.from(selectionID: previousSelection) != nil
            || previousSelection == AirportSubscriptionSummary.selectionID {
            selectedModuleID = previousSelection
        } else if selectedModuleID == nil || !(
            modules.contains(where: { $0.id == selectedModuleID })
                || (selectedModuleID.map { RelayPlatform.from(selectionID: $0) != nil } ?? false)
                || selectedModuleID == AirportSubscriptionSummary.selectionID
        ) {
            selectedModuleID = RelayPlatform.ios.selectionID
        }
    }

    func ignoreRemoteVersionMismatch() {
        guard let mismatch = remoteVersionMismatch else { return }
        UserDefaults.standard.set(mismatch.id, forKey: Self.ignoredVersionMismatchKey)
        remoteVersionMismatch = nil
    }

    private func evaluateRemoteVersion(_ serverVersion: String) {
        let clientVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        let serverVersion = serverVersion.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clientVersion.isEmpty, !serverVersion.isEmpty, serverVersion != "—", clientVersion != serverVersion else {
            remoteVersionMismatch = nil
            return
        }
        let mismatch = RemoteVersionMismatch(clientVersion: clientVersion, serverVersion: serverVersion)
        guard UserDefaults.standard.string(forKey: Self.ignoredVersionMismatchKey) != mismatch.id else {
            remoteVersionMismatch = nil
            return
        }
        remoteVersionMismatch = mismatch
    }

    private func applyRemoteActivity(_ activity: RemoteActivityPayload) {
        isWorking = activity.isWorking
        statusMessage = activity.status
        presentedError = activity.error

        if let current = activity.currentModuleID, let uuid = UUID(uuidString: current) {
            synchronizingModuleID = uuid
        } else {
            synchronizingModuleID = nil
        }

        if activity.isWorking,
           let total = activity.totalCount,
           let completed = activity.completedCount,
           total > 0 {
            synchronizationTotalCount = total
            synchronizationCompletedCount = min(max(completed, 0), total)
        } else if activity.isWorking,
                  let progress = activity.progress,
                  progress.isFinite {
            // Compatibility fallback for an older server.
            synchronizationTotalCount = 100
            synchronizationCompletedCount = Int((progress * 100).rounded())
        } else {
            synchronizationTotalCount = 0
            synchronizationCompletedCount = 0
        }
    }

    private func applyRemoteSettings(_ remote: RemoteSettingsPayload, platforms: [RemotePlatformPayload]) {
        var next = settings
        next.refreshIntervalMinutes = remote.refreshIntervalMinutes
        next.automaticallyPublish = remote.automaticallyPublish
        next.iconSearchRegion = remote.iconSearchRegion
        let remoteProxyDNS = remote.airportProxyDNSServer ?? ""
        let proxyDNSChanged = next.airportProxyDNSServer != remoteProxyDNS
        next.airportProxyDNSServer = remoteProxyDNS
        next.webServerEnabled = remote.webServerEnabled
        next.webServerPort = remote.webServerPort
        next.scriptHubModuleURL = remote.scriptHubModuleURL
        next.automaticallyUpdateScriptHub = remote.automaticallyUpdateScriptHub
        if let mode = StorageMode(rawValue: remote.storageMode) {
            next.storageMode = mode
        }
        next.github.publicBaseURL = remote.githubPublicBaseURL
        next.github.repositoryIsPrivate = remote.githubRepositoryIsPrivate
        if let parsed = Self.parseGitHubRepository(remote.githubRepository) {
            next.github.owner = parsed.owner
            next.github.repository = parsed.repository
        }

        var platformSettings = next.platformSettings
        let moduleIDs = Set(modules.map(\.id))
        for platform in platforms {
            guard let relayPlatform = RelayPlatform(rawValue: platform.id) else { continue }
            var entry = platformSettings[relayPlatform.rawValue] ?? PlatformSettings()
            entry.isEnabled = platform.isEnabled
            let enabled = Set(platform.enabledModules.compactMap(UUID.init(uuidString:)))
            entry.disabledModules = moduleIDs.subtracting(enabled)
            entry.customIconURL = platform.customIconURL
            platformSettings[relayPlatform.rawValue] = entry
        }
        for (raw, isEnabled) in remote.platforms {
            var entry = platformSettings[raw] ?? PlatformSettings()
            entry.isEnabled = isEnabled
            platformSettings[raw] = entry
        }
        next.platformSettings = platformSettings
        // The persisted value is the last server snapshot; githubToken can be an
        // unsaved field edit. Polling must not replace that edit (including clearing it).
        if let token = remote.githubToken {
            if githubToken == settings.githubToken {
                githubToken = token
            }
            next.githubToken = token
        } else if !remote.githubTokenConfigured {
            if githubToken == settings.githubToken {
                githubToken = ""
            }
            next.githubToken = ""
        }
        settings = next
        if proxyDNSChanged {
            invalidateAirportConfigurationPreview()
        }
    }

    func remoteClient() throws -> RemoteManagementClient {
        guard let baseURL = remoteManagementURL else {
            throw RelayError.invalidOutput("请先在设置中配置服务器 Ponte 地址。")
        }
        return RemoteManagementClient(baseURL: baseURL)
    }

    func performRemoteMutation(_ work: (RemoteManagementClient) async throws -> Void) async {
        guard remoteConnectionState.isOperational else {
            presentedError = "服务器无响应，无法执行此操作。"
            return
        }
        do {
            try await work(try remoteClient())
            await refreshRemoteState()
        } catch {
            presentedError = error.localizedDescription
            if isClientMode {
                // Don't wipe the whole UI for a single failed action; the
                // background session loop will reconnect if the server is down.
                if case .connected = remoteConnectionState {
                    remoteConnectionState = .reconnecting
                }
                startRemoteSessionIfNeeded()
            }
        }
    }

    private static func parseGitHubRepository(_ value: String) -> (owner: String, repository: String)? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let path: String
        if let url = URL(string: trimmed), let host = url.host?.lowercased(), host == "github.com" {
            path = url.path
        } else {
            path = trimmed
                .replacingOccurrences(of: "https://github.com/", with: "")
                .replacingOccurrences(of: "http://github.com/", with: "")
        }
        let parts = path.split(separator: "/", omittingEmptySubsequences: true).map(String.init)
        guard parts.count >= 2 else { return nil }
        let owner = parts[0]
        let repository = parts[1]
            .replacingOccurrences(of: ".git", with: "", options: [.anchored, .backwards])
        guard !owner.isEmpty, !repository.isEmpty else { return nil }
        return (owner, repository)
    }
}
