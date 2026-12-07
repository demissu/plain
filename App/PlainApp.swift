import SwiftUI
import UniformTypeIdentifiers
import AppKit

struct PlainDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.plainText] }
    static var writableContentTypes: [UTType] { [.plainText] }
    var text = ""
    init() {}
    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents, let value = String(data: data, encoding: .utf8) else { throw CocoaError(.fileReadInapplicableStringEncoding) }
        text = value
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper { FileWrapper(regularFileWithContents: Data(text.utf8)) }
}

@main struct PlainApp: App {
    @NSApplicationDelegateAdaptor(PlainDelegate.self) var delegate
    var body: some Scene {
        DocumentGroup(newDocument: PlainDocument()) { file in
            Editor(document: file.$document)
        }
        .commands {
            CommandMenu("Editor") {
                Button("Find and Replace") {
                    let item = NSMenuItem()
                    item.tag = NSTextFinder.Action.showReplaceInterface.rawValue
                    NSApp.sendAction(#selector(NSTextView.performFindPanelAction(_:)), to: nil, from: item)
                }.keyboardShortcut("f", modifiers: [.command, .option])
                Button("Merge All Windows into Tabs") {
                    NSApp.keyWindow?.mergeAllWindows(nil)
                }
                Divider()
                Button("Increase Font Size") { changeFont(1) }.keyboardShortcut("+", modifiers: .command)
                Button("Decrease Font Size") { changeFont(-1) }.keyboardShortcut("-", modifiers: .command)
                Button("Reset Font Size") { UserDefaults.standard.set(14.0, forKey: "fontSize") }.keyboardShortcut("0", modifiers: .command)
            }
        }
        Settings { Preferences() }
    }
}
private func changeFont(_ delta: Double) {
    let defaults = UserDefaults.standard
    let current = defaults.object(forKey: "fontSize") as? Double ?? 14
    defaults.set(min(28, max(10, current + delta)), forKey: "fontSize")
}
final class PlainDelegate: NSObject, NSApplicationDelegate {
    func applicationWillFinishLaunching(_ notification: Notification) {
        NSWindow.allowsAutomaticWindowTabbing = true
    }
}
struct Preferences: View {
    @AppStorage("fontSize") var size = 14.0
    @AppStorage("wrap") var wrap = true
    @AppStorage("lineNumbers") var lineNumbers = false
    @AppStorage("theme") var theme = "System"
    var body: some View {
        Form {
            Slider(value: $size, in: 10...28, step: 1) { Text("Font size: \(Int(size))") }
            Toggle("Wrap lines", isOn: $wrap)
            Toggle("Line numbers", isOn: $lineNumbers)
            Picker("Appearance", selection: $theme) { ForEach(["System", "Light", "Dark"], id: \.self) { Text($0) } }
        }.padding(24).frame(width: 360)
    }
}
struct Editor: View {
    @Binding var document: PlainDocument
    @AppStorage("fontSize") var size = 14.0
    @AppStorage("wrap") var wrap = true
    @AppStorage("lineNumbers") var lineNumbers = false
    @AppStorage("theme") var theme = "System"
    @Environment(\.colorScheme) var scheme
    @State var position = "Ln 1, Col 1"
    var body: some View {
        VStack(spacing: 0) {
            NativeEditor(text: $document.text, position: $position, size: size, wrap: wrap, lineNumbers: lineNumbers)
            Divider()
            HStack(spacing: 18) {
                Text("Plain Text"); Text("UTF-8"); Text("\(document.text.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: .newlines).count) lines")
                Spacer(); Text("\(document.text.count) chars"); Text(position)
            }.font(.system(size: 11, design: .monospaced)).foregroundStyle(.secondary).padding(10)
        }.frame(minWidth: 420, minHeight: 280)
        .background(scheme == .dark ? Color(white: 0.09) : Color(red: 0.973, green: 0.969, blue: 0.957))
        .preferredColorScheme(theme == "Dark" ? .dark : theme == "Light" ? .light : nil)
    }
}
struct NativeEditor: NSViewRepresentable {
    @Binding var text: String
    @Binding var position: String
    var size: Double
    var wrap: Bool
    var lineNumbers: Bool
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    func makeNSView(context: Context) -> NSScrollView {
        let scroll = NSTextView.scrollableTextView()
        guard let view = scroll.documentView as? NSTextView else { return scroll }
        view.isRichText = false; view.importsGraphics = false; view.allowsUndo = true
        view.isAutomaticQuoteSubstitutionEnabled = false; view.isAutomaticDashSubstitutionEnabled = false
        view.isAutomaticTextReplacementEnabled = false; view.isAutomaticSpellingCorrectionEnabled = false
        view.usesFindBar = true; view.isIncrementalSearchingEnabled = true
        view.drawsBackground = false; scroll.drawsBackground = false
        view.textContainerInset = NSSize(width: 24, height: 20)
        view.string = text; view.delegate = context.coordinator
        scroll.verticalRulerView = LineRuler(textView: view, scrollView: scroll)
        scroll.hasVerticalRuler = true
        scroll.rulersVisible = lineNumbers
        scroll.contentView.postsBoundsChangedNotifications = true
        context.coordinator.observe(scroll)
        return scroll
    }
    func updateNSView(_ scroll: NSScrollView, context: Context) {
        context.coordinator.parent = self
        guard let view = scroll.documentView as? NSTextView else { return }
        if view.string != text { view.string = text }
        scroll.rulersVisible = lineNumbers
        scroll.verticalRulerView?.needsDisplay = true
        view.font = NSFont(name: "GeistMono-Regular", size: size) ?? NSFont.monospacedSystemFont(ofSize: size, weight: .regular)
        view.textColor = .labelColor; view.insertionPointColor = .labelColor
        scroll.hasHorizontalScroller = !wrap
        view.isHorizontallyResizable = !wrap
        view.autoresizingMask = wrap ? [.width] : []
        view.textContainer?.widthTracksTextView = wrap
        view.textContainer?.containerSize = NSSize(width: wrap ? max(scroll.contentSize.width, 1) : CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
    }
    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: NativeEditor
        private var observer: NSObjectProtocol?
        func observe(_ scroll: NSScrollView) {
            observer = NotificationCenter.default.addObserver(forName: NSView.boundsDidChangeNotification, object: scroll.contentView, queue: .main) { [weak scroll] _ in
                scroll?.verticalRulerView?.needsDisplay = true
            }
        }
        deinit { if let observer = observer { NotificationCenter.default.removeObserver(observer) } }
        init(_ parent: NativeEditor) { self.parent = parent }
        func textDidChange(_ notification: Notification) {
            if let view = notification.object as? NSTextView { parent.text = view.string; view.enclosingScrollView?.verticalRulerView?.needsDisplay = true }
        }
        func textViewDidChangeSelection(_ notification: Notification) {
            guard let view = notification.object as? NSTextView else { return }
            let prefix = (view.string as NSString).substring(to: min(view.selectedRange().location, (view.string as NSString).length))
            let lines = prefix.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: .newlines)
            let value = "Ln \(lines.count), Col \((lines.last?.count ?? 0) + 1)"
            DispatchQueue.main.async { self.parent.position = value }
        }
    }
}

final class LineRuler: NSRulerView {
    weak var editor: NSTextView?
    init(textView: NSTextView, scrollView: NSScrollView) {
        editor = textView
        super.init(scrollView: scrollView, orientation: .verticalRuler)
        clientView = textView
        ruleThickness = 48
    }
    required init(coder: NSCoder) { super.init(coder: coder) }
    override func drawHashMarksAndLabels(in rect: NSRect) {
        guard let editor = editor, let layout = editor.layoutManager,
              let container = editor.textContainer else { return }
        let source = editor.string as NSString
        let origin = editor.textContainerOrigin
        let attrs: [NSAttributedString.Key: Any] = [.font: NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .regular), .foregroundColor: NSColor.secondaryLabelColor]
        let visible = editor.visibleRect
        let glyphs = layout.glyphRange(forBoundingRect: visible.offsetBy(dx: -origin.x, dy: -origin.y), in: container)
        let chars = layout.characterRange(forGlyphRange: glyphs, actualGlyphRange: nil)
        var index = 0
        var number = 1
        while index < source.length {
            let line = source.lineRange(for: NSRange(location: index, length: 0))
            if index > NSMaxRange(chars) { break }
            if NSMaxRange(line) > chars.location {
                let glyph = layout.glyphIndexForCharacter(at: index)
                let fragment = layout.lineFragmentRect(forGlyphAt: glyph, effectiveRange: nil)
                let point = convert(NSPoint(x: 0, y: fragment.minY + origin.y), from: editor)
                let label = String(number) as NSString
                label.draw(at: NSPoint(x: ruleThickness - label.size(withAttributes: attrs).width - 8, y: point.y), withAttributes: attrs)
            }
            index = NSMaxRange(line)
            number += 1
        }
        if source.length == 0 || editor.string.hasSuffix("\n") || editor.string.hasSuffix("\r") {
            let point = convert(NSPoint(x: 0, y: layout.extraLineFragmentRect.minY + origin.y), from: editor)
            let label = String(number) as NSString
            label.draw(at: NSPoint(x: ruleThickness - label.size(withAttributes: attrs).width - 8, y: point.y), withAttributes: attrs)
        }
    }
}
