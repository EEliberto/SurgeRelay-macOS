import Foundation
import Darwin

enum AirportSubscriptionDirectRules {
    static let startMarker = "# >>> Surge Relay 机场订阅直连"
    static let endMarker = "# <<< Surge Relay 机场订阅直连"

    static func rules(
        for subscriptions: [AirportSubscription],
        proxyEntries: [AirportProxyEntry] = [],
        hostMappings: [AirportHostMapping] = []
    ) -> [String] {
        // Disabled node groups may still be refreshed, so include every saved subscription.
        let sourceHosts = subscriptions.flatMap { subscription -> [String] in
            guard subscription.isConfigured,
                  let url = URL(string: subscription.sourceURL.trimmingCharacters(in: .whitespacesAndNewlines)),
                  let host = url.host else { return [] }
            return [host] + subscription.redirectHosts
        }
        let nodeHosts = proxyEntries.compactMap { proxyServerHost(from: $0.definition) }
        let dnsHosts = hostMappings.flatMap { mapping in
            mapping.encryptedDNSServers.compactMap { dnsHost(from: $0) }
                + perLineServerHosts(in: mapping.value)
        }
        let aliasTargetHosts = hostMappings.compactMap { aliasTargetHost(from: $0.value) }
        return Array(Set((sourceHosts + nodeHosts + dnsHosts + aliasTargetHosts).compactMap(rule(forHost:)))).sorted()
    }

    static func block(
        for subscriptions: [AirportSubscription],
        proxyEntries: [AirportProxyEntry] = [],
        hostMappings: [AirportHostMapping] = []
    ) -> String {
        ([startMarker] + rules(for: subscriptions, proxyEntries: proxyEntries, hostMappings: hostMappings) + [endMarker])
            .joined(separator: "\n")
    }

    static func updating(
        _ configuration: String,
        subscriptions: [AirportSubscription],
        proxyEntries: [AirportProxyEntry] = [],
        hostMappings: [AirportHostMapping] = []
    ) throws -> String {
        let newline = configuration.contains("\r\n") ? "\r\n" : "\n"
        var lines = configuration.components(separatedBy: newline)
        func trimmed(_ line: String) -> String { line.trimmingCharacters(in: .whitespacesAndNewlines) }
        let rules = rules(for: subscriptions, proxyEntries: proxyEntries, hostMappings: hostMappings)
        let starts = lines.indices.filter { trimmed(lines[$0]) == startMarker }
        let ends = lines.indices.filter { trimmed(lines[$0]) == endMarker }
        var header = lines.firstIndex { trimmed($0).lowercased() == "[rule]" }
        if !starts.isEmpty || !ends.isEmpty {
            guard let header, starts.count == 1, ends.count == 1,
                  let start = starts.first, let end = ends.first, start > header, end > start,
                  !lines[(header + 1)...end].contains(where: {
                      let text = trimmed($0)
                      return text.hasPrefix("[") && text.hasSuffix("]")
                  }) else {
                throw RelayError.invalidOutput("机场订阅直连区块标记不完整或位置错误，未修改配置文件。")
            }
            lines.removeSubrange(starts[0]...ends[0])
        }
        if let header {
            let end = lines[(header + 1)...].firstIndex { line in
                let value = trimmed(line)
                return value.hasPrefix("[") && value.hasSuffix("]")
            } ?? lines.endIndex
            let airportLabels = Set(subscriptions.map { "# 直连策略 " + $0.trimmedName.lowercased() })
            let canonicalRules = Set(rules)
            let canonicalHosts = Set(rules.compactMap { rule in
                rule.components(separatedBy: ",").dropFirst().first?.lowercased()
            })
            var removals = Set<Int>()
            var airportLabel: Int?
            for index in (header + 1)..<end {
                let text = trimmed(lines[index])
                if text.hasPrefix("#") || text.hasPrefix("//") || text.hasPrefix(";") {
                    airportLabel = airportLabels.contains(text.lowercased()) ? index : nil
                    continue
                }
                if text.isEmpty { continue }
                let tokens = text.components(separatedBy: ",").map { trimmed($0) }
                let plainDomainRule = tokens.count == 3
                    && ["DOMAIN", "DOMAIN-SUFFIX"].contains(tokens[0].uppercased())
                    && tokens[2].uppercased() == "DIRECT"
                if plainDomainRule, let label = airportLabel {
                    // Migrate labeled legacy airport rules, replacing stale domains with
                    // the current saved URLs instead of retaining a second handwritten list.
                    removals.insert(label)
                    removals.insert(index)
                } else if plainDomainRule, canonicalHosts.contains(tokens[1].lowercased()) {
                    removals.insert(index)
                } else if canonicalRules.contains(tokens.joined(separator: ",")) {
                    removals.insert(index)
                } else {
                    airportLabel = nil
                }
            }
            for index in removals.sorted(by: >) { lines.remove(at: index) }
        }
        if rules.isEmpty { return lines.joined(separator: newline) }
        if header == nil {
            if lines.last != "" { lines.append("") }
            lines.append("[Rule]")
            header = lines.count - 1
            lines.append("")
        }
        // Reinsert at the top even if someone moved the old block below a catch-all rule.
        lines.insert(contentsOf: [startMarker] + rules + [endMarker], at: header! + 1)
        return lines.joined(separator: newline)
    }

    static func proxyServerHost(from definition: String) -> String? {
        let tokens = commaSeparatedTokens(in: definition)
        guard tokens.count >= 3 else { return nil }
        let type = tokens[0].lowercased()
        guard !["direct", "reject", "reject-tinygif", "reject-drop"].contains(type) else { return nil }
        return unquoted(tokens[1])
    }

    private static func rule(forHost rawHost: String) -> String? {
        var host = rawHost.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if host.hasPrefix("["), host.hasSuffix("]") {
            host = String(host.dropFirst().dropLast())
        }
        while host.hasSuffix(".") { host.removeLast() }
        var ipv4 = in_addr()
        var ipv6 = in6_addr()
        if inet_pton(AF_INET, host, &ipv4) == 1 {
            return "IP-CIDR,\(host)/32,DIRECT,no-resolve"
        }
        if inet_pton(AF_INET6, host, &ipv6) == 1 {
            return "IP-CIDR6,\(host)/128,DIRECT,no-resolve"
        }
        let allowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyz0123456789.-")
        guard !host.isEmpty, host.unicodeScalars.allSatisfy(allowed.contains) else { return nil }
        return "DOMAIN-SUFFIX,\(host),DIRECT"
    }

    private static func unquoted(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2,
              let first = trimmed.first, let last = trimmed.last,
              (first == "\"" && last == "\"") || (first == "'" && last == "'") else {
            return trimmed
        }
        return String(trimmed.dropFirst().dropLast())
            .replacingOccurrences(of: "\\\"", with: "\"")
            .replacingOccurrences(of: "\\\\", with: "\\")
    }

    static func isIPAddress(_ rawHost: String) -> Bool {
        var host = rawHost.trimmingCharacters(in: .whitespacesAndNewlines)
        if host.hasPrefix("["), host.hasSuffix("]") {
            host = String(host.dropFirst().dropLast())
        }
        var ipv4 = in_addr()
        var ipv6 = in6_addr()
        return inet_pton(AF_INET, host, &ipv4) == 1 || inet_pton(AF_INET6, host, &ipv6) == 1
    }

    fileprivate static func aliasTargetHost(from value: String) -> String? {
        let firstToken = commaSeparatedTokens(in: value).first?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let lower = firstToken.lowercased()
        guard !firstToken.isEmpty,
              !lower.hasPrefix("server:"),
              !lower.hasPrefix("script:"),
              !isIPAddress(firstToken) else { return nil }
        return firstToken
    }

    fileprivate static func perLineServerHosts(in value: String) -> [String] {
        let tokens = commaSeparatedTokens(in: value)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        guard let serverIndex = tokens.firstIndex(where: { $0.lowercased().hasPrefix("server:") }) else {
            return []
        }
        let firstServer = String(tokens[serverIndex].dropFirst("server:".count))
        var servers = [firstServer]
        if serverIndex + 1 < tokens.count {
            servers.append(contentsOf: tokens[(serverIndex + 1)...])
        }
        return servers.compactMap { dnsHost(from: $0) }
    }

    fileprivate static func dnsHost(from rawServer: String) -> String? {
        let server = rawServer.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !server.isEmpty, server.lowercased() != "system" else { return nil }
        if isIPAddress(server) { return server }
        if let host = URL(string: server)?.host { return host }
        let candidate = server.contains("://") ? server : "https://\(server)"
        return URL(string: candidate)?.host
    }

    fileprivate static func commaSeparatedTokens(in value: String) -> [String] {
        var tokens: [String] = []
        var token = ""
        var quote: Character?
        var escaped = false
        for character in value {
            if escaped {
                token.append(character)
                escaped = false
            } else if character == "\\" {
                token.append(character)
                escaped = true
            } else if character == "\"" || character == "'" {
                quote = quote == character ? nil : (quote == nil ? character : quote)
                token.append(character)
            } else if character == ",", quote == nil {
                tokens.append(token.trimmingCharacters(in: .whitespacesAndNewlines))
                token = ""
            } else {
                token.append(character)
            }
        }
        tokens.append(token.trimmingCharacters(in: .whitespacesAndNewlines))
        return tokens
    }
}

enum AirportSubscriptionHostRules {
    static let startMarker = "# >>> Surge Relay 机场主机映射"
    static let endMarker = "# <<< Surge Relay 机场主机映射"

    static func formattedLines(for hostMappings: [AirportHostMapping]) -> [String] {
        var seenKeys = Set<String>()
        return hostMappings.compactMap { mapping in
            let hostKey = mapping.hostKey.trimmingCharacters(in: .whitespacesAndNewlines)
            let value = mapping.value.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !hostKey.isEmpty, !value.isEmpty,
                  seenKeys.insert(hostKey.lowercased()).inserted else { return nil }
            return "\(hostKey) = \(formattedValue(value, encryptedDNSServers: mapping.encryptedDNSServers))"
        }
    }

    static func block(for hostMappings: [AirportHostMapping]) -> String {
        let lines = formattedLines(for: hostMappings)
        guard !lines.isEmpty else { return "" }
        return ([startMarker] + lines + [endMarker]).joined(separator: "\n")
    }

    static func updating(
        _ configuration: String,
        hostMappings: [AirportHostMapping]
    ) throws -> String {
        let newline = configuration.contains("\r\n") ? "\r\n" : "\n"
        var lines = configuration.components(separatedBy: newline)
        func trimmed(_ line: String) -> String { line.trimmingCharacters(in: .whitespacesAndNewlines) }

        let managedLines = formattedLines(for: hostMappings)
        let managedKeys = Set(managedLines.compactMap { line -> String? in
            guard let equals = line.firstIndex(of: "=") else { return nil }
            return trimmed(String(line[..<equals])).lowercased()
        })
        let canonicalLines = Set(managedLines)

        let starts = lines.indices.filter { trimmed(lines[$0]) == startMarker }
        let ends = lines.indices.filter { trimmed(lines[$0]) == endMarker }
        var header = lines.firstIndex { trimmed($0).lowercased() == "[host]" }

        if !starts.isEmpty || !ends.isEmpty {
            guard let header, starts.count == 1, ends.count == 1,
                  let start = starts.first, let end = ends.first, start > header, end > start,
                  !lines[(header + 1)...end].contains(where: {
                      let text = trimmed($0)
                      return text.hasPrefix("[") && text.hasSuffix("]")
                  }) else {
                throw RelayError.invalidOutput("机场主机映射区块标记不完整或位置错误，未修改配置文件。")
            }
            lines.removeSubrange(start...end)
        }

        if let header {
            let end = lines[(header + 1)...].firstIndex { line in
                let value = trimmed(line)
                return value.hasPrefix("[") && value.hasSuffix("]")
            } ?? lines.endIndex

            var removals = Set<Int>()
            for index in (header + 1)..<end {
                let text = trimmed(lines[index])
                guard !text.isEmpty, !text.hasPrefix("#"), !text.hasPrefix("//"), !text.hasPrefix(";") else {
                    continue
                }
                if canonicalLines.contains(text) {
                    removals.insert(index)
                    continue
                }
                if let equals = text.firstIndex(of: "=") {
                    let key = trimmed(String(text[..<equals])).lowercased()
                    if managedKeys.contains(key) {
                        removals.insert(index)
                    }
                }
            }
            for index in removals.sorted(by: >) { lines.remove(at: index) }
        }

        if managedLines.isEmpty {
            if let header {
                let end = lines[(header + 1)...].firstIndex { line in
                    let value = trimmed(line)
                    return value.hasPrefix("[") && value.hasSuffix("]")
                } ?? lines.endIndex
                if lines[(header + 1)..<end].allSatisfy({ trimmed($0).isEmpty }) {
                    lines.removeSubrange(header..<end)
                    while lines.last == "" { lines.removeLast() }
                    if configuration.hasSuffix(newline) && !lines.isEmpty {
                        lines.append("")
                    }
                }
            }
            return lines.joined(separator: newline)
        }

        if header == nil {
            if let last = lines.last, !trimmed(last).isEmpty {
                lines.append("")
            }
            lines.append("[Host]")
            header = lines.count - 1
            lines.append("")
        }

        lines.insert(contentsOf: [startMarker] + managedLines + [endMarker], at: header! + 1)
        return lines.joined(separator: newline)
    }

    private static func formattedValue(_ rawValue: String, encryptedDNSServers: [String]) -> String {
        guard !encryptedDNSServers.isEmpty, shouldAttachDNSServers(to: rawValue) else {
            return rawValue
        }
        return "\(rawValue), server:\(encryptedDNSServers.joined(separator: ", "))"
    }

    private static func shouldAttachDNSServers(to rawValue: String) -> Bool {
        let tokens = AirportSubscriptionDirectRules.commaSeparatedTokens(in: rawValue)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        guard !tokens.isEmpty else { return false }
        for token in tokens {
            let lower = token.lowercased()
            if lower.hasPrefix("server:") || lower.hasPrefix("script:") {
                return false
            }
        }
        if tokens.allSatisfy(AirportSubscriptionDirectRules.isIPAddress) {
            return false
        }
        return true
    }
}

enum AirportSubscriptionAlwaysRealIP {
    static let legacyMarkerPrefix = "# >>> Surge Relay 机场真实IP:"

    static func hosts(
        for subscriptions: [AirportSubscription],
        proxyEntries: [AirportProxyEntry] = [],
        hostMappings: [AirportHostMapping] = []
    ) -> [String] {
        let sourceHosts = subscriptions.flatMap { subscription -> [String] in
            guard subscription.isConfigured,
                  let url = URL(string: subscription.sourceURL.trimmingCharacters(in: .whitespacesAndNewlines)),
                  let host = url.host else { return [] }
            return [host] + subscription.redirectHosts
        }
        let nodeHosts = proxyEntries.compactMap { AirportSubscriptionDirectRules.proxyServerHost(from: $0.definition) }
        let dnsHosts = hostMappings.flatMap { mapping in
            mapping.encryptedDNSServers.compactMap { AirportSubscriptionDirectRules.dnsHost(from: $0) }
                + AirportSubscriptionDirectRules.perLineServerHosts(in: mapping.value)
        }
        let aliasTargetHosts = hostMappings.compactMap { AirportSubscriptionDirectRules.aliasTargetHost(from: $0.value) }
        let hostMappingKeys = hostMappings.map(\.hostKey)
        return Array(Set((sourceHosts + nodeHosts + dnsHosts + aliasTargetHosts + hostMappingKeys).compactMap(normalizedHostname))).sorted()
    }

    static func previewLine(
        for subscriptions: [AirportSubscription],
        proxyEntries: [AirportProxyEntry] = [],
        hostMappings: [AirportHostMapping] = []
    ) -> String? {
        let managedHosts = hosts(for: subscriptions, proxyEntries: proxyEntries, hostMappings: hostMappings)
        guard !managedHosts.isEmpty else { return nil }
        return "always-real-ip = %APPEND% \(managedHosts.joined(separator: ", "))"
    }

    static func updating(
        _ configuration: String,
        subscriptions: [AirportSubscription],
        proxyEntries: [AirportProxyEntry] = [],
        hostMappings: [AirportHostMapping] = [],
        previouslyManagedHosts: Set<String> = []
    ) throws -> String {
        let newline = configuration.contains("\r\n") ? "\r\n" : "\n"
        var lines = configuration.components(separatedBy: newline)
        func trimmed(_ line: String) -> String { line.trimmingCharacters(in: .whitespacesAndNewlines) }

        let desiredHosts = hosts(for: subscriptions, proxyEntries: proxyEntries, hostMappings: hostMappings)
        let desiredLower = Set(desiredHosts.map { $0.lowercased() })

        let generalHeader = lines.firstIndex { trimmed($0).lowercased() == "[general]" }

        var previouslyManaged = Set(previouslyManagedHosts.compactMap(normalizedHostname))
        var hasLegacyMarker = false
        if let generalHeader {
            let generalEnd = sectionEndIndex(after: generalHeader, in: lines)
            for index in (generalHeader + 1)..<generalEnd where trimmed(lines[index]).hasPrefix(legacyMarkerPrefix) {
                hasLegacyMarker = true
                let rawList = String(trimmed(lines[index]).dropFirst(legacyMarkerPrefix.count))
                for token in AirportSubscriptionDirectRules.commaSeparatedTokens(in: rawList) {
                    if let normalized = normalizedHostname(token) {
                        previouslyManaged.insert(normalized)
                    }
                }
            }
        }
        previouslyManaged.formUnion(managedDirectRuleHosts(in: lines))
        previouslyManaged.formUnion(managedHostMappingHosts(in: lines))

        // Fast path: nothing to manage and nothing previously managed leaves existing lines untouched.
        if desiredHosts.isEmpty, previouslyManaged.isEmpty, !hasLegacyMarker {
            return configuration
        }

        var existingLineIndex: Int?
        var directivePrefix = ""
        var userEntries: [String] = []
        if let generalHeader {
            let generalEnd = sectionEndIndex(after: generalHeader, in: lines)
            for index in (generalHeader + 1)..<generalEnd {
                let text = trimmed(lines[index])
                guard !text.isEmpty, !text.hasPrefix("#"), !text.hasPrefix("//"), !text.hasPrefix(";"),
                      let equals = text.firstIndex(of: "=") else { continue }
                let key = trimmed(String(text[..<equals])).lowercased()
                guard key == "always-real-ip" else { continue }
                existingLineIndex = index
                let rawRHS = String(text[text.index(after: equals)...]).trimmingCharacters(in: .whitespacesAndNewlines)
                let parsed = parseAlwaysRealIPRHS(rawRHS)
                directivePrefix = parsed.directivePrefix
                var seenUser = Set<String>()
                for entry in parsed.entries {
                    let lower = entry.lowercased()
                    guard !previouslyManaged.contains(lower),
                          !desiredLower.contains(lower),
                          seenUser.insert(lower).inserted else { continue }
                    userEntries.append(entry)
                }
                break
            }
        }

        // Remove any legacy marker comment lines in [General], adjusting existingLineIndex if shifted.
        if let generalHeader {
            let generalEnd = sectionEndIndex(after: generalHeader, in: lines)
            let removals = ((generalHeader + 1)..<generalEnd)
                .filter { trimmed(lines[$0]).hasPrefix(legacyMarkerPrefix) }
                .sorted(by: >)
            for index in removals {
                lines.remove(at: index)
                if let current = existingLineIndex, index < current {
                    existingLineIndex = current - 1
                }
            }
        }

        if desiredHosts.isEmpty {
            if let index = existingLineIndex {
                if userEntries.isEmpty && !previouslyManaged.isEmpty {
                    lines.remove(at: index)
                    if let generalHeader {
                        let generalEnd = sectionEndIndex(after: generalHeader, in: lines)
                        if lines[(generalHeader + 1)..<generalEnd].allSatisfy({ trimmed($0).isEmpty }) {
                            lines.removeSubrange(generalHeader..<generalEnd)
                            while lines.first == "" { lines.removeFirst() }
                        }
                    }
                } else {
                    let rhs = userEntries.joined(separator: ", ")
                    let prefix = directivePrefix.isEmpty ? "" : "\(directivePrefix) "
                    lines[index] = "always-real-ip = \(prefix)\(rhs)".trimmingCharacters(in: .whitespaces)
                }
            }
            return lines.joined(separator: newline)
        }

        let allEntries = userEntries + desiredHosts

        if let index = existingLineIndex {
            let prefix = directivePrefix.isEmpty ? "" : "\(directivePrefix) "
            lines[index] = "always-real-ip = \(prefix)\(allEntries.joined(separator: ", "))"
            return lines.joined(separator: newline)
        }

        let valueLine = "always-real-ip = %APPEND% \(allEntries.joined(separator: ", "))"
        if generalHeader == nil {
            lines.insert(contentsOf: ["[General]", valueLine, ""], at: 0)
            return lines.joined(separator: newline)
        }

        let generalEnd = sectionEndIndex(after: generalHeader!, in: lines)
        var insertionIndex = generalEnd
        while insertionIndex > generalHeader! + 1, trimmed(lines[insertionIndex - 1]).isEmpty {
            insertionIndex -= 1
        }
        lines.insert(valueLine, at: insertionIndex)
        return lines.joined(separator: newline)
    }

    private static func managedDirectRuleHosts(in lines: [String]) -> Set<String> {
        func trimmed(_ line: String) -> String { line.trimmingCharacters(in: .whitespacesAndNewlines) }
        guard let start = lines.firstIndex(where: { trimmed($0) == AirportSubscriptionDirectRules.startMarker }),
              let end = lines.indices.dropFirst(start + 1).first(where: { trimmed(lines[$0]) == AirportSubscriptionDirectRules.endMarker }) else {
            return []
        }
        var hosts = Set<String>()
        for index in (start + 1)..<end {
            let tokens = trimmed(lines[index]).components(separatedBy: ",").map { trimmed($0) }
            guard tokens.count == 3,
                  ["DOMAIN", "DOMAIN-SUFFIX"].contains(tokens[0].uppercased()),
                  tokens[2].uppercased() == "DIRECT",
                  let normalized = normalizedHostname(tokens[1]) else { continue }
            hosts.insert(normalized)
        }
        return hosts
    }

    private static func managedHostMappingHosts(in lines: [String]) -> Set<String> {
        func trimmed(_ line: String) -> String { line.trimmingCharacters(in: .whitespacesAndNewlines) }
        guard let start = lines.firstIndex(where: { trimmed($0) == AirportSubscriptionHostRules.startMarker }),
              let end = lines.indices.dropFirst(start + 1).first(where: { trimmed(lines[$0]) == AirportSubscriptionHostRules.endMarker }) else {
            return []
        }
        var hosts = Set<String>()
        for index in (start + 1)..<end {
            let text = trimmed(lines[index])
            guard !text.isEmpty, !text.hasPrefix("#"),
                  let equals = text.firstIndex(of: "=") else { continue }
            let hostKey = String(text[..<equals]).trimmingCharacters(in: .whitespacesAndNewlines)
            let value = String(text[text.index(after: equals)...]).trimmingCharacters(in: .whitespacesAndNewlines)
            if let normalized = normalizedHostname(hostKey) {
                hosts.insert(normalized)
            }
            if let aliasTarget = AirportSubscriptionDirectRules.aliasTargetHost(from: value),
               let normalized = normalizedHostname(aliasTarget) {
                hosts.insert(normalized)
            }
            for serverHost in AirportSubscriptionDirectRules.perLineServerHosts(in: value) {
                if let normalized = normalizedHostname(serverHost) {
                    hosts.insert(normalized)
                }
            }
        }
        return hosts
    }

    private static func sectionEndIndex(after header: Int, in lines: [String]) -> Int {
        lines[(header + 1)...].firstIndex { line in
            let text = line.trimmingCharacters(in: .whitespacesAndNewlines)
            return text.hasPrefix("[") && text.hasSuffix("]")
        } ?? lines.endIndex
    }

    private static func parseAlwaysRealIPRHS(_ rawRHS: String) -> (directivePrefix: String, entries: [String]) {
        var directivePrefix = ""
        var valueBody = rawRHS.trimmingCharacters(in: .whitespacesAndNewlines)
        for directive in ["%APPEND%", "%OVERWRITE%", "%INSERT%"] {
            if valueBody.uppercased().hasPrefix(directive) {
                let tail = String(valueBody.dropFirst(directive.count))
                let trimmedTail = tail.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmedTail.isEmpty {
                    directivePrefix = directive
                    valueBody = ""
                    break
                }
                if trimmedTail.hasPrefix(",") {
                    directivePrefix = directive
                    valueBody = String(trimmedTail.dropFirst()).trimmingCharacters(in: .whitespacesAndNewlines)
                    break
                }
                if tail.first?.isWhitespace == true {
                    directivePrefix = directive
                    valueBody = trimmedTail
                    break
                }
            }
        }
        let entries = AirportSubscriptionDirectRules.commaSeparatedTokens(in: valueBody)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        return (directivePrefix, entries)
    }

    private static func normalizedHostname(_ raw: String) -> String? {
        var host = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if host.hasPrefix("["), host.hasSuffix("]") {
            host = String(host.dropFirst().dropLast())
        }
        while host.hasSuffix(".") { host.removeLast() }
        guard !host.isEmpty, !host.contains(":"),
              !AirportSubscriptionDirectRules.isIPAddress(host) else {
            return nil
        }
        let allowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyz0123456789.-*")
        guard host.unicodeScalars.allSatisfy(allowed.contains) else { return nil }
        return host
    }
}
