import CoreGraphics
import XCTest
@testable import SurgeRelay

final class SurgeRelayTests: XCTestCase {
    func testStableAndBetaUpstreamsLoadBothEngineScripts() async throws {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [ScriptHubFixtureURLProtocol.self]
        let service = ScriptHubUpstreamService(session: URLSession(configuration: configuration))
        for channel in [ScriptHubChannel.stable, .beta] {
            let result = try await service.fetchManagedModule(from: channel.moduleURL, previousRevision: nil)
            XCTAssertNotNil(result.scripts["Rewrite-Parser.js"])
            XCTAssertNotNil(result.scripts["script-converter.js"])
            XCTAssertFalse(result.scripts.keys.contains { $0.contains(".beta.") })
            let unchanged = try await service.fetchManagedModule(from: channel.moduleURL, previousRevision: result.revision)
            XCTAssertFalse(unchanged.changed)
        }
        let stable = try await service.fetchManagedModule(from: ScriptHubChannel.stable.moduleURL, previousRevision: nil)
        let beta = try await service.fetchManagedModule(from: ScriptHubChannel.beta.moduleURL, previousRevision: stable.revision)
        XCTAssertTrue(beta.changed)
    }

    func testScriptHubChannelsPreserveExistingAddresses() throws {
        XCTAssertEqual(ScriptHubChannel.detect(ScriptHubChannel.stable.moduleURL), .stable)
        XCTAssertEqual(ScriptHubChannel.detect(ScriptHubChannel.beta.moduleURL), .beta)
        XCTAssertEqual(ScriptHubChannel.detect("https://example.com/custom.sgmodule"), .custom)
        var settings = AppSettings()
        settings.scriptHubModuleURL = ScriptHubChannel.beta.moduleURL
        let restored = try JSONDecoder().decode(AppSettings.self, from: JSONEncoder().encode(settings))
        XCTAssertEqual(ScriptHubChannel.detect(restored.scriptHubModuleURL), .beta)
    }

    func testBetaScriptsUseCanonicalEngineNames() throws {
        for name in ["Rewrite-Parser", "script-converter", "rule-parser", "script-hub"] {
            let beta = try XCTUnwrap(URL(string: "https://raw.githubusercontent.com/org/repo/main/\(name).beta.js"))
            let stable = try XCTUnwrap(URL(string: "https://raw.githubusercontent.com/org/repo/main/\(name).js"))
            XCTAssertEqual(ScriptHubUpstreamService.engineFileName(for: beta), "\(name).js")
            XCTAssertEqual(ScriptHubUpstreamService.engineFileName(for: stable), "\(name).js")
        }
    }

    func testFilenameSanitizerCreatesSurgeModuleExtension() {
        XCTAssertEqual(FilenameSanitizer.sgmoduleName(from: "YouTube Ads.sgmodule"), "YouTube-Ads.sgmodule")
        XCTAssertEqual(FilenameSanitizer.sgmoduleName(from: "folder/bad:name"), "folder-bad-name.sgmodule")
        XCTAssertEqual(FilenameSanitizer.individualRelayName(from: "123.sgmodule"), "123-SurgeRelay.sgmodule")
        XCTAssertEqual(FilenameSanitizer.individualRelayName(from: "123-SurgeRelay.sgmodule"), "123-SurgeRelay.sgmodule")
    }

    func testAutomaticSourceFormat() throws {
        XCTAssertEqual(ModuleSourceFormat.automatic.scriptHubType(for: try XCTUnwrap(URL(string: "https://example.com/test.plugin"))), "loon-plugin")
        XCTAssertEqual(ModuleSourceFormat.automatic.scriptHubType(for: try XCTUnwrap(URL(string: "https://hub.kelee.one/Tool/Loon/Demo.lpx"))), "loon-plugin")
        XCTAssertEqual(ModuleSourceFormat.automatic.scriptHubType(for: try XCTUnwrap(URL(string: "https://example.com/test.sgmodule"))), "surge-module")
        XCTAssertEqual(ModuleSourceFormat.automatic.scriptHubType(for: try XCTUnwrap(URL(string: "https://example.com/rewrite.conf"))), "qx-rewrite")
        XCTAssertTrue(ModuleSourceFormat.automatic.isNativeSurgeModule(for: try XCTUnwrap(URL(string: "https://example.com/test.sgmodule?x=1"))))
        XCTAssertTrue(ModuleSourceFormat.surge.isNativeSurgeModule(for: try XCTUnwrap(URL(string: "https://example.com/no-extension"))))

        let detected = RelayModule(
            name: "Detected",
            sourceURL: "https://example.com/demo.lpx",
            outputFileName: "detected",
            detectedSourceFormat: .loon
        )
        XCTAssertEqual(detected.sourceFormatDisplayTitle, "自动识别（Loon）")
    }

    func testModuleSourceIdentityPreventsEquivalentDuplicates() {
        XCTAssertTrue(ModuleSourceIdentity.matches(
            " HTTPS://Example.com:443/path/module.sgmodule#preview ",
            "https://example.com/path/module.sgmodule"
        ))
        XCTAssertTrue(ModuleSourceIdentity.matches("http://example.com", "http://EXAMPLE.com:80/"))
        XCTAssertFalse(ModuleSourceIdentity.matches(
            "https://example.com/path/module.sgmodule?variant=one",
            "https://example.com/path/module.sgmodule?variant=two"
        ))
    }

    func testWebErrorPayloadIncludesUserFacingMessage() throws {
        let response = WebHTTPResponse.error(status: 409, message: "该模块已经添加，不能重复添加。")
        let payload = try XCTUnwrap(JSONSerialization.jsonObject(with: response.body) as? [String: String])

        XCTAssertEqual(response.status, 409)
        XCTAssertEqual(payload["message"], "该模块已经添加，不能重复添加。")
    }

    func testRefreshPolicyDoesNotRefreshAgainBeforeInterval() {
        let now = Date(timeIntervalSince1970: 10_000)
        XCTAssertFalse(RefreshPolicy.isDue(
            lastUpdatedAt: now.addingTimeInterval(-59 * 60),
            intervalMinutes: 60,
            now: now
        ))
        XCTAssertTrue(RefreshPolicy.isDue(
            lastUpdatedAt: now.addingTimeInterval(-60 * 60),
            intervalMinutes: 60,
            now: now
        ))
        XCTAssertFalse(RefreshPolicy.isDue(lastUpdatedAt: nil, intervalMinutes: 0, now: now))
    }

    func testScriptHubConversionURLPreservesOriginalAddress() async throws {
        let module = RelayModule(
            name: "Test",
            sourceURL: "https://example.com/path/plugin.conf?token=abc",
            sourceFormat: .loon,
            outputFileName: "my module"
        )
        let url = try await ScriptHubClient().conversionURL(module: module, baseURL: "http://script.hub/")
        XCTAssertTrue(url.absoluteString.contains("https://example.com/path/plugin.conf?token=abc/_end_/my-module.sgmodule"))
        XCTAssertTrue(url.absoluteString.contains("type=loon-plugin"))
        XCTAssertTrue(url.absoluteString.contains("target=surge-module"))
    }

    func testScriptHubAdvancedOptionsAreAddedToConversionURL() async throws {
        var options = ScriptHubOptions()
        options.policy = "Proxy Group"
        options.mitmAdd = "one.example.com,two.example.com"
        options.convertAllScripts = true
        options.compatibilityOnly = true
        let module = RelayModule(
            name: "Advanced",
            sourceURL: "https://example.com/plugin.conf",
            sourceFormat: .loon,
            outputFileName: "fallback",
            scriptHubOptions: options
        )

        let url = try await ScriptHubClient().conversionURL(module: module, baseURL: "http://script.hub")
        let value = url.absoluteString
        XCTAssertTrue(value.contains("/_end_/fallback.sgmodule"))
        XCTAssertTrue(value.contains("jsc=."))
        XCTAssertTrue(value.contains("compatibilityOnly=true"))
        XCTAssertTrue(value.contains("policy=Proxy%20Group"))
        XCTAssertTrue(value.contains("hnadd=one.example.com,two.example.com"))
        XCTAssertFalse(value.contains("&n="))
        XCTAssertFalse(value.contains("category="))
        XCTAssertFalse(value.contains("icon="))
    }

    func testGitHubRawURL() throws {
        var settings = GitHubSettings()
        settings.owner = "someone"
        settings.repository = "relay"
        settings.branch = "main"
        settings.directory = "modules"
        XCTAssertEqual(
            try XCTUnwrap(settings.rawURL(for: "YouTube.sgmodule")).absoluteString,
            "https://raw.githubusercontent.com/someone/relay/main/modules/YouTube.sgmodule"
        )
    }

    func testPublicRepositoryDoesNotExposePublishedURL() {
        var settings = GitHubSettings()
        settings.repositoryIsPrivate = false
        settings.publicBaseURL = "https://unused.example.workers.dev"
        XCTAssertNil(settings.publicURL(for: "Demo.sgmodule"))
    }

    func testPrivateRepositoryRequiresCloudflareAndUsesItWhenConfigured() throws {
        var settings = GitHubSettings()
        settings.repositoryIsPrivate = true
        XCTAssertNil(settings.publicURL(for: "Demo.sgmodule"))
        settings.publicBaseURL = "https://surge-relay.example.workers.dev/"
        XCTAssertEqual(
            try XCTUnwrap(settings.publicURL(for: "assets/demo/script.js")).absoluteString,
            "https://surge-relay.example.workers.dev/assets/demo/script.js"
        )
    }

    func testSettingsDecodeWithoutSyncedTokenOrRepositoryVisibility() throws {
        let data = Data(#"{"github":{"owner":"someone","repository":"relay","branch":"main","directory":"modules"}}"#.utf8)
        let settings = try JSONDecoder().decode(AppSettings.self, from: data)
        XCTAssertEqual(settings.githubToken, "")
        XCTAssertNil(settings.github.repositoryIsPrivate)
    }

    func testLegacyCustomCombinedNameMigratesToFixedName() throws {
        let data = Data(#"{"combinedModuleFileName":"Custom.sgmodule"}"#.utf8)
        let settings = try JSONDecoder().decode(AppSettings.self, from: data)
        XCTAssertEqual(settings.combinedModuleFileName, AppSettings.fixedCombinedModuleFileName)
    }

    func testStorageModeUsesFixedCombinedOutputName() throws {
        var settings = AppSettings()
        settings.localModuleDirectory = "/tmp/Surge Relay"
        settings.github.repositoryIsPrivate = true
        settings.github.publicBaseURL = "https://surge-relay.example.workers.dev"

        settings.storageMode = .local
        XCTAssertEqual(settings.combinedModuleFileName, "Surge-Relay.sgmodule")
        XCTAssertNil(settings.publishedURL(for: "Surge-Relay.sgmodule"))
        XCTAssertEqual(
            try XCTUnwrap(settings.localCombinedModuleURL(for: .ios)).path,
            "/tmp/Surge Relay/Surge-Relay.sgmodule"
        )

        settings.storageMode = .gitHub
        XCTAssertNil(settings.localCombinedModuleURL(for: .ios))
        XCTAssertEqual(try XCTUnwrap(settings.publishedURL(for: "Surge-Relay.sgmodule")).host, "surge-relay.example.workers.dev")
    }

    func testSelectingSurgeFolderCreatesNestedConfigurationLayout() {
        let selected = URL(filePath: "/tmp/Surge", directoryHint: .isDirectory)
        let surgeDirectory = AppSettings.surgeDirectory(forSelectedDirectory: selected)
        XCTAssertEqual(surgeDirectory.path, "/tmp/Surge")
        XCTAssertEqual(
            AppSettings.configurationDirectory(forSurgeDirectory: surgeDirectory).path,
            "/tmp/Surge/Surge Relay"
        )

        let existingConfiguration = URL(filePath: "/tmp/Surge/Surge Relay", directoryHint: .isDirectory)
        XCTAssertEqual(
            AppSettings.surgeDirectory(forSelectedDirectory: existingConfiguration).path,
            "/tmp/Surge"
        )
    }

    func testConfigurationMigrationCopiesOverridesWithoutRemovingDestinationFiles() throws {
        let root = FileManager.default.temporaryDirectory
            .appending(path: UUID().uuidString, directoryHint: .isDirectory)
        defer { try? FileManager.default.removeItem(at: root) }
        let source = root.appending(path: "Source", directoryHint: .isDirectory)
        let destination = root.appending(path: "Destination", directoryHint: .isDirectory)
        let sourceOverride = source.appending(path: "Overrides/nested/module.cache")
        let existingOverride = destination.appending(path: "Overrides/keep.cache")
        try FileManager.default.createDirectory(
            at: sourceOverride.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try FileManager.default.createDirectory(
            at: existingOverride.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try Data("edited module".utf8).write(to: sourceOverride)
        try Data("keep me".utf8).write(to: existingOverride)

        try PersistenceStore.migrateOverrides(from: source, to: destination)

        XCTAssertEqual(
            try String(contentsOf: destination.appending(path: "Overrides/nested/module.cache"), encoding: .utf8),
            "edited module"
        )
        XCTAssertEqual(try String(contentsOf: existingOverride, encoding: .utf8), "keep me")
    }

    func testRelayModuleDecodesRegistryWithoutAdvancedOptions() throws {
        let original = RelayModule(
            name: "Legacy",
            sourceURL: "https://example.com/legacy.sgmodule",
            sourceFormat: .surge,
            outputFileName: "legacy"
        )
        let data = try JSONEncoder().encode(original)
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        object.removeValue(forKey: "scriptHubOptions")
        object.removeValue(forKey: "argumentOverrides")
        object.removeValue(forKey: "iconURL")
        object.removeValue(forKey: "exportsIndividualModuleToICloud")
        let legacyData = try JSONSerialization.data(withJSONObject: object)
        let decoded = try JSONDecoder().decode(RelayModule.self, from: legacyData)

        XCTAssertEqual(decoded.name, "Legacy")
        XCTAssertEqual(decoded.scriptHubOptions, ScriptHubOptions())
        XCTAssertTrue(decoded.argumentOverrides.isEmpty)
        XCTAssertNil(decoded.iconURL)
        XCTAssertFalse(decoded.exportsIndividualModuleToICloud)
        XCTAssertNil(decoded.sourceETag)
        XCTAssertNil(decoded.sourceContentHash)
        XCTAssertFalse(decoded.hasOverrideConflict)
    }

    func testUpdateHistoryRoundTrip() throws {
        let entry = UpdateHistoryEntry(
            moduleName: "Demo",
            outcome: .cachedAfterFailure,
            duration: 1.25,
            message: "Timeout",
            usedCache: true
        )
        let data = try JSONEncoder().encode(entry)
        let decoded = try JSONDecoder().decode(UpdateHistoryEntry.self, from: data)
        XCTAssertEqual(decoded.moduleName, "Demo")
        XCTAssertEqual(decoded.outcome, .cachedAfterFailure)
        XCTAssertTrue(decoded.usedCache)
    }

    func testSourceRevisionServiceRecognizesUnchangedContent() async throws {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [SourceRevisionURLProtocol.self]
        let session = URLSession(configuration: configuration)
        SourceRevisionURLProtocol.response = (200, ["ETag": "demo-v1"], Data("same".utf8))
        let module = RelayModule(
            name: "Demo",
            sourceURL: "https://example.com/demo.sgmodule",
            outputFileName: "Demo",
            sourceContentHash: Data("same".utf8).sha256String
        )
        let result = try await SourceRevisionService(session: session).check(module)
        guard case let .unchanged(snapshot) = result else {
            return XCTFail("Expected unchanged source")
        }
        XCTAssertEqual(snapshot.etag, "demo-v1")
    }

    func testModuleMetadataParserFindsIconWithoutScrapingCatalog() throws {
        let content = """
        #!name=Demo
        #!icon = 'https://raw.githubusercontent.com/example/icons/main/demo.png'
        [General]
        """

        XCTAssertEqual(
            try XCTUnwrap(ModuleMetadataParser.iconURL(in: content)).absoluteString,
            "https://raw.githubusercontent.com/example/icons/main/demo.png"
        )
        XCTAssertNil(ModuleMetadataParser.iconURL(in: "#!name=No Icon\n[General]"))
        XCTAssertTrue(ModuleMetadataParser.applyingDisplayName("GUI Name", to: content).hasPrefix("#!name=GUI Name\n"))
    }

    func testGitBlobHashMatchesGitHubContentSHA() {
        XCTAssertEqual(Data("hello\n".utf8).gitBlobSHA1, "ce013625030ba8dba906f756967f9e9ca394464a")
    }

    func testGitHubPublishSkipsCommitWhenRemoteHashesMatch() async throws {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [GitHubPublishURLProtocol.self]
        let session = URLSession(configuration: configuration)
        let file = PublishFile(name: "Surge-Relay.sgmodule", data: Data("same".utf8))
        GitHubPublishURLProtocol.expectedBlobSHA = file.data.gitBlobSHA1

        var settings = GitHubSettings()
        settings.owner = "owner"
        settings.repository = "relay"
        settings.branch = "main"
        settings.directory = "modules"
        settings.publicBaseURL = "https://relay.example.workers.dev"

        let report = try await GitHubClient(session: session).publish(
            files: [file],
            settings: settings,
            token: "token"
        )
        XCTAssertTrue(report.publishedFiles.isEmpty)
        XCTAssertNil(report.commitSHA)
    }

    func testSubStoreQuotedArgumentsDoNotCreateDuplicateURLKeys() {
        let content = ##"#!arguments=ability:http-client-policy,cronexp:55 23 * * *,sync:"Sub-Store Sync",timeout:900,engine:auto,produce:"# Sub-Store Produce",produce_cronexp:50 */6 * * *,sync_success_notify:true,produce_sub:"sub1,sub2",produce_col:"col1,col2",max_size:-1,cors:"https://sub-store.vercel.app,http://substore.stash,https://substore.stash,https://sub.xream.eu.org""## + "\n[Script]\nargument=\"cors={{{cors}}}\""
        let info = ModuleArgumentProcessor.info(in: content)
        XCTAssertEqual(info.definitions.count, 12)
        let values = Dictionary(uniqueKeysWithValues: info.definitions.map { ($0.key, $0.defaultValue) })
        XCTAssertNil(values["https"])
        XCTAssertEqual(values["produce_sub"], "sub1,sub2")
        XCTAssertEqual(values["produce_col"], "col1,col2")
        XCTAssertEqual(values["cors"], "https://sub-store.vercel.app,http://substore.stash,https://substore.stash,https://sub.xream.eu.org")
        XCTAssertTrue(ModuleArgumentProcessor.materialize(content, overrides: [:]).contains(values["cors"]!))
        XCTAssertTrue(ModuleArgumentProcessor.materialize(content, overrides: ["cors": "https://a.example,https://b.example"]).contains("https://a.example,https://b.example"))
    }

    func testModuleArgumentsHandleQuotedSeparatorsAndDuplicateKeys() {
        let examples: [(String, [String: String])] = [
            (#"url:"https://a.example?p=1&b=2",list:'a,b',empty:,flag:true"#, ["url": "https://a.example?p=1&b=2", "list": "a,b", "empty": "", "flag": "true"]),
            (#"text:don't,flag:true"#, ["text": "don't", "flag": "true"]),
            (#"key:first,key:second, key :third"#, ["key": "first"]),
            (#"key=first&%6Bey=second&list=a%2Cb&url=https%3A%2F%2Fa.example%3Fx%3D1"#, ["key": "first", "list": "a,b", "url": "https://a.example?x=1"]),
            (#"list="a&b"&flag=true"#, ["list": "a&b", "flag": "true"]),
            (#"text:"a\"b,c",flag:true"#, ["text": #"a\"b,c"#, "flag": "true"]),
            (#"broken:"a,b,c"#, ["broken": #""a,b,c"#])
        ]
        for (header, expected) in examples {
            let definitions = ModuleArgumentProcessor.info(in: "#!arguments=" + header).definitions
            XCTAssertEqual(Dictionary(uniqueKeysWithValues: definitions.map { ($0.key, $0.defaultValue) }), expected)
        }
    }

    func testModuleArgumentsAreMaterializedAndMetadataIsRemoved() {
        let content = """
        #!name=Demo
        #!arguments=feature:true,mode:auto
        #!arguments-desc=feature toggle\\nmode selector
        [Script]
        %feature%disabled = type=cron, cronexp="0 0 * * *", script-path=https://example.com/a.js
        mode = %mode%
        // source note
        """
        let info = ModuleArgumentProcessor.info(in: content)
        XCTAssertEqual(info.definitions.map(\.key), ["feature", "mode"])
        XCTAssertEqual(info.helpText, "feature toggle\nmode selector")

        let result = ModuleArgumentProcessor.materialize(content, overrides: ["feature": "#", "mode": "show"])
        XCTAssertFalse(result.contains("#!arguments="))
        XCTAssertFalse(result.contains("disabled ="))
        XCTAssertFalse(result.contains("source note"))
        XCTAssertTrue(result.contains("mode = show"))
    }

    func testLegacyArgumentsWithSpacingAndQuotedDefaultsAreMaterialized() {
        let content = """
        #!name=Maps
        #!arguments = CountryCode:"CN",Dispatcher:"AutoNavi"
        #!arguments-desc = CountryCode help
        [Script]
        maps = type=http-request,argument=CountryCode="{{{CountryCode}}}"&Dispatcher="{{{Dispatcher}}}",script-path=https://example.com/maps.js
        """

        let info = ModuleArgumentProcessor.info(in: content)
        XCTAssertEqual(info.definitions.map(\.key), ["CountryCode", "Dispatcher"])
        XCTAssertEqual(info.definitions.map(\.defaultValue), ["CN", "AutoNavi"])
        let result = ModuleArgumentProcessor.materialize(content, overrides: [:])
        XCTAssertFalse(result.contains("#!arguments"))
        XCTAssertFalse(result.contains("{{{"))
        XCTAssertTrue(result.contains("CountryCode=\"CN\"&Dispatcher=\"AutoNavi\""))
    }

    func testAdvancedOptionsSummaryOnlyAppearsWhenConfigured() {
        XCTAssertNil(ScriptHubOptions().configuredSummary)
        var options = ScriptHubOptions()
        options.policy = "Proxy"
        options.convertAllScripts = true
        XCTAssertEqual(options.configuredSummary, "脚本转换：全部 · 策略：Proxy")
    }

    func testCustomOverridesAreMaterializedCorrectly() async {
        let worker = ModuleProcessingWorker()
        let content = """
        #!name=Demo
        [Script]
        ScriptA = type=http-request,pattern=^https://api.com,script-path=https://api.com/s.js,argument=foo=bar
        ScriptB = type=http-response,pattern=^https://api.org,script-path=https://api.org/s.js
        
        [Rule]
        DOMAIN-SUFFIX,google.com,PROXY
        DOMAIN-KEYWORD,apple,DIRECT
        
        [MitM]
        hostname = %APPEND% google.com, apple.com
        """

        let result = await worker.materialize(
            content,
            overrides: ["ScriptA": "token=123", "ScriptB": "arg=val"],
            policyOverrides: ["PROXY": "MyProxyGroup", "DIRECT": "MyDirectGroup"],
            customRules: ["IP-CIDR,192.168.1.1/24,REJECT", "FINAL,DIRECT"],
            customMitM: ["custom1.com", "custom2.com"]
        )

        XCTAssertTrue(result.contains("!WARNING: DO NOT EDIT THIS FILE ON DISK DIRECTLY"))
        XCTAssertTrue(result.contains("!警告：请勿在磁盘上直接修改此文件"))
        XCTAssertTrue(result.contains("ScriptA = type=http-request,pattern=^https://api.com,script-path=https://api.com/s.js,argument=token=123"))
        XCTAssertTrue(result.contains("ScriptB = type=http-response,pattern=^https://api.org,script-path=https://api.org/s.js,argument=arg=val"))
        XCTAssertTrue(result.contains("DOMAIN-SUFFIX,google.com,MyProxyGroup"))
        XCTAssertTrue(result.contains("DOMAIN-KEYWORD,apple,MyDirectGroup"))
        XCTAssertTrue(result.contains("IP-CIDR,192.168.1.1/24,REJECT"))
        XCTAssertTrue(result.contains("FINAL,DIRECT"))
        XCTAssertTrue(result.contains("hostname = %APPEND% google.com, apple.com, custom1.com, custom2.com"))
    }

    func testSurgeModuleSanitizerRemovesEmptyJQAndConvertsMisplacedLoonScript() {
        let content = """
        #!name=Demo
        [Body Rewrite]
        http-response-jq ^https:\\/\\/example\\.com\\/empty\\? ''
        http-response-jq ^https:\\/\\/example\\.com\\/valid\\? '.data=[]'
        [Map Local]
        ^https:\\/\\/example\\.com\\/api url script-response-header https://example.com/scripts/clean.js
        ^https:\\/\\/example\\.com\\/blank data-type=text data="{}" status-code=200
        """

        let sanitized = SurgeModuleSanitizer.sanitize(content)

        XCTAssertFalse(sanitized.contains("example\\.com\\/empty"))
        XCTAssertTrue(sanitized.contains("http-response-jq ^https:\\/\\/example\\.com\\/valid\\? '.data=[]'"))
        XCTAssertTrue(sanitized.contains("^https:\\/\\/example\\.com\\/blank data-type=text"))
        XCTAssertTrue(sanitized.contains("[Script]"))
        XCTAssertTrue(sanitized.contains(
            "clean = type=http-response, pattern=^https:\\/\\/example\\.com\\/api, requires-body=0, script-path=https://example.com/scripts/clean.js"
        ))
        XCTAssertFalse(sanitized.contains("url script-response-header"))
        XCTAssertEqual(SurgeModuleSanitizer.sanitize(sanitized), sanitized)
    }

    func testModuleOrderingMovesItemsInListOrder() {
        XCTAssertEqual(
            ModuleOrdering.moving(["A", "B", "C"], fromOffsets: IndexSet(integer: 2), toOffset: 0),
            ["C", "A", "B"]
        )
        XCTAssertEqual(
            ModuleOrdering.moving(["A", "B", "C"], fromOffsets: IndexSet(integer: 0), toOffset: 3),
            ["B", "C", "A"]
        )
    }

    func testWebRequestParserReadsJSONBodyAndQuery() throws {
        let body = #"{"enabled":true}"#
        let request = """
        POST /api/modules/demo/enabled?source=web HTTP/1.1\r
        Host: 127.0.0.1\r
        Content-Type: application/json\r
        Content-Length: \(body.utf8.count)\r
        \r
        \(body)
        """
        let parsed = try XCTUnwrap(WebManagementServer.parseRequest(Data(request.utf8), isLoopback: true))
        XCTAssertEqual(parsed.method, "POST")
        XCTAssertEqual(parsed.path, "/api/modules/demo/enabled")
        XCTAssertEqual(parsed.query["source"], "web")
        XCTAssertEqual(String(data: parsed.body, encoding: .utf8), body)
        XCTAssertTrue(parsed.isLoopback)
    }

    func testWebRequestParserRejectsInvalidContentLength() {
        let negative = "GET /api/state HTTP/1.1\r\nContent-Length: -1\r\n\r\n"
        let oversized = "GET /api/state HTTP/1.1\r\nContent-Length: 4194305\r\n\r\n"

        XCTAssertNil(WebManagementServer.parseRequest(Data(negative.utf8), isLoopback: true))
        XCTAssertNil(WebManagementServer.parseRequest(Data(oversized.utf8), isLoopback: true))
    }

    @MainActor
    func testFailedWebSyncVerificationKeepsExistingSettings() async throws {
        let model = AppModel()
        model.deviceMode = .server
        model.settings.github.repositoryIsPrivate = true
        model.settings.github.publicBaseURL = "https://original.invalid"
        model.githubToken = "original-token"
        model.settings.githubToken = model.githubToken
        let original = model.settings.github
        let request = WebHTTPRequest(
            method: "POST", path: "/api/settings/sync/test", query: [:], headers: [:],
            body: try JSONEncoder().encode([
                "githubRepository": "test/changed", "githubToken": "draft-token",
                "githubPublicBaseURL": "invalid"
            ]), isLoopback: true
        )
        let result = await WebManagementAPI.response(for: request, model: model)
        XCTAssertEqual(result.status, 400)
        XCTAssertEqual(model.settings.github, original)
        XCTAssertEqual(model.githubToken, "original-token")
        XCTAssertEqual(model.settings.githubToken, "original-token")
    }

    @MainActor
    func testInvalidWebSettingsDoNotApplyOtherFields() async throws {
        let model = AppModel()
        model.deviceMode = .server
        model.settings.webServerEnabled = true
        model.settings.storageMode = .gitHub
        let original = model.settings.github
        let requests = [
            ("web", #"{"webServerEnabled":false,"webServerPort":0}"#),
            ("sync", #"{"storageMode":"invalid","githubRepository":"other/repo"}"#)
        ]
        for (section, body) in requests {
            let request = WebHTTPRequest(method: "PUT", path: "/api/settings/\(section)", query: [:],
                                         headers: [:], body: Data(body.utf8), isLoopback: true)
            let result = await WebManagementAPI.response(for: request, model: model)
            XCTAssertEqual(result.status, 400)
        }
        XCTAssertTrue(model.settings.webServerEnabled)
        XCTAssertEqual(model.settings.github, original)
        XCTAssertEqual(model.settings.storageMode, .gitHub)
    }

    func testAppSettingsDecodesWebManagementDefaults() throws {
        let settings = try JSONDecoder().decode(AppSettings.self, from: Data("{}".utf8))
        XCTAssertFalse(settings.webServerEnabled)
        XCTAssertEqual(settings.webServerPort, 8787)
    }

    func testPonteAddressBuildsManagementURL() throws {
        XCTAssertEqual(
            try XCTUnwrap(RelayDeviceConfiguration.managementURL(
                address: "macmini.sgponte",
                defaultPort: 8787
            )).absoluteString,
            "http://macmini.sgponte:8787/"
        )
        XCTAssertEqual(
            try XCTUnwrap(RelayDeviceConfiguration.managementURL(
                address: "http://studio.sgponte:9000",
                defaultPort: 8787
            )).absoluteString,
            "http://studio.sgponte:9000/"
        )
    }

    func testIndividualModuleKeepsNameAndDescriptionBeforeCategoryAndWarning() {
        let source = """
        # ***************************************************************************
        # !WARNING: DO NOT EDIT THIS FILE ON DISK DIRECTLY.
        #!name=Demo
        #!desc=Demo description
        #!author=@example
        [Rule]
        FINAL,DIRECT
        """
        let result = AppModel.surgeRelayCategorizedModuleContent(source)
        XCTAssertTrue(result.hasPrefix("#!name=Demo\n#!desc=Demo description\n#!category=Surge Relay\n#!author=@example\n\n# ***"))
    }

    func testMaterializePlacesWarningAfterMetadataHeaders() async {
        let worker = ModuleProcessingWorker()
        let content = """
        #!name=Script Hub
        #!desc=https://script.hub
        #!author=@example
        [General]
        skip-proxy = 127.0.0.1
        """
        let result = await worker.materialize(content, overrides: [:])
        XCTAssertTrue(
            result.hasPrefix(
                "#!name=Script Hub\n#!desc=https://script.hub\n#!author=@example\n\n# **************************************************************************\n# !WARNING:"
            )
        )
    }

    func testMergerAddsSourceTogglesAndRemovesDeviceRestrictions() throws {
        let first = RelayModule(
            id: try XCTUnwrap(UUID(uuidString: "11111111-1111-1111-1111-111111111111")),
            name: "First",
            sourceURL: "https://example.com/first.sgmodule",
            sourceFormat: .surge,
            outputFileName: "first"
        )
        let second = RelayModule(
            id: try XCTUnwrap(UUID(uuidString: "22222222-2222-2222-2222-222222222222")),
            name: "Second",
            sourceURL: "https://example.com/second.sgmodule",
            sourceFormat: .surge,
            outputFileName: "second"
        )
        let firstContent = """
        #!name=First
        #!system=iOS
        #!requirement=CORE_VERSION>=20 && SYSTEM = 'iOS'
        [General]
        test-setting = first
        [MITM]
        hostname = %INSERT% one.example.com
        [Script]
        # source comment
        ## source heading
        // another source comment
        ; legacy source comment
        first = type=cron, cronexp="0 0 * * *", script-path=https://example.com/one.js
        """
        let secondContent = """
        #!name=Second
        #!system=mac
        [General]
        test-setting = second
        [MITM]
        hostname = %APPEND% two.example.com
        [Script]
        second = type=cron, cronexp="0 1 * * *", script-path=https://example.com/two.js
        """
        let merged = try ModuleMerger.merge([(first, firstContent), (second, secondContent)], platform: .ios, engineRevision: "abcdef")
        XCTAssertTrue(merged.contains("#!name=Surge Relay (iOS 和 iPadOS)"))
        XCTAssertTrue(merged.contains("#!desc=由 Surge Relay 整合 2 个模块，iOS 和 iPadOS 专用。"))
        XCTAssertFalse(merged.contains("Script-Hub abcdef"))
        XCTAssertFalse(merged.contains("#!system="))
        XCTAssertTrue(merged.contains("#!requirement=(CORE_VERSION>=20)"))
        XCTAssertFalse(merged.contains("Relay_First"))
        XCTAssertTrue(merged.contains("first = type=cron"))
        XCTAssertFalse(merged.contains("source comment"))
        XCTAssertFalse(merged.contains("source heading"))
        XCTAssertFalse(merged.contains("# --- [Relay_"))
        XCTAssertFalse(merged.contains("# 此文件由"))
        XCTAssertTrue(merged.contains("hostname = %INSERT% one.example.com, two.example.com"))
        let mitm = try XCTUnwrap(merged.range(of: "[MITM]")?.upperBound)
        let script = try XCTUnwrap(merged.range(of: "[Script]")?.lowerBound)
        XCTAssertFalse(merged[mitm..<script].contains("# --- [Relay_"))
        XCTAssertTrue(merged.contains("test-setting = first"))
        XCTAssertFalse(merged.contains("test-setting = second"))
        XCTAssertLessThan(
            try XCTUnwrap(merged.range(of: "first = type=cron")?.lowerBound),
            try XCTUnwrap(merged.range(of: "second = type=cron")?.lowerBound)
        )
    }

    func testCombinedExportPreservesEveryOtherModuleFile() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appending(path: UUID().uuidString, directoryHint: .isDirectory)
        defer { try? FileManager.default.removeItem(at: directory) }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        let personalModule = directory.appending(path: "Personal.sgmodule")
        let personalContent = "#!name=Personal\n[Rule]\nFINAL,DIRECT\n"
        try Data(personalContent.utf8).write(to: personalModule)

        let store = ModuleFileStore()
        let combined = "#!name=Surge Relay\n#!author=Surge Relay\n#!category=Surge Relay\n[Rule]\nFINAL,DIRECT\n"
        let firstWrite = try await store.exportCombined(
            combined,
            toDirectory: directory.path,
            fileName: "Surge-Relay.sgmodule"
        )
        let repeatedWrite = try await store.exportCombined(
            combined,
            toDirectory: directory.path,
            fileName: "Surge-Relay.sgmodule"
        )

        XCTAssertTrue(firstWrite)
        XCTAssertFalse(repeatedWrite)
        XCTAssertEqual(try String(contentsOf: personalModule, encoding: .utf8), personalContent)
        XCTAssertTrue(FileManager.default.fileExists(atPath: directory.appending(path: "Surge-Relay.sgmodule").path))
    }

    func testCombinedExportAndRemovalRefuseUnmanagedSameNameFile() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appending(path: UUID().uuidString, directoryHint: .isDirectory)
        defer { try? FileManager.default.removeItem(at: directory) }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        let destination = directory.appending(path: "Surge-Relay.sgmodule")
        let personalContent = "#!name=Personal Relay\n[Rule]\nFINAL,DIRECT\n"
        try Data(personalContent.utf8).write(to: destination)

        let store = ModuleFileStore()
        let combined = "#!name=Surge Relay\n#!author=Surge Relay\n#!category=Surge Relay\n[Rule]\nFINAL,REJECT\n"
        do {
            try await store.exportCombined(
                combined,
                toDirectory: directory.path,
                fileName: destination.lastPathComponent
            )
            XCTFail("不应覆盖不属于 Surge Relay 的同名文件")
        } catch {
            XCTAssertEqual(try String(contentsOf: destination, encoding: .utf8), personalContent)
        }

        try await store.removeExportedCombined(
            fromDirectory: directory.path,
            fileName: destination.lastPathComponent
        )
        XCTAssertEqual(try String(contentsOf: destination, encoding: .utf8), personalContent)
    }

    func testSearchQueryCleaning() {
        XCTAssertEqual(AppModel.cleanSearchQuery("拼多多去广告 (ZenmoFeiShi)"), "拼多多")
        XCTAssertEqual(AppModel.cleanSearchQuery("微博（去广告版）"), "微博")
        XCTAssertEqual(AppModel.cleanSearchQuery("YouTube净化"), "YouTube")
        XCTAssertEqual(AppModel.cleanSearchQuery("WeChat (Clean)"), "WeChat")
        XCTAssertEqual(AppModel.cleanSearchQuery("抖音 净化版"), "抖音 版")
    }

    @MainActor
    func testCrispIconRendererProducesExactPixelDimensions() throws {
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        let srcContext = try XCTUnwrap(CGContext(
            data: nil,
            width: 1024,
            height: 1024,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        srcContext.setFillColor(CGColor(srgbRed: 0.2, green: 0.5, blue: 0.9, alpha: 1))
        srcContext.fill(CGRect(x: 0, y: 0, width: 1024, height: 1024))
        let source = try XCTUnwrap(srcContext.makeImage())

        let rendered2x = try XCTUnwrap(CrispIconRenderer.renderedCGImage(
            from: source,
            cacheKey: "test-icon",
            size: 28,
            scale: 2,
            isDarkMode: false,
            contentMode: .fill,
            cornerRadius: 28 * ModuleIconView.cornerRadiusRatio,
            backgroundAlpha: 0.35,
            borderAlpha: 0.45
        ))
        XCTAssertEqual(rendered2x.width, 56)
        XCTAssertEqual(rendered2x.height, 56)

        let dimmed = try XCTUnwrap(CrispIconRenderer.renderedCGImage(
            from: source,
            cacheKey: "test-icon-dimmed",
            size: 48,
            scale: 2,
            isDarkMode: true,
            contentMode: .fill,
            cornerRadius: 11,
            dimAlpha: 0.32
        ))
        XCTAssertEqual(dimmed.width, 96)
        XCTAssertEqual(dimmed.height, 96)

        // Verify white icon edge stays bright (>= 235/255) rather than drawing a dark black border ring.
        let whiteCtx = try XCTUnwrap(CGContext(
            data: nil,
            width: 128,
            height: 128,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        whiteCtx.setFillColor(CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1))
        whiteCtx.fill(CGRect(x: 0, y: 0, width: 128, height: 128))
        let whiteSource = try XCTUnwrap(whiteCtx.makeImage())
        let whiteRendered = try XCTUnwrap(CrispIconRenderer.renderedCGImage(
            from: whiteSource,
            cacheKey: "test-white-border",
            size: 28,
            scale: 2,
            isDarkMode: false,
            contentMode: .fill,
            cornerRadius: 28 * ModuleIconView.cornerRadiusRatio,
            backgroundAlpha: 0.35,
            borderAlpha: 0.45
        ))
        let edgeBitmap = NSBitmapImageRep(cgImage: whiteRendered)
        let topEdgeColor = try XCTUnwrap(edgeBitmap.colorAt(x: 28, y: 0)?.usingColorSpace(.sRGB))
        XCTAssertGreaterThan(topEdgeColor.redComponent, 0.90)
        XCTAssertGreaterThan(topEdgeColor.greenComponent, 0.90)
        XCTAssertGreaterThan(topEdgeColor.blueComponent, 0.90)
    }
}

private final class SourceRevisionURLProtocol: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var response: (status: Int, headers: [String: String], data: Data) = (200, [:], Data())

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        let responseValue = Self.response
        let response = HTTPURLResponse(
            url: request.url!,
            statusCode: responseValue.status,
            httpVersion: "HTTP/1.1",
            headerFields: responseValue.headers
        )!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: responseValue.data)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

private final class GitHubPublishURLProtocol: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var expectedBlobSHA = ""
    nonisolated(unsafe) static let expectedManifestSHA = Data(
        #"{"paths":["Surge-Relay.sgmodule"],"version":1}"#.utf8
    ).gitBlobSHA1

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        let path = request.url?.path ?? ""
        let body: Data
        let status: Int
        if path == "/repos/owner/relay" {
            body = Data(#"{"private":true}"#.utf8)
            status = 200
        } else if path == "/repos/owner/relay/git/ref/heads/main" {
            body = Data(#"{"object":{"sha":"head"}}"#.utf8)
            status = 200
        } else if path == "/repos/owner/relay/git/commits/head" {
            body = Data(#"{"sha":"head","tree":{"sha":"tree"}}"#.utf8)
            status = 200
        } else if path == "/repos/owner/relay/git/trees/tree" {
            body = Data("{\"tree\":[{\"path\":\"modules/Surge-Relay.sgmodule\",\"type\":\"blob\",\"sha\":\"\(Self.expectedBlobSHA)\"},{\"path\":\"modules/.surge-relay-manifest.json\",\"type\":\"blob\",\"sha\":\"\(Self.expectedManifestSHA)\"}]}".utf8)
            status = 200
        } else if path == "/repos/owner/relay/git/blobs/\(Self.expectedManifestSHA)" {
            let manifest = Data(#"{"paths":["Surge-Relay.sgmodule"],"version":1}"#.utf8)
                .base64EncodedString()
            body = Data("{\"content\":\"\(manifest)\",\"encoding\":\"base64\"}".utf8)
            status = 200
        } else {
            body = Data(#"{"message":"unexpected request"}"#.utf8)
            status = 500
        }
        let response = HTTPURLResponse(
            url: request.url!,
            statusCode: status,
            httpVersion: "HTTP/1.1",
            headerFields: ["Content-Type": "application/json"]
        )!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: body)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

private final class ScriptHubFixtureURLProtocol: URLProtocol, @unchecked Sendable {
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        let url = request.url!
        let suffix = url.lastPathComponent.contains(".beta.") ? ".beta" : ""
        let body = url.pathExtension == "sgmodule"
            ? "[Script]\nscript.hub = script-path=https://raw.githubusercontent.com/org/repo/main/Rewrite-Parser\(suffix).js\nconverter = script-path=https://raw.githubusercontent.com/org/repo/main/script-converter\(suffix).js"
            : "// \(url.lastPathComponent)"
        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(body.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}
