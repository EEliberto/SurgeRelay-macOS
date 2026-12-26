import AppKit
import ImageIO
import SwiftUI

/// Shared navigation chrome for the main and settings windows.
struct RelayNavigationToolbar: ToolbarContent {
    let canGoBack: Bool
    let canGoForward: Bool
    let goBack: () -> Void
    let goForward: () -> Void
    var title: String? = nil
    var isSidebarVisible = true

    @Environment(\.layoutDirection) private var layoutDirection

    var body: some ToolbarContent {
        ToolbarItem(placement: .navigation) {
            HStack(spacing: 12) {
                RelayNavigationButtons(
                    canGoBack: canGoBack,
                    canGoForward: canGoForward,
                    goBack: goBack,
                    goForward: goForward
                )
                if let title {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .lineLimit(1)
                        .fixedSize()
                }
            }
            // Optical correction for our custom capsule beside the split divider.
            // No correction is needed when the sidebar (and divider) is hidden.
            .offset(x: isSidebarVisible ? (layoutDirection == .leftToRight ? 3 : -3) : 0)
        }
        .sharedBackgroundVisibility(.hidden)
    }
}

private struct RelayNavigationButtons: View {
    let canGoBack: Bool
    let canGoForward: Bool
    let goBack: () -> Void
    let goForward: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            navigationButton("返回", systemImage: "chevron.backward", isEnabled: canGoBack, action: goBack)
                .keyboardShortcut("[", modifiers: .command)
                .help("返回（⌘[）")

            Rectangle()
                .fill(Color(nsColor: .separatorColor).opacity(0.22))
                .frame(width: 1, height: 17)
                .accessibilityHidden(true)

            navigationButton("前进", systemImage: "chevron.forward", isEnabled: canGoForward, action: goForward)
                .keyboardShortcut("]", modifiers: .command)
                .help("前进（⌘]）")
        }
        .frame(width: 72, height: 32)
        .glassEffect(.regular, in: Capsule())
        .accessibilityElement(children: .contain)
        .accessibilityLabel("页面导航")
    }

    private func navigationButton(
        _ title: LocalizedStringKey,
        systemImage: String,
        isEnabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .labelStyle(.iconOnly)
                .font(.system(size: 17, weight: .medium))
                .frame(width: 35.5, height: 32)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(isEnabled ? Color.primary.opacity(0.72) : Color.secondary.opacity(0.28))
        .disabled(!isEnabled)
    }
}

enum CrispIconContentMode: String, Sendable {
    case fill
    case fit
}

@MainActor
enum CrispIconRenderer {
    private static let renderedCache: NSCache<NSString, CGImage> = {
        let cache = NSCache<NSString, CGImage>()
        cache.countLimit = 256
        return cache
    }()

    private static let decodedSourceCache: NSCache<NSString, CGImage> = {
        let cache = NSCache<NSString, CGImage>()
        cache.countLimit = 128
        return cache
    }()

    private static let remoteDataCache: NSCache<NSString, NSData> = {
        let cache = NSCache<NSString, NSData>()
        cache.countLimit = 160
        cache.totalCostLimit = 48 * 1024 * 1024
        return cache
    }()

    static func assetCGImage(named assetName: String) -> CGImage? {
        let key = "asset:\(assetName)" as NSString
        if let cached = decodedSourceCache.object(forKey: key) { return cached }
        guard let nsImage = NSImage(named: assetName),
              let cgImage = bestCGImage(from: nsImage) else { return nil }
        decodedSourceCache.setObject(cgImage, forKey: key)
        return cgImage
    }

    static func appCGImage() -> CGImage? {
        let key = "app-icon" as NSString
        if let cached = decodedSourceCache.object(forKey: key) { return cached }
        guard let cgImage = bestCGImage(from: NSApplication.shared.applicationIconImage) else { return nil }
        decodedSourceCache.setObject(cgImage, forKey: key)
        return cgImage
    }

    static func cgImage(from data: Data, cacheKey: String? = nil) -> CGImage? {
        if let cacheKey, let cached = decodedSourceCache.object(forKey: cacheKey as NSString) {
            return cached
        }
        if let source = CGImageSourceCreateWithData(data as CFData, nil),
           let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil) {
            if let cacheKey { decodedSourceCache.setObject(cgImage, forKey: cacheKey as NSString) }
            return cgImage
        }
        guard let nsImage = NSImage(data: data), let cgImage = bestCGImage(from: nsImage) else { return nil }
        if let cacheKey { decodedSourceCache.setObject(cgImage, forKey: cacheKey as NSString) }
        return cgImage
    }

    static func cachedRemoteData(for url: URL) -> Data? {
        remoteDataCache.object(forKey: url.absoluteString as NSString) as Data?
    }

    static func loadRemoteData(for url: URL) async -> Data? {
        let key = url.absoluteString as NSString
        if let cached = remoteDataCache.object(forKey: key) {
            return cached as Data
        }
        do {
            var request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 20)
            request.setValue("Surge Relay", forHTTPHeaderField: "User-Agent")
            let (data, response) = try await URLSession.shared.data(for: request)
            if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
                return nil
            }
            guard !data.isEmpty, cgImage(from: data, cacheKey: "remote-check:\(url.absoluteString)") != nil else {
                return nil
            }
            remoteDataCache.setObject(data as NSData, forKey: key, cost: data.count)
            return data
        } catch {
            return nil
        }
    }

    static func renderedCGImage(
        from source: CGImage,
        cacheKey: String?,
        size: CGFloat,
        scale: CGFloat,
        isDarkMode: Bool,
        contentMode: CrispIconContentMode = .fill,
        cornerRadius: CGFloat = 0,
        backgroundAlpha: CGFloat = 0,
        borderAlpha: CGFloat = 0,
        dimAlpha: CGFloat = 0,
        opacity: CGFloat = 1
    ) -> CGImage? {
        let safeScale = max(scale, 1)
        let pixelSide = max(Int((size * safeScale).rounded()), 1)
        let appearanceKey = isDarkMode ? "dark" : "light"
        let resolvedKey: NSString? = cacheKey.map {
            "\($0)|px=\(pixelSide)|app=\(appearanceKey)|mode=\(contentMode.rawValue)|cr=\(Int((cornerRadius * 100).rounded()))|bg=\(Int((backgroundAlpha * 100).rounded()))|bd=\(Int((borderAlpha * 100).rounded()))|dim=\(Int((dimAlpha * 100).rounded()))|op=\(Int((opacity * 100).rounded()))" as NSString
        }
        if let resolvedKey, let cached = renderedCache.object(forKey: resolvedKey) {
            return cached
        }

        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        guard let context = CGContext(
            data: nil,
            width: pixelSide,
            height: pixelSide,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }

        let targetPoints = CGFloat(pixelSide) / safeScale
        context.scaleBy(x: safeScale, y: safeScale)
        context.interpolationQuality = .high
        context.setAllowsAntialiasing(true)
        context.setShouldAntialias(true)

        let bounds = CGRect(origin: .zero, size: CGSize(width: targetPoints, height: targetPoints))
        let clipPath: CGPath? = cornerRadius > 0
            ? Path(roundedRect: bounds, cornerRadius: cornerRadius, style: .continuous).cgPath
            : nil

        let appearance = NSAppearance(named: isDarkMode ? .darkAqua : .aqua)
        var borderColor: CGColor = NSColor.black.withAlphaComponent(0.10 * borderAlpha).cgColor
        var backgroundColor: CGColor = NSColor.black.withAlphaComponent(0.098 * backgroundAlpha).cgColor
        appearance?.performAsCurrentDrawingAppearance {
            // Multiply existing system alpha (e.g. 0.10) instead of replacing it with borderAlpha/backgroundAlpha.
            let separator = NSColor.separatorColor.usingColorSpace(.sRGB) ?? NSColor.separatorColor
            let quaternary = NSColor.quaternaryLabelColor.usingColorSpace(.sRGB) ?? NSColor.quaternaryLabelColor
            borderColor = separator.withAlphaComponent(separator.alphaComponent * borderAlpha).cgColor
            backgroundColor = quaternary.withAlphaComponent(quaternary.alphaComponent * backgroundAlpha).cgColor
        }

        context.saveGState()
        context.setAlpha(opacity)
        if let clipPath {
            context.addPath(clipPath)
            context.clip()
        }

        if backgroundAlpha > 0 {
            context.setFillColor(backgroundColor)
            context.fill(bounds)
        }

        let srcW = CGFloat(source.width)
        let srcH = CGFloat(source.height)
        if srcW > 0, srcH > 0 {
            let ratio: CGFloat = switch contentMode {
            case .fill: max(targetPoints / srcW, targetPoints / srcH)
            case .fit: min(targetPoints / srcW, targetPoints / srcH)
            }
            let drawSize = CGSize(width: srcW * ratio, height: srcH * ratio)
            let drawRect = CGRect(
                x: (targetPoints - drawSize.width) / 2,
                y: (targetPoints - drawSize.height) / 2,
                width: drawSize.width,
                height: drawSize.height
            )
            let preparedSource = progressiveDownsampled(
                source,
                targetPixelWidth: max(Int((drawSize.width * safeScale).rounded()), 1),
                targetPixelHeight: max(Int((drawSize.height * safeScale).rounded()), 1),
                colorSpace: colorSpace
            ) ?? source
            context.draw(preparedSource, in: drawRect)
        }

        if dimAlpha > 0 {
            context.setBlendMode(.sourceAtop)
            context.setFillColor(NSColor.black.withAlphaComponent(dimAlpha).cgColor)
            context.fill(bounds)
            context.setBlendMode(.normal)
        }

        // Stroke clipPath at 2x strokeWidth while clipped to clipPath to match SwiftUI strokeBorder(lineWidth: 0.5).
        if borderAlpha > 0, let clipPath {
            context.setStrokeColor(borderColor)
            context.setLineWidth(1.0)
            context.addPath(clipPath)
            context.strokePath()
        }
        context.restoreGState()

        guard let output = context.makeImage() else { return nil }
        if let resolvedKey {
            renderedCache.setObject(output, forKey: resolvedKey)
        }
        return output
    }

    private static func bestCGImage(from nsImage: NSImage) -> CGImage? {
        var bestImage: CGImage?
        var bestArea = 0
        for rep in nsImage.representations {
            var proposed = NSRect(origin: .zero, size: rep.size)
            if let cg = rep.cgImage(forProposedRect: &proposed, context: nil, hints: nil) {
                let area = cg.width * cg.height
                if area > bestArea {
                    bestArea = area
                    bestImage = cg
                }
            }
        }
        if let bestImage { return bestImage }
        return nsImage.cgImage(
            forProposedRect: nil,
            context: nil,
            hints: [.interpolation: NSNumber(value: NSImageInterpolation.high.rawValue)]
        )
    }

    private static func progressiveDownsampled(
        _ source: CGImage,
        targetPixelWidth: Int,
        targetPixelHeight: Int,
        colorSpace: CGColorSpace
    ) -> CGImage? {
        var current = source
        var width = source.width
        var height = source.height
        while width / 2 >= max(targetPixelWidth, 1) * 2 && height / 2 >= max(targetPixelHeight, 1) * 2 {
            let nextW = max(width / 2, 1)
            let nextH = max(height / 2, 1)
            guard let stepContext = CGContext(
                data: nil,
                width: nextW,
                height: nextH,
                bitsPerComponent: 8,
                bytesPerRow: 0,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { break }
            stepContext.interpolationQuality = .high
            stepContext.setAllowsAntialiasing(true)
            stepContext.setShouldAntialias(true)
            stepContext.draw(current, in: CGRect(x: 0, y: 0, width: nextW, height: nextH))
            guard let nextImage = stepContext.makeImage() else { break }
            current = nextImage
            width = nextW
            height = nextH
        }
        return current
    }
}

struct CrispCGImageIcon: View {
    @Environment(\.displayScale) private var displayScale
    @Environment(\.colorScheme) private var colorScheme

    let cgImage: CGImage
    let cacheKey: String?
    let size: CGFloat
    var contentMode: CrispIconContentMode = .fill
    var cornerRadius: CGFloat = 0
    var backgroundAlpha: CGFloat = 0
    var borderAlpha: CGFloat = 0
    var dimAlpha: CGFloat = 0
    var opacity: CGFloat = 1

    var body: some View {
        let scale = max(displayScale, 1)
        if let rendered = CrispIconRenderer.renderedCGImage(
            from: cgImage,
            cacheKey: cacheKey,
            size: size,
            scale: scale,
            isDarkMode: colorScheme == .dark,
            contentMode: contentMode,
            cornerRadius: cornerRadius,
            backgroundAlpha: backgroundAlpha,
            borderAlpha: borderAlpha,
            dimAlpha: dimAlpha,
            opacity: opacity
        ) {
            Image(decorative: rendered, scale: scale)
                .frame(width: size, height: size)
        } else {
            Color.clear
                .frame(width: size, height: size)
        }
    }
}

struct CrispAssetIcon: View {
    let name: String
    let size: CGFloat
    var contentMode: CrispIconContentMode = .fill
    var cornerRadius: CGFloat = 0
    var backgroundAlpha: CGFloat = 0
    var borderAlpha: CGFloat = 0
    var dimAlpha: CGFloat = 0
    var opacity: CGFloat = 1

    var body: some View {
        if let source = CrispIconRenderer.assetCGImage(named: name) {
            CrispCGImageIcon(
                cgImage: source,
                cacheKey: "asset:\(name)",
                size: size,
                contentMode: contentMode,
                cornerRadius: cornerRadius,
                backgroundAlpha: backgroundAlpha,
                borderAlpha: borderAlpha,
                dimAlpha: dimAlpha,
                opacity: opacity
            )
        } else {
            Color.clear
                .frame(width: size, height: size)
        }
    }
}

struct CrispAppIcon: View {
    let size: CGFloat

    var body: some View {
        if let source = CrispIconRenderer.appCGImage() {
            CrispCGImageIcon(
                cgImage: source,
                cacheKey: "app-icon",
                size: size,
                contentMode: .fit
            )
        } else {
            Color.clear
                .frame(width: size, height: size)
        }
    }
}

struct CrispRemoteIcon<Placeholder: View>: View {
    let url: URL
    let size: CGFloat
    var contentMode: CrispIconContentMode = .fill
    var cornerRadius: CGFloat = 0
    var backgroundAlpha: CGFloat = 0
    var borderAlpha: CGFloat = 0
    var dimAlpha: CGFloat = 0
    var opacity: CGFloat = 1
    @ViewBuilder var placeholder: (_ isLoading: Bool) -> Placeholder

    @State private var loaded: (url: URL, data: Data?)?

    var body: some View {
        let data: Data? = if let cached = CrispIconRenderer.cachedRemoteData(for: url) {
            cached
        } else if let loaded, loaded.url == url {
            loaded.data
        } else {
            nil
        }
        let isLoading = data == nil && !(loaded?.url == url && loaded?.data == nil)

        Group {
            if let data,
               let source = CrispIconRenderer.cgImage(from: data, cacheKey: "remote:\(url.absoluteString)") {
                CrispCGImageIcon(
                    cgImage: source,
                    cacheKey: "remote:\(url.absoluteString)",
                    size: size,
                    contentMode: contentMode,
                    cornerRadius: cornerRadius,
                    backgroundAlpha: backgroundAlpha,
                    borderAlpha: borderAlpha,
                    dimAlpha: dimAlpha,
                    opacity: opacity
                )
            } else {
                placeholder(isLoading)
            }
        }
        .task(id: url) {
            if CrispIconRenderer.cachedRemoteData(for: url) != nil {
                return
            }
            let fetched = await CrispIconRenderer.loadRemoteData(for: url)
            if !Task.isCancelled {
                loaded = (url, fetched)
            }
        }
    }
}

struct ModuleIconView: View {
    let module: RelayModule
    var size: CGFloat = 28

    private var iconCornerRadius: CGFloat {
        size * Self.cornerRadiusRatio
    }

    var body: some View {
        Group {
            if let iconURL = module.customIconURL.flatMap(URL.init(string:)) {
                remoteModuleIcon(url: iconURL)
            } else if let cached = cachedModuleImage {
                CrispCGImageIcon(
                    cgImage: cached.image,
                    cacheKey: cached.cacheKey,
                    size: size,
                    contentMode: .fill,
                    cornerRadius: iconCornerRadius,
                    backgroundAlpha: 0.35,
                    borderAlpha: 0.45
                )
            } else if let iconURL = module.iconURL.flatMap(URL.init(string:)) {
                remoteModuleIcon(url: iconURL)
            } else {
                placeholder
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    private func remoteModuleIcon(url: URL) -> some View {
        CrispRemoteIcon(
            url: url,
            size: size,
            contentMode: .fill,
            cornerRadius: iconCornerRadius,
            backgroundAlpha: 0.35,
            borderAlpha: 0.45
        ) { isLoading in
            if isLoading {
                placeholder
                    .overlay { ProgressView().controlSize(.mini) }
            } else {
                placeholder
            }
        }
    }

    private var cachedModuleImage: (image: CGImage, cacheKey: String)? {
        let url = ModuleIconStore.cachedURL(for: module.id)
        guard let values = try? url.resourceValues(forKeys: [.contentModificationDateKey]),
              let modifiedAt = values.contentModificationDate else { return nil }
        let cacheKey = "module-file:\(module.id.uuidString)-\(modifiedAt.timeIntervalSince1970)"
        if let data = try? Data(contentsOf: url),
           let cgImage = CrispIconRenderer.cgImage(from: data, cacheKey: cacheKey) {
            return (cgImage, cacheKey)
        }
        return nil
    }

    private var placeholder: some View {
        Image(systemName: "shippingbox")
            .font(.system(size: size * 0.48, weight: .regular))
            .foregroundStyle(.secondary)
            .frame(width: size, height: size)
            .background(.quaternary.opacity(0.55), in: iconShape)
    }

    private var iconShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: size * ModuleIconView.cornerRadiusRatio, style: .continuous)
    }

    /// Continuous-corner ratio calibrated so the transparent corner matches the
    /// app icon artwork (SummaryIcon): at this ratio a `.continuous` rounded rect
    /// reproduces the icon's measured corner extent (316/1024 of the side).
    static let cornerRadiusRatio: CGFloat = 0.26
}

struct RelayCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassEffect(.regular, in: .rect(cornerRadius: 20))
    }
}

struct StatusPill: View {
    let state: ModuleUpdateState

    private var color: Color {
        switch state {
        case .never: .secondary
        case .updating: .blue
        case .current: .green
        case .failed: .red
        }
    }

    var body: some View {
        Label(state.title, systemImage: state == .updating ? "arrow.trianglehead.2.clockwise.rotate.90" : "circle.fill")
            .font(.caption)
            .foregroundStyle(color)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(color.opacity(0.12), in: Capsule())
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let detail: String
    let systemImage: String
    let tint: Color

    var body: some View {
        RelayCard {
            HStack(alignment: .top, spacing: 16) {
                Image(systemName: systemImage)
                    .font(.title2)
                    .foregroundStyle(tint)
                    .frame(width: 42, height: 42)
                    .background(tint.opacity(0.14), in: .rect(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 4) {
                    Text(value).font(.system(size: 30, weight: .semibold, design: .rounded))
                    Text(title).font(.headline)
                    Text(detail).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }
}

struct URLCopyButton: View {
    let url: URL
    @State private var copied = false

    var body: some View {
        Button {
            guard !copied else { return }
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(url.absoluteString, forType: .string)
            withAnimation(.snappy) { copied = true }
            Task {
                try? await Task.sleep(for: .seconds(1.5))
                withAnimation(.snappy) { copied = false }
            }
        } label: {
            Label(copied ? "已拷贝" : "拷贝地址",
                  systemImage: copied ? "checkmark.circle.fill" : "doc.on.doc")
                .contentTransition(.symbolEffect(.replace))
        }
        .buttonStyle(.bordered)
        .tint(copied ? .green : .accentColor)
    }
}

/// Inline, editable preview of a single module's converted result. Replaces the
/// old preview window; lives in the detail pane's “预览” tab.
struct ModulePreviewPane: View {
    @Environment(AppModel.self) private var model
    let module: RelayModule
    let showsFindBar: Bool
    @State private var text = ""
    @State private var savedText = ""
    @State private var isLoading = true
    @State private var isWriting = false
    @State private var isEditing = false
    @State private var errorMessage: String?
    @State private var showsComparison = false
    @State private var searchText = ""
    @State private var searchCommand = CodeSearchCommand()
    @State private var searchResult = CodeSearchResult()

    private var currentModule: RelayModule {
        model.modules.first(where: { $0.id == module.id }) ?? module
    }

    var body: some View {
        VStack(spacing: 0) {
            if currentModule.hasOverrideConflict {
                HStack(spacing: 10) {
                    Label("上游内容已变化，请确认本地编辑", systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                    Spacer()
                    Button("比较…") { showsComparison = true }
                    Button("保留本地编辑") {
                        Task { await model.acceptOverrideConflict(moduleID: module.id) }
                    }
                }
                .padding(10)
                .background(.orange.opacity(0.08))
                Divider()
            }
            ZStack(alignment: .top) {
                ModuleCodeTextView(
                    text: $text,
                    isEditable: showsFindBar && isEditing && !isLoading,
                    isInteractive: showsFindBar,
                    onActivate: showsFindBar ? { isEditing = true } : nil,
                    modules: [module],
                    selectedModuleID: module.id,
                    searchQuery: showsFindBar ? searchText : "",
                    searchCommand: searchCommand,
                    searchResult: $searchResult,
                    topContentInset: showsFindBar ? 72 : 16
                )
                .ignoresSafeArea(.container, edges: .top)

                if showsFindBar {
                    CodePreviewSearchBar(
                        query: $searchText,
                        result: searchResult,
                        onNavigate: navigateSearch
                    )
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                }
            }

            Divider()
            HStack(spacing: 12) {
                Button("恢复") { restore() }
                    .disabled(!isEditing || isWriting || isLoading)
                if !isLoading, text != savedText {
                    Text("有尚未写入的修改")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                Button("保存") { write() }
                    .keyboardShortcut("s", modifiers: .command)
                    .buttonStyle(.borderedProminent)
                    .disabled(!isEditing || isWriting || isLoading || text == savedText)
            }
            .padding(12)
        }
        .task(id: "\(module.id.uuidString)-\(currentModule.contentHash ?? "pending")") { await load() }
        .onChange(of: showsFindBar) { _, isActive in
            if !isActive { isEditing = false }
        }
        .alert("无法完成操作", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("好", role: .cancel) { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
        .sheet(isPresented: $showsComparison) {
            OverrideComparisonView(module: currentModule)
                .environment(model)
        }
    }

    private func navigateSearch(_ direction: CodeSearchDirection) {
        searchCommand = CodeSearchCommand(serial: searchCommand.serial + 1, direction: direction)
    }

    private func load() async {
        isLoading = true
        defer { isLoading = false }
        guard await model.hasPreviewContent(for: module) else {
            text = ""
            savedText = ""
            errorMessage = nil
            return
        }
        do {
            let content = try await model.previewContent(for: module)
            text = content
            savedText = content
        } catch {
            errorMessage = "无法预览转换结果：\(error.localizedDescription)"
        }
    }

    private func write() {
        isWriting = true
        Task {
            defer { isWriting = false }
            do {
                try await model.savePreviewContent(text, for: module)
                savedText = text
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    private func restore() {
        isWriting = true
        Task {
            defer { isWriting = false }
            do {
                let restored = try await model.restorePreviewContent(for: module)
                text = restored
                savedText = restored
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

private struct OverrideComparisonView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let module: RelayModule
    @State private var upstream = ""
    @State private var local = ""
    @State private var errorMessage: String?

    var body: some View {
        RelaySheet(title: "上游与本地编辑", titleInset: 10) {
            HSplitView {
                comparisonColumn("最新上游", text: upstream)
                comparisonColumn("当前本地编辑", text: local)
            }
        } actions: {
            Spacer()
            Button("完成") { dismiss() }.keyboardShortcut(.defaultAction)
        }
        .frame(minWidth: 920, minHeight: 560)
        .task {
            do {
                async let upstreamValue = model.convertedPreviewContent(for: module)
                async let localValue = model.previewContent(for: module)
                (upstream, local) = try await (upstreamValue, localValue)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
        .alert("无法载入比较", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) { Button("好", role: .cancel) {} } message: { Text(errorMessage ?? "") }
    }

    private func comparisonColumn(_ title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).font(.caption.weight(.semibold)).padding(10)
            Divider()
            ScrollView([.horizontal, .vertical]) {
                Text(text)
                    .font(.system(size: 12, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .padding(12)
            }
        }
    }
}

/// Inline, read-only preview of the merged final module.
struct CombinedPreviewPane: View {
    @Environment(AppModel.self) private var model
    let platform: RelayPlatform
    let showsFindBar: Bool
    @State private var text = ""
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var searchText = ""
    @State private var searchCommand = CodeSearchCommand()
    @State private var searchResult = CodeSearchResult()

    private var enabledModules: [RelayModule] {
        model.settings.modules(for: platform, globalModules: model.modules).filter(\.isEnabled)
    }

    private var reloadToken: String {
        enabledModules.map { "\($0.id.uuidString)-\($0.contentHash ?? "")" }.joined()
    }

    var body: some View {
        ZStack(alignment: .top) {
            ModuleCodeTextView(
                text: .constant(text),
                isEditable: false,
                isInteractive: showsFindBar,
                onActivate: nil,
                modules: enabledModules,
                selectedModuleID: nil,
                searchQuery: showsFindBar ? searchText : "",
                searchCommand: searchCommand,
                searchResult: $searchResult,
                topContentInset: showsFindBar ? 72 : 16
            )
            .ignoresSafeArea(.container, edges: .top)

            if showsFindBar {
                CodePreviewSearchBar(
                    query: $searchText,
                    result: searchResult,
                    onNavigate: navigateSearch
                )
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
            }
        }
        .overlay {
            if !isLoading, text.isEmpty {
                ContentUnavailableView("没有可预览的内容", systemImage: "doc.text.magnifyingglass")
            }
        }
        .task(id: reloadToken) { await load() }
        .alert("无法完成操作", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("好", role: .cancel) { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private func navigateSearch(_ direction: CodeSearchDirection) {
        searchCommand = CodeSearchCommand(serial: searchCommand.serial + 1, direction: direction)
    }

    private func load() async {
        isLoading = true
        defer { isLoading = false }
        guard !enabledModules.isEmpty, await model.hasCombinedPreviewContent(platform: platform) else {
            text = ""
            errorMessage = nil
            return
        }
        do {
            text = try await model.combinedPreviewContent(platform: platform)
        } catch {
            errorMessage = "无法预览最终模块：\(error.localizedDescription)"
        }
    }
}

private enum CodeSearchDirection: Equatable {
    case previous
    case next
}

private struct CodeSearchCommand: Equatable {
    var serial = 0
    var direction: CodeSearchDirection = .next
}

private struct CodeSearchResult: Equatable {
    var current = 0
    var count = 0
}

private struct CodePreviewSearchBar: View {
    @Binding var query: String
    let result: CodeSearchResult
    let onNavigate: (CodeSearchDirection) -> Void

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.secondary)

                TextField("搜索", text: $query).multilineTextAlignment(.leading)
                    .textFieldStyle(.plain)
                    .font(.callout)
                    .lineLimit(1)
                    .onSubmit { onNavigate(.next) }

                if !query.isEmpty {
                    Text(result.count == 0 ? "无结果" : "\(result.current)/\(result.count)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .fixedSize()

                    Button {
                        query = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .symbolRenderingMode(.hierarchical)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 36)
            .frame(maxWidth: .infinity)
            .contentShape(Capsule())
            .glassEffect(.regular.interactive(), in: Capsule())
            .overlay {
                Capsule()
                    .stroke(Color(nsColor: .separatorColor).opacity(0.18), lineWidth: 1)
            }

            HStack(spacing: 0) {
                Button { onNavigate(.previous) } label: {
                    Image(systemName: "chevron.up")
                        .frame(width: 30, height: 30)
                }
                .disabled(result.count == 0)

                Button { onNavigate(.next) } label: {
                    Image(systemName: "chevron.down")
                        .frame(width: 30, height: 30)
                }
                .disabled(result.count == 0)
            }
            .padding(.horizontal, 3)
            .frame(height: 36)
            .glassEffect(.regular.interactive(), in: Capsule())
            .overlay {
                Capsule()
                    .stroke(Color(nsColor: .separatorColor).opacity(0.18), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct ModuleCodeTextView: NSViewRepresentable {
    @Binding var text: String
    let isEditable: Bool
    let isInteractive: Bool
    let onActivate: (() -> Void)?
    let modules: [RelayModule]
    let selectedModuleID: UUID?
    let searchQuery: String
    let searchCommand: CodeSearchCommand
    @Binding var searchResult: CodeSearchResult
    let topContentInset: CGFloat

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder
        scrollView.drawsBackground = true
        scrollView.backgroundColor = .textBackgroundColor

        let textView = ActivatingTextView()
        textView.onActivate = onActivate
        textView.delegate = context.coordinator
        textView.isRichText = false
        textView.isEditable = isEditable
        textView.isSelectable = isInteractive
        textView.allowsUndo = true
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.lineFragmentPadding = 0
        textView.textContainerInset = NSSize(width: 18, height: topContentInset)
        textView.string = text
        scrollView.documentView = textView
        context.coordinator.textView = textView
        context.coordinator.applyHighlighting(modules: modules, selectedModuleID: selectedModuleID)
        _ = context.coordinator.needsHighlight(text: text, selectedModuleID: selectedModuleID)
        context.coordinator.updateSearch(
            query: searchQuery,
            command: searchCommand,
            result: $searchResult
        )
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let textView = scrollView.documentView as? ActivatingTextView else { return }
        textView.isEditable = isEditable
        textView.isSelectable = isInteractive
        textView.onActivate = onActivate
        if textView.textContainerInset.height != topContentInset {
            textView.textContainerInset = NSSize(width: 18, height: topContentInset)
        }
        if textView.string != text {
            context.coordinator.isApplyingUpdate = true
            textView.string = text
            context.coordinator.isApplyingUpdate = false
        }
        // Re-highlighting runs several regex passes over the whole document; only
        // do it when the text or selection actually changed, so unrelated SwiftUI
        // updates (e.g. switching the detail tab) don't trigger a costly re-scan.
        if context.coordinator.needsHighlight(text: textView.string, selectedModuleID: selectedModuleID) {
            context.coordinator.applyHighlighting(modules: modules, selectedModuleID: selectedModuleID)
        }
        context.coordinator.scrollToSelectedModule(selectedModuleID, modules: modules)
        context.coordinator.updateSearch(
            query: searchQuery,
            command: searchCommand,
            result: $searchResult
        )
    }

    private final class ActivatingTextView: NSTextView {
        var onActivate: (() -> Void)?

        override func mouseDown(with event: NSEvent) {
            if !isEditable, isSelectable, onActivate != nil {
                // Enable editing before AppKit processes the click so the first
                // click places the insertion point and accepts text immediately.
                isEditable = true
                onActivate?()
            }
            super.mouseDown(with: event)
        }
    }

    @MainActor
    final class Coordinator: NSObject, NSTextViewDelegate {
        @Binding private var text: String
        weak var textView: NSTextView?
        var isApplyingUpdate = false
        private var lastSelectedModuleID: UUID?
        private var lastHighlightedText: String?
        private var lastHighlightedSelection: UUID?
        private var lastSearchQuery = ""
        private var lastSearchedText = ""
        private var lastSearchCommandSerial = 0
        private var searchRanges: [NSRange] = []
        private var selectedSearchIndex: Int?

        init(text: Binding<String>) {
            _text = text
        }

        /// Returns true (and records the new state) when the text or selection
        /// changed since the last highlight pass; false when nothing changed.
        func needsHighlight(text: String, selectedModuleID: UUID?) -> Bool {
            guard lastHighlightedText != text || lastHighlightedSelection != selectedModuleID else {
                return false
            }
            lastHighlightedText = text
            lastHighlightedSelection = selectedModuleID
            return true
        }

        func textDidChange(_ notification: Notification) {
            guard !isApplyingUpdate, let textView else { return }
            text = textView.string
        }

        func updateSearch(
            query: String,
            command: CodeSearchCommand,
            result: Binding<CodeSearchResult>
        ) {
            guard let textView else { return }

            if query != lastSearchQuery || textView.string != lastSearchedText {
                lastSearchQuery = query
                lastSearchedText = textView.string
                searchRanges = ranges(of: query, in: textView.string)
                selectedSearchIndex = searchRanges.isEmpty ? nil : 0
                revealSelectedSearchRange(in: textView)
                publishSearchResult(to: result)
            }

            guard command.serial != lastSearchCommandSerial else { return }
            lastSearchCommandSerial = command.serial
            guard !searchRanges.isEmpty else {
                publishSearchResult(to: result)
                return
            }

            let current = selectedSearchIndex ?? 0
            switch command.direction {
            case .previous:
                selectedSearchIndex = (current - 1 + searchRanges.count) % searchRanges.count
            case .next:
                selectedSearchIndex = (current + 1) % searchRanges.count
            }
            revealSelectedSearchRange(in: textView)
            publishSearchResult(to: result)
        }

        private func ranges(of query: String, in text: String) -> [NSRange] {
            guard !query.isEmpty else { return [] }
            let source = text as NSString
            var results: [NSRange] = []
            var searchRange = NSRange(location: 0, length: source.length)
            while searchRange.length > 0 {
                let match = source.range(of: query, options: [.caseInsensitive], range: searchRange)
                guard match.location != NSNotFound else { break }
                results.append(match)
                let nextLocation = NSMaxRange(match)
                guard nextLocation < source.length else { break }
                searchRange = NSRange(location: nextLocation, length: source.length - nextLocation)
            }
            return results
        }

        private func revealSelectedSearchRange(in textView: NSTextView) {
            guard let selectedSearchIndex, searchRanges.indices.contains(selectedSearchIndex) else { return }
            let range = searchRanges[selectedSearchIndex]
            textView.setSelectedRange(range)
            textView.scrollRangeToVisible(range)
            textView.showFindIndicator(for: range)
        }

        private func publishSearchResult(to binding: Binding<CodeSearchResult>) {
            let value = CodeSearchResult(
                current: selectedSearchIndex.map { $0 + 1 } ?? 0,
                count: searchRanges.count
            )
            guard binding.wrappedValue != value else { return }
            DispatchQueue.main.async {
                binding.wrappedValue = value
            }
        }

        func applyHighlighting(modules: [RelayModule], selectedModuleID: UUID?) {
            guard let textStorage = textView?.textStorage else { return }
            let string = textStorage.string
            let fullRange = NSRange(location: 0, length: (string as NSString).length)
            guard fullRange.length > 0 else { return }

            textStorage.beginEditing()
            textStorage.setAttributes([
                .font: NSFont.monospacedSystemFont(ofSize: 13, weight: .regular),
                .foregroundColor: NSColor.labelColor,
                .backgroundColor: NSColor.clear,
            ], range: fullRange)

            apply(pattern: #"^(?:#|//|;).*$"#, options: [.anchorsMatchLines], attributes: [
                .foregroundColor: NSColor.secondaryLabelColor,
            ], to: textStorage)
            apply(pattern: #"^\[[^\n]+\]$"#, options: [.anchorsMatchLines], attributes: [
                .foregroundColor: NSColor.systemPurple,
                .font: NSFont.monospacedSystemFont(ofSize: 13, weight: .semibold),
            ], to: textStorage)
            apply(pattern: #"^#![^\n]*"#, options: [.anchorsMatchLines], attributes: [
                .foregroundColor: NSColor.systemTeal,
            ], to: textStorage)
            apply(pattern: #"https?://[^\s,\"]+"#, attributes: [
                .foregroundColor: NSColor.systemOrange,
            ], to: textStorage)

            applyModuleColors(
                modules: modules,
                selectedModuleID: selectedModuleID,
                textStorage: textStorage
            )
            textStorage.endEditing()
        }

        func scrollToSelectedModule(_ id: UUID?, modules: [RelayModule]) {
            guard let id, id != lastSelectedModuleID, let textView,
                  let module = modules.first(where: { $0.id == id }) else { return }
            lastSelectedModuleID = id
            let key = ModuleMerger.toggleKey(for: module)
            let nsString = textView.string as NSString
            var range = nsString.range(of: "%\(key)%")
            if range.location == NSNotFound { range = nsString.range(of: key) }
            if range.location != NSNotFound {
                textView.scrollRangeToVisible(range)
                textView.setSelectedRange(range)
            }
        }

        private func applyModuleColors(
            modules: [RelayModule],
            selectedModuleID: UUID?,
            textStorage: NSTextStorage
        ) {
            let palette: [NSColor] = [.systemBlue, .systemPurple, .systemOrange, .systemGreen, .systemPink, .systemTeal]
            let colors = Dictionary(uniqueKeysWithValues: modules.enumerated().map {
                (ModuleMerger.toggleKey(for: $0.element), palette[$0.offset % palette.count])
            })
            let selectedKey = selectedModuleID
                .flatMap { id in modules.first(where: { $0.id == id }) }
                .map { ModuleMerger.toggleKey(for: $0) }
            for (key, color) in colors {
                apply(
                    pattern: "^%\(NSRegularExpression.escapedPattern(for: key))%.*$",
                    options: [.anchorsMatchLines],
                    attributes: [
                        .foregroundColor: color,
                        .backgroundColor: color.withAlphaComponent(key == selectedKey ? 0.16 : 0.06),
                    ],
                    to: textStorage
                )
            }
        }

        private func apply(
            pattern: String,
            options: NSRegularExpression.Options = [],
            attributes: [NSAttributedString.Key: Any],
            to textStorage: NSTextStorage
        ) {
            guard let expression = try? NSRegularExpression(pattern: pattern, options: options) else { return }
            let string = textStorage.string
            let range = NSRange(location: 0, length: (string as NSString).length)
            for match in expression.matches(in: string, range: range) {
                textStorage.addAttributes(attributes, range: match.range)
            }
        }
    }
}


/// Single owner of sheet chrome. Do not wrap this in NavigationStack or attach
/// navigationTitle/toolbars: macOS would reserve a second title/action region.
struct RelaySheet<Content: View, Actions: View>: View {
    let title: String
    var titleInset: CGFloat = 30
    @ViewBuilder var content: Content
    @ViewBuilder var actions: Actions
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        VStack(spacing: 0) {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, titleInset)
                .padding(.vertical, 18)
            separator
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .scrollEdgeEffectHidden()
            separator
            HStack(spacing: 12) { actions }
                .controlSize(.regular)
                .buttonStyle(.bordered)
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
        }
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private var separator: some View {
        Rectangle()
            .fill(Color(nsColor: .separatorColor))
            .frame(height: 1 / displayScale)
            .accessibilityHidden(true)
    }
}

extension View {
    func relaySheetForm() -> some View {
        self.formStyle(.grouped)
            .textFieldStyle(.roundedBorder)
            .scrollEdgeEffectHidden()
    }
}


/// Keep the label outside TextField so grouped Form cannot apply its trailing
/// value layout to the editable text or placeholder.
struct RelayInputRow<Content: View>: View {
    let title: String
    var stacked = false
    var inputWidth: CGFloat = 240
    @ViewBuilder var content: Content

    var body: some View {
        if stacked {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                input
            }
        } else {
            HStack(spacing: 16) {
                Text(title)
                Spacer(minLength: 0)
                input.frame(maxWidth: inputWidth)
            }
        }
    }

    private var input: some View {
        content
            .labelsHidden()
            .textFieldStyle(.roundedBorder)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct RelayTextField: View {
    let title: String
    @Binding var text: String
    var prompt: Text?
    var stacked: Bool

    init(_ title: String, text: Binding<String>, prompt: Text? = nil, stacked: Bool = false) {
        self.title = title
        self._text = text
        self.prompt = prompt
        self.stacked = stacked
    }

    var body: some View {
        RelayInputRow(title: title, stacked: stacked) {
            TextField(title, text: $text, prompt: prompt)
                .multilineTextAlignment(.leading)
                .accessibilityLabel(title)
        }
    }
}

struct RelayKeywordListEditor: View {
    let title: String
    let prompt: String
    @Binding var keywords: [String]
    var caseSensitive = false
    @State private var pendingKeyword = ""

    private var visibleKeywords: [String] {
        var seen = Set<String>()
        return keywords.filter { seen.insert(caseSensitive ? $0 : $0.lowercased()).inserted }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            RelayInputRow(title: title) {
                HStack(spacing: 6) {
                    TextField("", text: $pendingKeyword, prompt: Text(prompt)).multilineTextAlignment(.leading)
                        .labelsHidden()
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .onSubmit(addKeyword)
                    Button("添加", systemImage: "plus", action: addKeyword)
                        .labelStyle(.iconOnly)
                        .disabled(pendingKeyword.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .frame(maxWidth: 300)
            }
            if !visibleKeywords.isEmpty {
                ScrollView(.horizontal) {
                    HStack(spacing: 6) {
                        ForEach(visibleKeywords, id: \.self) { keyword in
                            HStack(spacing: 4) {
                                Text(keyword)
                                Button {
                                    keywords.removeAll { caseSensitive ? $0 == keyword : $0.caseInsensitiveCompare(keyword) == .orderedSame }
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.secondary)
                                }
                                .buttonStyle(.borderless)
                                .accessibilityLabel("移除关键词 \(keyword)")
                            }
                            .padding(.leading, 8)
                            .padding(.trailing, 5)
                            .padding(.vertical, 4)
                            .background(.quaternary, in: Capsule())
                        }
                    }
                }
                .scrollIndicators(.hidden)
            }
        }
    }

    private func addKeyword() {
        let keyword = pendingKeyword.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !keyword.isEmpty,
              !keywords.contains(where: { caseSensitive ? $0 == keyword : $0.caseInsensitiveCompare(keyword) == .orderedSame }) else { return }
        keywords.append(keyword)
        pendingKeyword = ""
    }
}
