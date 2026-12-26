import Foundation
import Testing
@testable import SurgeRelay

struct AirportSubscriptionParserTests {
    @Test func extractsOnlyProxySectionFromFullProfile() throws {
        let profile = """
        [General]
        loglevel = warning
        [Proxy]
        Hong Kong = trojan, example.com, 443, password=secret
        Japan = ss, example.net, 443, encrypt-method=aes-128-gcm, password=secret
        [Proxy Group]
        Select = select, Hong Kong, Japan
        """

        let entries = try AirportSubscriptionParser.proxyEntries(from: Data(profile.utf8))

        #expect(entries.map(\.originalName) == ["Hong Kong", "Japan"])
        #expect(entries[0].definition.hasPrefix("trojan,"))
    }

    @Test func decodesBase64PolicyList() throws {
        let list = "Node A = socks5, 127.0.0.1, 1080\nNode B = http, 127.0.0.1, 8080"
        let encoded = Data(list.utf8).base64EncodedString()

        let entries = try AirportSubscriptionParser.proxyEntries(from: Data(encoded.utf8))

        #expect(entries.map(\.originalName) == ["Node A", "Node B"])
    }

    @Test func decodesAnyTLSSubscriptionWithMissingPaddingAndWhitespace() throws {
        let uri = "anytls://secret@example.com:443?sni=tls.example.com&insecure=1#香港%2001"
        let encoded = Data(uri.utf8).base64EncodedString().replacingOccurrences(of: "=", with: "")
        let wrapped = "\u{FEFF}  " + encoded.prefix(20) + "\r\n" + encoded.dropFirst(20) + "\n"
        let entries = try AirportSubscriptionParser.proxyEntries(from: Data(wrapped.utf8))
        #expect(entries.count == 1)
        #expect(entries[0].originalName == "香港 01")
        #expect(entries[0].definition == "anytls, \"example.com\", 443, password=\"secret\", sni=\"tls.example.com\", skip-cert-verify=true")
    }

    @Test func decodesURLSafeAndNestedBase64WithoutEqualsInDecodedText() throws {
        let uri = "anytls://secret@example.com:443#节点😀"
        let inner = Data(uri.utf8).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
        for text in [inner, Data(inner.utf8).base64EncodedString()] {
            let entries = try AirportSubscriptionParser.proxyEntries(from: Data(text.utf8))
            #expect(entries.count == 1)
            #expect(entries[0].originalName == "节点😀")
        }
    }

    @Test func parsesPlainTrojanIPv6AndEscapesDecodedCredentials() throws {
        let uri = "trojan://a%2Cb%22c%5Cd@[2001:db8::1]:443?insecure=0#Node%2C%3D%0AName"
        let entries = try AirportSubscriptionParser.proxyEntries(from: Data(uri.utf8))
        #expect(entries[0].definition.contains(#"password="a,b\"c\\d""#))
        #expect(entries[0].definition.contains("skip-cert-verify=false"))
        #expect(entries[0].originalName == "Node，＝ Name")
    }

    @Test func rejectsUnsupportedMalformedAndNonProxyContent() {
        for text in [
            "vless://secret@example.com:443?security=tls#Node",
            "anytls://secret@example.com:0#Node",
            "anytls://example.com:443#Node",
            "anytls://secret@example.com:443?insecure=maybe",
            "trojan://secret@example.com:443?type=grpc",
            "anytls://secret%0Ainjected@example.com:443",
            "<!DOCTYPE html><html>error=invalid token</html>",
            "[General]\nloglevel = warning",
        ] {
            #expect(throws: (any Error).self) {
                try AirportSubscriptionParser.proxyEntries(from: Data(text.utf8))
            }
        }
    }

    @Test func filtersEnglishMetadataWithChineseAliases() {
        let pattern = #"^((?!(流量|重置|到期)).)*$"#

        #expect(!AirportSubscriptionParser.name("Traffic: 304 GB", matchesRegex: pattern))
        #expect(!AirportSubscriptionParser.name("Expire: 2027-02-26", matchesRegex: pattern))
        #expect(!AirportSubscriptionParser.name("Reset in 3 days", matchesRegex: pattern))
        #expect(AirportSubscriptionParser.name("🇭🇰 香港实验性 IPEL", matchesRegex: pattern))
    }

    @Test func identifiesOnlyBuiltInDirectEntry() {
        #expect(AirportSubscriptionParser.isBuiltInDirect(
            AirportProxyEntry(originalName: "DIRECT", definition: "direct")
        ))
        #expect(!AirportSubscriptionParser.isBuiltInDirect(
            AirportProxyEntry(originalName: "Direct Server", definition: "socks5, 127.0.0.1, 1080")
        ))
    }

    @Test func appliesAirportNodeNameTemplate() {
        let renamed = AirportSubscriptionParser.renamedNode(
            "香港 01",
            airportName: "FlowerCloud",
            template: "{airport} - {name}"
        )

        #expect(renamed == "FlowerCloud - 香港 01")
        #expect(AirportSubscriptionParser.renamedNode(
            "香港 01",
            airportName: "FlowerCloud",
            template: ""
        ) == "香港 01")
    }

    @Test func optimizesCommonAirportNodeNames() {
        let optimization = AirportNodeNameOptimization()

        #expect(AirportSubscriptionParser.optimizedNodeName(
            "🇭🇰 香港实验性 IEPL 专线 1",
            using: optimization
        ) == "香港实验性 1")
        #expect(AirportSubscriptionParser.optimizedNodeName(
            "🇯🇵 日本 IPEL 8",
            using: optimization
        ) == "日本 8")
    }

    @Test func keepsNumbersAndHonorsCustomRemovalTerms() {
        let optimization = AirportNodeNameOptimization(
            removesEmoji: false,
            removalTerms: "高级, standard"
        )

        #expect(AirportSubscriptionParser.optimizedNodeName(
            "🇺🇸 美国高级 STANDARD 12",
            using: optimization
        ) == "🇺🇸 美国 12")
    }

    @Test func disabledOptimizationPreservesOriginalName() {
        let original = "🇭🇰 香港 IEPL 专线 1"
        let optimization = AirportNodeNameOptimization(isEnabled: false)

        #expect(AirportSubscriptionParser.optimizedNodeName(original, using: optimization) == original)
    }

    @Test func smartCleanupRemovesRepeatedRegionsAndPreservesRates() {
        let examples = [
            ("香港 01 | 1x HK", "香港 01 | 1x"),
            ("香港家宽 02｜2x HK", "香港家宽 02｜2x"),
            ("台湾 03 | 3x TW", "台湾 03 | 3x"),
            ("美国-纽约 01 ｜ 5x US", "美国-纽约 01 ｜ 5x"),
            ("日本 01 | 0.5x JP", "日本 01 | 0.5x"),
            ("新加坡 02 | 2× SG", "新加坡 02 | 2×"),
            ("香港 01｜1x/2x/3x/5x", "香港 01｜1x/2x/3x/5x"),
            ("香港 01 | HK | 2x", "香港 01 | HK | 2x"),
            ("Hong Kong 01 | 1X hk", "Hong Kong 01 | 1X"),
            ("HK 01 | 1x HK", "HK 01 | 1x"),
            ("印度尼西亚 01 | 2倍 ID", "印度尼西亚 01 | 2倍"),
            ("日本 01 | JP", "日本 01")
        ]
        let optimization = AirportNodeNameOptimization(removalTerms: "", smartCleanup: true)
        for (input, expected) in examples {
            #expect(AirportSubscriptionParser.optimizedNodeName(input, using: optimization) == expected)
        }
    }

    @Test func smartCleanupCoversCompleteNodeList() throws {
        struct Example: Decodable { let input: String; let expected: String }
        let url = URL(filePath: #filePath).deletingLastPathComponent()
            .appending(path: "Fixtures/airport-node-names.json")
        let examples = try JSONDecoder().decode([Example].self, from: Data(contentsOf: url))
        #expect(examples.count == 324)
        #expect(examples.filter { $0.input != $0.expected }.count == 97)
        let optimization = AirportNodeNameOptimization(removalTerms: "", smartCleanup: true)
        for example in examples {
            #expect(AirportSubscriptionParser.optimizedNodeName(example.input, using: optimization) == example.expected)
        }
    }

    @Test func smartCleanupCoversSystemRegionsAndLocalizedNames() {
        let optimization = AirportNodeNameOptimization(removalTerms: "", smartCleanup: true)
        for region in Locale.Region.isoRegions where region.identifier.count == 2 {
            for identifier in ["zh_Hans", "zh_Hant", "zh_Hant_HK", "en"] {
                guard let name = Locale(identifier: identifier).localizedString(forRegionCode: region.identifier),
                      name != region.identifier else { continue }
                let original = "\(name) 02丨0.5x \(region.identifier)"
                #expect(AirportSubscriptionParser.optimizedNodeName(original, using: optimization) == "\(name) 02丨0.5x")
            }
        }
    }

    @Test func smartCleanupPreservesMeaningfulAndAmbiguousContent() {
        let examples = [
            "香港家宽 01 IPLC 10Gbps", "香港 1x 专线 01", "香港 01 | US",
            "印度尼西亚 01 | IN", "香港日本 01 | JP", "节点 01 | HK", "1x", "HK",
            "LINK 01 | IN", "香港 X1 Pro 01", "巴西丨1x CR", "南非丨1x KE",
            "刚果（金）丨1x CG", "多米尼克丨1x DO", "未知地区丨1x ZZ"
        ]
        let optimization = AirportNodeNameOptimization(removalTerms: "", smartCleanup: true)
        for name in examples {
            #expect(AirportSubscriptionParser.optimizedNodeName(name, using: optimization) == name)
        }
        let original = "香港 01 | 2x HK"
        #expect(AirportSubscriptionParser.optimizedNodeName(original, using: .init()) == original)
        #expect(AirportSubscriptionParser.optimizedNodeName(
            original, using: .init(isEnabled: false, smartCleanup: true)
        ) == original)
    }

    @Test func smartCleanupPersistsAndDefaultsOffForOlderSettings() throws {
        let oldSettings = Data(#"{"isEnabled":true,"removesEmoji":false,"removalTerms":"IEPL"}"#.utf8)
        let decoded = try JSONDecoder().decode(AirportNodeNameOptimization.self, from: oldSettings)
        #expect(!decoded.smartCleanup)
        #expect(!decoded.removesEmoji)
        #expect(decoded.removalTerms == "IEPL")
        let enabled = AirportNodeNameOptimization(smartCleanup: true)
        let restored = try JSONDecoder().decode(AirportNodeNameOptimization.self, from: JSONEncoder().encode(enabled))
        #expect(restored == enabled)
    }

    @Test func smartCleanupKeepsDistinctRatesAndAppliesBeforeTemplate() {
        var subscription = AirportSubscription(name: "Example")
        subscription.nodeNameOptimization.smartCleanup = true
        subscription.nodeNameTemplate = "{airport} - {name}"
        let entries = [
            AirportProxyEntry(originalName: "香港 01 | 1x HK", definition: "ss, a.example, 443"),
            AirportProxyEntry(originalName: "香港 01 | 2x HK", definition: "ss, b.example, 443")
        ]
        var usedNames = Set<String>()
        let result = AirportSubscriptionParser.process(entries, for: subscription, reserving: &usedNames)
        #expect(usedNames == ["example - 香港 01 | 1x", "example - 香港 01 | 2x"])
        #expect(result.included.count == 2)
    }

    @Test func makesOptimizedDuplicateNamesUnique() {
        var usedNames = Set<String>()

        #expect(AirportSubscriptionParser.uniqueNodeName("香港", reserving: &usedNames) == "香港")
        #expect(AirportSubscriptionParser.uniqueNodeName("香港", reserving: &usedNames) == "香港 2")
        #expect(AirportSubscriptionParser.uniqueNodeName("香港 2", reserving: &usedNames) == "香港 2 2")
    }

    @Test func olderSavedAirportsReceiveSafeOptimizationDefaults() throws {
        let data = Data(#"{"name":"Example","sourceURL":"https://example.com/sub"}"#.utf8)

        let subscription = try JSONDecoder().decode(AirportSubscription.self, from: data)

        #expect(subscription.nodeNameOptimization.isEnabled)
        #expect(subscription.nodeNameOptimization.removesEmoji)
        #expect(subscription.nodeNameOptimization.removalTerms == "IEPL, IPEL, 专线")
        #expect(subscription.nodeProcessing.filtersMetadataNodes)
        #expect(subscription.nodeProcessing.sortOrder == .original)
        #expect(subscription.nodeProcessing.udpRelay == .inherit)
    }

    @Test func appliesStructuredIncludeExcludeAndMetadataFilters() {
        var subscription = AirportSubscription(name: "Example")
        subscription.nodeNameOptimization.isEnabled = false
        subscription.nodeProcessing.includeKeywords = ["香港", "日本"]
        subscription.nodeProcessing.excludeKeywords = ["日本"]
        let entries = [
            AirportProxyEntry(originalName: "Traffic: 20 GB", definition: "ss, info.example, 443"),
            AirportProxyEntry(originalName: "香港 1", definition: "ss, hk.example, 443"),
            AirportProxyEntry(originalName: "日本 1", definition: "ss, jp.example, 443"),
            AirportProxyEntry(originalName: "美国 1", definition: "ss, us.example, 443"),
        ]
        var usedNames = Set<String>()

        let result = AirportSubscriptionParser.process(entries, for: subscription, reserving: &usedNames)

        #expect(result.included.map(\.name) == ["香港 1"])
        #expect(result.records.first { $0.originalName.hasPrefix("Traffic") }?.status == "订阅信息")
        #expect(result.records.first { $0.originalName.hasPrefix("日本") }?.status == "命中排除规则")
        #expect(result.records.first { $0.originalName.hasPrefix("美国") }?.status == "不符合保留规则")
    }

    @Test func sortsByKeywordPriorityAndKeepsUnmatchedNodesStable() {
        var subscription = AirportSubscription(name: "Example")
        subscription.nodeNameOptimization.isEnabled = false
        subscription.nodeProcessing.sortOrder = .keywordPriority
        subscription.nodeProcessing.sortPriorityKeywords = ["日本", "香港"]
        let entries = [
            AirportProxyEntry(originalName: "美国 1", definition: "ss, us.example, 443"),
            AirportProxyEntry(originalName: "香港 1", definition: "ss, hk.example, 443"),
            AirportProxyEntry(originalName: "日本 1", definition: "ss, jp.example, 443"),
            AirportProxyEntry(originalName: "美国 2", definition: "ss, us2.example, 443"),
        ]
        var usedNames = Set<String>()

        let result = AirportSubscriptionParser.process(entries, for: subscription, reserving: &usedNames)

        #expect(result.included.map(\.name) == ["日本 1", "香港 1", "美国 1", "美国 2"])
    }

    @Test func appliesCompatibleProxyPropertyOverridesWithoutBreakingQuotedValues() {
        var subscription = AirportSubscription(name: "Example")
        subscription.nodeNameOptimization.isEnabled = false
        subscription.nodeProcessing.udpRelay = .enabled
        subscription.nodeProcessing.tcpFastOpen = .enabled
        subscription.nodeProcessing.skipCertificateVerification = .enabled
        let entries = [
            AirportProxyEntry(
                originalName: "SS",
                definition: "ss, server.example, 443, password=\"a,b\", udp-relay=false, fast-open=false"
            ),
            AirportProxyEntry(
                originalName: "Trojan",
                definition: "trojan, server.example, 443, password=secret, skip-cert-verify=false"
            ),
        ]
        var usedNames = Set<String>()

        let result = AirportSubscriptionParser.process(entries, for: subscription, reserving: &usedNames)

        #expect(result.included[0].definition.contains("password=\"a,b\""))
        #expect(result.included[0].definition.contains("udp-relay=true"))
        #expect(result.included[0].definition.contains("tfo=true"))
        #expect(!result.included[0].definition.contains("skip-cert-verify"))
        #expect(result.included[1].definition.contains("skip-cert-verify=true"))
    }
}

struct AirportSubscriptionDirectRulesTests {
    private func subscription(_ url: String) -> AirportSubscription {
        subscription("Airport", url)
    }

    private func subscription(_ name: String, _ url: String) -> AirportSubscription {
        AirportSubscription(name: name, sourceURL: url)
    }

    @Test func extractsUniqueHostsWithoutTokensAndKeepsDisabledSubscriptions() {
        var disabled = subscription("https://Sub.Example.com:8443/path?token=private")
        disabled.isEnabled = false
        let rules = AirportSubscriptionDirectRules.rules(for: [
            disabled, subscription("https://sub.example.com/another"),
            subscription("https://192.0.2.5/sub"), subscription("https://[2001:db8::5]/sub"),
        ])
        #expect(rules == ["DOMAIN-SUFFIX,sub.example.com,DIRECT", "IP-CIDR,192.0.2.5/32,DIRECT,no-resolve", "IP-CIDR6,2001:db8::5/128,DIRECT,no-resolve"])
        #expect(!rules.joined().contains("private"))
    }

    @Test func includesEveryProxyServerHostAlongsideSubscriptionHosts() {
        let entries = [
            AirportProxyEntry(originalName: "HK", definition: "ss, hk.flowercloud.net, 443, password=secret"),
            AirportProxyEntry(originalName: "API", definition: "anytls, \"api-flowercloud.com\", 443, password=secret"),
            AirportProxyEntry(originalName: "IP", definition: "trojan, 192.0.2.8, 443, password=secret"),
            AirportProxyEntry(originalName: "DIRECT", definition: "direct"),
        ]
        let rules = AirportSubscriptionDirectRules.rules(
            for: [subscription("https://api-huacloud.dev/sub")],
            proxyEntries: entries
        )
        #expect(rules == [
            "DOMAIN-SUFFIX,api-flowercloud.com,DIRECT",
            "DOMAIN-SUFFIX,api-huacloud.dev,DIRECT",
            "DOMAIN-SUFFIX,hk.flowercloud.net,DIRECT",
            "IP-CIDR,192.0.2.8/32,DIRECT,no-resolve",
        ])
    }

    @Test func coversFlowerCloudAndImmTelecomSubscriptionAndNodeDomains() {
        let subscriptions = [
            subscription("FlowerCloud", "https://api-flowercloud.com/sub"),
            subscription("ImmTelecom", "https://api-huacloud.dev/sub"),
        ]
        let entries = [
            AirportProxyEntry(originalName: "Flower", definition: "ss, flowercloud.net, 443"),
            AirportProxyEntry(originalName: "Hua", definition: "trojan, api-huacloud.com, 443"),
            AirportProxyEntry(originalName: "CDN", definition: "anytls, xmancdn.com, 443"),
            AirportProxyEntry(originalName: "Agent", definition: "https, aws-agent.com, 443"),
            AirportProxyEntry(originalName: "Imm 1", definition: "socks5, pz970qdiyh.sbs, 443"),
            AirportProxyEntry(originalName: "Imm 2", definition: "hysteria2, fau7rbjl64.sbs, 443"),
        ]

        #expect(Set(AirportSubscriptionDirectRules.rules(
            for: subscriptions,
            proxyEntries: entries
        )) == Set([
            "DOMAIN-SUFFIX,flowercloud.net,DIRECT",
            "DOMAIN-SUFFIX,api-flowercloud.com,DIRECT",
            "DOMAIN-SUFFIX,api-huacloud.com,DIRECT",
            "DOMAIN-SUFFIX,api-huacloud.dev,DIRECT",
            "DOMAIN-SUFFIX,xmancdn.com,DIRECT",
            "DOMAIN-SUFFIX,aws-agent.com,DIRECT",
            "DOMAIN-SUFFIX,pz970qdiyh.sbs,DIRECT",
            "DOMAIN-SUFFIX,fau7rbjl64.sbs,DIRECT",
        ]))
    }

    @Test func replacesLegacyAirportGroupsAndDeduplicatesWithoutTouchingOtherRules() throws {
        let source = """
        [Proxy]
        Node = direct
        [Rule]
        # 直连策略 FlowerCloud
        DOMAIN-SUFFIX,flowercloud.net,DIRECT
        DOMAIN-SUFFIX,api-flowercloud.com,DIRECT
        DOMAIN-SUFFIX,aws-agent.com,DIRECT
        # 直连策略 ImmTelecom
        DOMAIN-SUFFIX,pz970qdiyh.sbs,DIRECT
        DOMAIN-SUFFIX,fau7rbjl64.sbs,DIRECT
        # Other rules
        DOMAIN,sub.example.com,DIRECT
        DOMAIN,sub.example.com,DIRECT
        DOMAIN-SUFFIX,stun.playstation.net,DIRECT
        DOMAIN-SUFFIX,myhome,DEVICE:MACMINI
        FINAL,Proxy
        [Host]
        localhost = 127.0.0.1
        """
        let subscriptions = [subscription("FlowerCloud", "https://new.example.com/sub"), subscription("ImmTelecom", "https://sub.example.com/sub")]
        let updated = try AirportSubscriptionDirectRules.updating(source, subscriptions: subscriptions)
        #expect(updated.contains("[Rule]\n# >>> Surge Relay 机场订阅直连\n"))
        #expect(!updated.contains("flowercloud.net"))
        #expect(!updated.contains("pz970qdiyh.sbs"))
        #expect(!updated.contains("# 直连策略"))
        #expect(updated.components(separatedBy: "sub.example.com,DIRECT").count == 2)
        #expect(updated.contains("DOMAIN-SUFFIX,stun.playstation.net,DIRECT\nDOMAIN-SUFFIX,myhome,DEVICE:MACMINI\nFINAL,Proxy\n[Host]\nlocalhost = 127.0.0.1"))
        #expect(try AirportSubscriptionDirectRules.updating(updated, subscriptions: subscriptions) == updated)
    }

    @Test func updatesChangedURLsAndRemovesDeletedSubscriptionRules() throws {
        let original = "[Rule]\r\nFINAL,Proxy\r\n"
        let first = try AirportSubscriptionDirectRules.updating(original, subscriptions: [subscription("https://old.example/sub")])
        let next = try AirportSubscriptionDirectRules.updating(first, subscriptions: [subscription("https://new.example/sub")])
        #expect(!next.contains("old.example"))
        #expect(next.contains("DOMAIN-SUFFIX,new.example,DIRECT\r\n"))
        #expect(try AirportSubscriptionDirectRules.updating(next, subscriptions: []) == original)
    }

    @Test func insertsMissingRuleSectionAndMovesManagedRulesAboveFinal() throws {
        let subscription = subscription("https://example.com/sub")
        let missing = try AirportSubscriptionDirectRules.updating("[General]\nloglevel = warning\n", subscriptions: [subscription])
        #expect(missing.contains("[Rule]\n# >>> Surge Relay 机场订阅直连"))
        let misplaced = "[Rule]\nFINAL,Proxy\n" + AirportSubscriptionDirectRules.block(for: [subscription]) + "\n"
        let updated = try AirportSubscriptionDirectRules.updating(misplaced, subscriptions: [subscription])
        #expect(updated.range(of: "DOMAIN-SUFFIX,example.com,DIRECT")!.lowerBound < updated.range(of: "FINAL")!.lowerBound)
    }

    @Test func refusesBrokenOrCrossSectionMarkers() {
        for source in [
            "[Rule]\n# >>> Surge Relay 机场订阅直连\nFINAL,Proxy",
            "[Rule]\n# >>> Surge Relay 机场订阅直连\n[Host]\n# <<< Surge Relay 机场订阅直连",
            "[Rule]\n# <<< Surge Relay 机场订阅直连\n# >>> Surge Relay 机场订阅直连",
        ] {
            #expect(throws: (any Error).self) {
                try AirportSubscriptionDirectRules.updating(source, subscriptions: [subscription("https://example.com")])
            }
        }
    }
}

struct AirportPolicyFileStoreTests {
    @Test func producesReadableLocalNames() {
        let subscription = AirportSubscription(
            id: UUID(uuidString: "AAAAAAAA-AAAA-4AAA-8AAA-AAAAAAAAAAAA")!,
            name: "Flower/Cloud"
        )
        #expect(AirportPolicyFileStore.fileNames(for: [subscription])[subscription.id] == "Flower-Cloud.proxies")
    }

    @Test func localWriterCleansOnlyOwnedObsoletePolicyFiles() throws {
        let directory = FileManager.default.temporaryDirectory
            .appending(path: UUID().uuidString, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let profile = directory.appending(path: "Gateway.conf")
        try Data().write(to: profile)
        try Data("# Generated by Surge Relay; subscription-id=old\n".utf8)
            .write(to: directory.appending(path: "Old.proxies.txt"))
        try Data("user content\n".utf8).write(to: directory.appending(path: "User.proxies"))

        try AirportPolicyFileStore.write(
            files: ["FlowerCloud.proxies": "# Generated by Surge Relay; subscription-id=new\nNode = direct\n"],
            beside: profile
        )

        #expect(FileManager.default.fileExists(atPath: directory.appending(path: "FlowerCloud.proxies").path))
        #expect(!FileManager.default.fileExists(atPath: directory.appending(path: "Old.proxies.txt").path))
        #expect(FileManager.default.fileExists(atPath: directory.appending(path: "User.proxies").path))
    }
}

struct AirportSubscriptionDownloadTests {
    @Test func usesSurge3500AsDefaultUserAgent() {
        let url = URL(string: "https://example.com/sub")!
        let request = AirportSubscriptionDownload.makeRequest(url: url)

        #expect(AirportSubscriptionDownload.defaultUserAgent == "Surge/3500")
        #expect(request.value(forHTTPHeaderField: "User-Agent") == "Surge/3500")
        #expect(request.value(forHTTPHeaderField: "Cache-Control") == "no-cache, no-store")
        #expect(request.value(forHTTPHeaderField: "Pragma") == "no-cache")
    }
}

struct AirportSubscriptionHostRulesTests {
    @Test func extractsHostMappingsAndEncryptedDNSFromSurgeProfile() {
        let profile = """
        [General]
        dns-server = 223.5.5.5, 119.29.29.29
        encrypted-dns-server = https://zone.rlose.com:39933/api-query/r32q37lg4x6qi4, https://radar.rlose.com/api-query/r32q37lg4x6qi4

        [Proxy]
        香港 01 = anytls, fz9ra.911-gt3-rs.com, 5673, password=secret, sni=docs-1.dirvt.com
        香港 02 = anytls, static.example.com, 5673, password=secret
        香港 03 = anytls, custom.example.com, 5673, password=secret

        [Host]
        fz9ra.911-gt3-rs.com = r32q37lg4x6qi4.if5lu.dirvt.com
        static.example.com = 1.2.3.4
        custom.example.com = alias.example.com, server:https://dns.example/dns-query
        ip6-localhost = ::1
        doh.pub = server:119.29.29.29
        taobao.com = server:223.6.6.6
        *.taobao.com = server:223.6.6.6
        *.qq.com = server:119.28.28.28
        router.asus.com = server:system
        *.lan = server:system
        """

        let mappings = AirportSubscriptionParser.hostMappings(from: Data(profile.utf8))
        #expect(mappings.count == 3)

        let lines = AirportSubscriptionHostRules.formattedLines(for: mappings)
        #expect(lines == [
            "fz9ra.911-gt3-rs.com = r32q37lg4x6qi4.if5lu.dirvt.com, server:https://zone.rlose.com:39933/api-query/r32q37lg4x6qi4, https://radar.rlose.com/api-query/r32q37lg4x6qi4",
            "static.example.com = 1.2.3.4",
            "custom.example.com = alias.example.com, server:https://dns.example/dns-query",
        ])
    }

    @Test func excludesGenericTemplateHostEntriesWhenSubscriptionHasNoMatchingHost() {
        let flowerCloudLikeProfile = """
        [General]
        dns-server = 223.5.5.5, 119.29.29.29
        encrypted-dns-server = https://dns.alidns.com/dns-query

        [Proxy]
        日本实验性 1 = trojan, fc513sh2-6ed6.aws-agent.com, 10122, password=secret

        [Host]
        ip6-localhost = ::1
        ip6-loopback = ::1
        doh.pub = server:119.29.29.29
        taobao.com = server:223.6.6.6
        *.taobao.com = server:223.6.6.6
        *.qq.com = server:119.28.28.28
        routerlogin.net = server:system
        _hotspot_.m2m = server:system
        *.lan = server:system
        """

        let subscription = AirportSubscription(
            name: "FlowerCloud",
            sourceURL: "https://api-huacloud.dev/sub?token=1"
        )
        let mappings = AirportSubscriptionParser.hostMappings(
            from: Data(flowerCloudLikeProfile.utf8),
            subscription: subscription
        )
        #expect(mappings.isEmpty)
    }

    @Test func skipsPlainAliasesWithoutAirportPrivateDNSWhilePreservingPrivateDoHAndDirectTargetRules() {
        let flowerCloudProfile = """
        [General]
        encrypted-dns-server = tls://119.29.29.29, tls://223.5.5.5, https://dns.alidns.com/dns-query, https://doh.pub/dns-query

        [Proxy]
        日本实验性 1 = trojan, 2ad30bj6-fc51.aws-agent.com, 10122, password=secret

        [Host]
        doh.pub = server:119.29.29.29
        dns.alidns.com = server:223.5.5.5
        2ad30bj6-fc51.aws-agent.com = 59415bj8-09x2.apt-agent.dev
        """

        let mappings = AirportSubscriptionParser.hostMappings(from: Data(flowerCloudProfile.utf8))
        #expect(mappings.isEmpty)

        let meslProfile = """
        [General]
        encrypted-dns-server = https://zone.rlose.com:39933/api-query/r32q37lg4x6qi4, https://radar.rlose.com/api-query/r32q37lg4x6qi4

        [Proxy]
        香港 01 = anytls, fz9ra.911-gt3-rs.com, 5673, password=secret

        [Host]
        fz9ra.911-gt3-rs.com = r32q37lg4x6qi4.if5lu.dirvt.com
        """
        let meslMappings = AirportSubscriptionParser.hostMappings(from: Data(meslProfile.utf8))
        #expect(meslMappings.count == 1)
        #expect(AirportSubscriptionDirectRules.rules(for: [], proxyEntries: [], hostMappings: meslMappings) == [
            "DOMAIN-SUFFIX,r32q37lg4x6qi4.if5lu.dirvt.com,DIRECT",
            "DOMAIN-SUFFIX,radar.rlose.com,DIRECT",
            "DOMAIN-SUFFIX,zone.rlose.com,DIRECT",
        ])
    }

    @Test func updatesIdempotentlyDeduplicatesAndCleansUpOnRemoval() throws {
        let mappings = [
            AirportHostMapping(
                hostKey: "fz9ra.911-gt3-rs.com",
                value: "r32q37lg4x6qi4.if5lu.dirvt.com",
                encryptedDNSServers: [
                    "https://zone.rlose.com:39933/api-query/r32q37lg4x6qi4",
                    "https://radar.rlose.com/api-query/r32q37lg4x6qi4",
                ]
            )
        ]

        let source = """
        [General]
        loglevel = notify

        [Host]
        fz9ra.911-gt3-rs.com = old.example.com
        iosapps.itunes.g.aaplimg.com = iosapps.itunes.apple.com.download.ks-cdn.com

        [Rule]
        FINAL,DIRECT
        """

        let first = try AirportSubscriptionHostRules.updating(source, hostMappings: mappings)
        #expect(!first.contains("old.example.com"))
        #expect(first.contains("# >>> Surge Relay 机场主机映射\nfz9ra.911-gt3-rs.com = r32q37lg4x6qi4.if5lu.dirvt.com, server:https://zone.rlose.com:39933/api-query/r32q37lg4x6qi4, https://radar.rlose.com/api-query/r32q37lg4x6qi4\n# <<< Surge Relay 机场主机映射\n"))
        #expect(first.contains("iosapps.itunes.g.aaplimg.com = iosapps.itunes.apple.com.download.ks-cdn.com"))

        // Idempotent ("自动叠戴"): running again yields exact same text.
        #expect(try AirportSubscriptionHostRules.updating(first, hostMappings: mappings) == first)

        // Updating with rotated DoH/target replaces in place.
        let rotated = [
            AirportHostMapping(
                hostKey: "fz9ra.911-gt3-rs.com",
                value: "newprefix.if5lu.dirvt.com",
                encryptedDNSServers: ["https://radar.rlose.com/api-query/newprefix"]
            )
        ]
        let second = try AirportSubscriptionHostRules.updating(first, hostMappings: rotated)
        #expect(!second.contains("r32q37lg4x6qi4"))
        #expect(second.contains("newprefix.if5lu.dirvt.com, server:https://radar.rlose.com/api-query/newprefix"))

        // Removing all host mappings strips managed block while preserving user Host entries.
        let cleaned = try AirportSubscriptionHostRules.updating(second, hostMappings: [])
        #expect(!cleaned.contains(AirportSubscriptionHostRules.startMarker))
        #expect(cleaned.contains("[Host]\niosapps.itunes.g.aaplimg.com = iosapps.itunes.apple.com.download.ks-cdn.com"))
    }

    @Test func insertsAndRemovesMissingHostSectionCleanly() throws {
        let mappings = [
            AirportHostMapping(
                hostKey: "fz9ra.911-gt3-rs.com",
                value: "r32q37lg4x6qi4.if5lu.dirvt.com",
                encryptedDNSServers: ["https://radar.rlose.com/api-query/r32q37lg4x6qi4"]
            )
        ]
        let original = "[General]\nloglevel = notify\n\n[Rule]\nFINAL,DIRECT\n"
        let updated = try AirportSubscriptionHostRules.updating(original, hostMappings: mappings)
        #expect(updated.contains("[Host]\n# >>> Surge Relay 机场主机映射\n"))
        let restored = try AirportSubscriptionHostRules.updating(updated, hostMappings: [])
        #expect(restored == original)
    }

    @Test func includesEncryptedDNSServersInDirectRulesAndAvoidsRedundantDiskWrites() throws {
        let mappings = [
            AirportHostMapping(
                hostKey: "fz9ra.911-gt3-rs.com",
                value: "r32q37lg4x6qi4.if5lu.dirvt.com",
                encryptedDNSServers: [
                    "https://zone.rlose.com:39933/api-query/r32q37lg4x6qi4",
                    "https://radar.rlose.com/api-query/r32q37lg4x6qi4",
                ]
            )
        ]
        let rules = AirportSubscriptionDirectRules.rules(for: [], proxyEntries: [], hostMappings: mappings)
        #expect(rules == [
            "DOMAIN-SUFFIX,r32q37lg4x6qi4.if5lu.dirvt.com,DIRECT",
            "DOMAIN-SUFFIX,radar.rlose.com,DIRECT",
            "DOMAIN-SUFFIX,zone.rlose.com,DIRECT",
        ])

        let directory = FileManager.default.temporaryDirectory
            .appending(path: UUID().uuidString, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let profile = directory.appending(path: "Gateway.conf")
        try Data().write(to: profile)
        let files = ["MESL.proxies": "# Generated by Surge Relay; subscription-id=1\nNode = direct\n"]

        try AirportPolicyFileStore.write(files: files, beside: profile)
        let policyURL = directory.appending(path: "MESL.proxies")
        let firstMTime = try FileManager.default.attributesOfItem(atPath: policyURL.path)[.modificationDate] as? Date
        Thread.sleep(forTimeInterval: 0.05)
        try AirportPolicyFileStore.write(files: files, beside: profile)
        let secondMTime = try FileManager.default.attributesOfItem(atPath: policyURL.path)[.modificationDate] as? Date
        #expect(firstMTime == secondMTime)
    }

    @Test func fallbackProxyDNSAppliesToNonPrivateAirportsAndPreservesAliases() throws {
        let flowerCloudProfile = """
        [General]
        encrypted-dns-server = tls://119.29.29.29, tls://223.5.5.5, https://dns.alidns.com/dns-query, https://doh.pub/dns-query

        [Proxy]
        HK = trojan, 2ad30bj6-fc51.aws-agent.com, 443, password=abc
        IPNode = trojan, 1.2.3.4, 443, password=def

        [Host]
        doh.pub = server:119.29.29.29
        taobao.com = server:223.6.6.6
        *.lan = server:system
        2ad30bj6-fc51.aws-agent.com = 59415bj8-09x2.apt-agent.dev, server:tls://119.29.29.29, tls://223.5.5.5, https://dns.alidns.com/dns-query, https://doh.pub/dns-query
        """
        let sub = AirportSubscription(
            name: "花云",
            sourceURL: "https://sub.flower.example/api/v1/client/subscribe?token=1"
        )
        let fallback = ["https://doh.pub/dns-query"]

        // Blank fallback drops generic-public-DNS-only aliases.
        #expect(AirportSubscriptionParser.hostMappings(
            from: Data(flowerCloudProfile.utf8),
            subscription: sub,
            fallbackDNSServers: []
        ).isEmpty)

        // Configured fallback preserves FlowerCloud failover alias while excluding boilerplate Host lines.
        let withFallback = AirportSubscriptionParser.hostMappings(
            from: Data(flowerCloudProfile.utf8),
            subscription: sub,
            fallbackDNSServers: fallback
        )
        #expect(AirportSubscriptionHostRules.formattedLines(for: withFallback) == [
            "2ad30bj6-fc51.aws-agent.com = 59415bj8-09x2.apt-agent.dev, server:https://doh.pub/dns-query",
        ])

        // Private encrypted DNS always takes priority over the user fallback DoH.
        let meslProfile = """
        [General]
        encrypted-dns-server = https://zone.rlose.com:39933/api-query/abc

        [Proxy]
        JP = snell, fz9ra.911-gt3-rs.com, 443, psk=secret

        [Host]
        fz9ra.911-gt3-rs.com = r32q37lg4x6qi4.if5lu.dirvt.com
        """
        let meslMappings = AirportSubscriptionParser.hostMappings(
            from: Data(meslProfile.utf8),
            fallbackDNSServers: fallback
        )
        #expect(AirportSubscriptionHostRules.formattedLines(for: meslMappings) == [
            "fz9ra.911-gt3-rs.com = r32q37lg4x6qi4.if5lu.dirvt.com, server:https://zone.rlose.com:39933/api-query/abc",
        ])

        // Airport without any [Host] section still binds proxy domains to fallback DoH.
        let noHostProfile = """
        [Proxy]
        SG = trojan, sg.nohost.example, 443, password=xyz
        DirectIP = trojan, 8.8.4.4, 443, password=xyz
        """
        let noHostMappings = AirportSubscriptionParser.hostMappings(
            from: Data(noHostProfile.utf8),
            fallbackDNSServers: fallback
        )
        #expect(AirportSubscriptionHostRules.formattedLines(for: noHostMappings) == [
            "sg.nohost.example = server:https://doh.pub/dns-query",
        ])
        let entries = try AirportSubscriptionParser.proxyEntries(from: Data(noHostProfile.utf8))
        #expect(AirportSubscriptionDirectRules.rules(
            for: [sub],
            proxyEntries: entries,
            hostMappings: withFallback + noHostMappings
        ).contains("DOMAIN-SUFFIX,doh.pub,DIRECT"))
    }

    @Test func alwaysRealIPUpdaterPreservesUserEntriesAndIsIdempotent() throws {
        var sub = AirportSubscription(
            name: "花云",
            sourceURL: "https://sub.flower.example/sub"
        )
        sub.redirectHosts = ["cdn.flower.example"]
        let entries = [
            AirportProxyEntry(originalName: "HK", definition: "trojan, 2ad30bj6-fc51.aws-agent.com, 443, password=1"),
            AirportProxyEntry(originalName: "IP", definition: "trojan, 1.2.3.4, 443, password=2"),
        ]
        let mappings = [
            AirportHostMapping(
                hostKey: "2ad30bj6-fc51.aws-agent.com",
                value: "59415bj8-09x2.apt-agent.dev",
                encryptedDNSServers: ["https://doh.pub/dns-query"]
            ),
        ]
        let original = """
        [General]
        loglevel = notify
        always-real-ip = %APPEND% *.pub.3gppnetwork.org

        [Rule]
        FINAL,DIRECT
        """

        let first = try AirportSubscriptionAlwaysRealIP.updating(
            original,
            subscriptions: [sub],
            proxyEntries: entries,
            hostMappings: mappings
        )
        #expect(first.contains("# >>> Surge Relay 机场真实IP: 2ad30bj6-fc51.aws-agent.com, 59415bj8-09x2.apt-agent.dev, cdn.flower.example, doh.pub, sub.flower.example"))
        #expect(first.contains("always-real-ip = %APPEND% *.pub.3gppnetwork.org, 2ad30bj6-fc51.aws-agent.com, 59415bj8-09x2.apt-agent.dev, cdn.flower.example, doh.pub, sub.flower.example"))
        #expect(!first.contains("1.2.3.4"))

        // Idempotent when nothing changed.
        #expect(try AirportSubscriptionAlwaysRealIP.updating(
            first,
            subscriptions: [sub],
            proxyEntries: entries,
            hostMappings: mappings
        ) == first)

        // Rotates managed hosts while retaining user entries.
        let rotatedMappings = [
            AirportHostMapping(
                hostKey: "2ad30bj6-fc51.aws-agent.com",
                value: "rotated.apt-agent.dev",
                encryptedDNSServers: ["https://doh.pub/dns-query"]
            ),
        ]
        let second = try AirportSubscriptionAlwaysRealIP.updating(
            first,
            subscriptions: [sub],
            proxyEntries: entries,
            hostMappings: rotatedMappings
        )
        #expect(!second.contains("59415bj8-09x2.apt-agent.dev"))
        #expect(second.contains("rotated.apt-agent.dev"))
        #expect(second.contains("*.pub.3gppnetwork.org"))

        // Restores clean user always-real-ip line when all airports are removed.
        let restored = try AirportSubscriptionAlwaysRealIP.updating(
            second,
            subscriptions: [],
            proxyEntries: [],
            hostMappings: []
        )
        #expect(restored == original)

        // Inserts and cleanly removes when [General] was missing.
        let minimal = "[Rule]\nFINAL,DIRECT\n"
        let withGeneral = try AirportSubscriptionAlwaysRealIP.updating(
            minimal,
            subscriptions: [sub],
            proxyEntries: entries,
            hostMappings: mappings
        )
        #expect(withGeneral.contains("[General]\n# >>> Surge Relay 机场真实IP:"))
        let strippedMinimal = try AirportSubscriptionAlwaysRealIP.updating(
            withGeneral,
            subscriptions: [],
            proxyEntries: [],
            hostMappings: []
        )
        #expect(strippedMinimal == minimal)
    }

    @Test func appSettingsNormalizesAndValidatesProxyDNSServer() throws {
        #expect(try AppSettings.normalizedProxyDNSServerInput("  ") == "")
        #expect(try AppSettings.normalizedProxyDNSServerInput("server:HTTPS://doh.pub/dns-query，tls://223.5.5.5") == "https://doh.pub/dns-query, tls://223.5.5.5")
        #expect(throws: Error.self) {
            _ = try AppSettings.normalizedProxyDNSServerInput("not a valid dns")
        }

        let legacyJSON = Data(#"{"iconSearchRegion":"jp"}"#.utf8)
        let decodedLegacy = try JSONDecoder().decode(AppSettings.self, from: legacyJSON)
        #expect(decodedLegacy.iconSearchRegion == "jp")
        #expect(decodedLegacy.airportProxyDNSServer == "")
    }
}
