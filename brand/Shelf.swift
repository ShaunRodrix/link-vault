import Cocoa
import WebKit

final class Del: NSObject, NSApplicationDelegate, WKUIDelegate, WKNavigationDelegate, WKDownloadDelegate {
  var win: NSWindow!

  func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

  func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
    if !flag { win?.makeKeyAndOrderFront(nil) }
    return true
  }

  // Import: file picker for hidden <input type="file">
  func webView(_ webView: WKWebView, runOpenPanelWith parameters: WKOpenPanelParameters,
               initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping ([URL]?) -> Void) {
    let panel = NSOpenPanel()
    panel.canChooseFiles = true
    panel.canChooseDirectories = false
    panel.allowsMultipleSelection = parameters.allowsMultipleSelection
    panel.beginSheetModal(for: win) { result in
      completionHandler(result == .OK ? panel.urls : nil)
    }
  }

  // Links: window.open / target=_blank → default browser (WKWebView drops them otherwise)
  func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
               for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
    if let url = navigationAction.request.url, url.scheme == "http" || url.scheme == "https" {
      NSWorkspace.shared.open(url)
    }
    return nil
  }

  // Export: <a download> → save panel
  func webView(_ webView: WKWebView, navigationResponse: WKNavigationResponse,
               didBecome download: WKDownload, completionHandler: @escaping () -> Void) {
    download.delegate = self
    completionHandler()
  }

  func download(_ download: WKDownload, decideDestinationUsing response: URLResponse,
                suggestedFilename: String, completionHandler: @escaping (URL?) -> Void) {
    let panel = NSSavePanel()
    panel.nameFieldStringValue = suggestedFilename
    panel.beginSheetModal(for: win) { result in
      completionHandler(result == .OK ? panel.url : nil)
    }
  }

  func downloadDidFinish(_ download: WKDownload) { }

  func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
               initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
    let a = NSAlert(); a.messageText = message; a.runModal(); completionHandler()
  }

  func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
               initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
    let a = NSAlert(); a.messageText = message
    a.addButton(withTitle: "OK"); a.addButton(withTitle: "Cancel")
    completionHandler(a.runModal() == .alertFirstButtonReturn)
  }

  func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String,
               defaultText: String?, initiatedByFrame frame: WKFrameInfo,
               completionHandler: @escaping (String?) -> Void) {
    let a = NSAlert(); a.messageText = prompt
    let input = NSTextField(frame: NSRect(x: 0, y: 0, width: 240, height: 24))
    input.stringValue = defaultText ?? ""
    a.accessoryView = input
    a.addButton(withTitle: "OK"); a.addButton(withTitle: "Cancel")
    a.runModal(); completionHandler(input.stringValue)
  }
}

// JS ↔ shell bridge: the page hands over its store on every save; the shell
// keeps ~/Documents/shelf-backup.json current and merges it back at launch.
final class ShelfSync: NSObject, WKScriptMessageHandler {
  weak var web: WKWebView?
  private let path = FileManager.default.homeDirectoryForCurrentUser
    .appendingPathComponent("Documents/ui ux library/ShelfJson/shelf-backup.json")
  private var dirSource: DispatchSourceFileSystemObject?

  // live sync: watch the folder so saves made in Chrome appear in the running app
  func startWatching() {
    let dir = path.deletingLastPathComponent().path
    let fd = open(dir, O_EVTONLY)
    guard fd >= 0 else { return }
    let source = DispatchSource.makeFileSystemObjectSource(fileDescriptor: fd, eventMask: .write, queue: .main)
    source.setEventHandler { [weak self] in self?.debouncedPull() }
    source.setCancelHandler { close(fd) }
    source.resume()
    dirSource = source
  }

  private func debouncedPull() {
    NSObject.cancelPreviousPerformRequests(withTarget: self, selector: #selector(pullNow), object: nil)
    perform(#selector(pullNow), with: nil, afterDelay: 0.3)
  }

  @objc private func pullNow() { pull() }

  private func pull() {
    // "null" when the file doesn't exist yet → page pushes its store and creates the file
    let data = (try? Data(contentsOf: path)) ?? Data("null".utf8)
    let b64 = data.base64EncodedString()
    web?.evaluateJavaScript("window.__shelfSyncPull('\(b64)')", completionHandler: nil)
  }

  func userContentController(_ userContentController: WKUserContentController,
                             didReceive message: WKScriptMessage) {
    guard let body = message.body as? [String: Any],
          let type = body["type"] as? String else { return }
    if type == "save", let json = body["data"] as? String {
      try? json.write(to: path, atomically: true, encoding: .utf8)
    } else if type == "pull" {
      pull()
    }
  }
}

let app = NSApplication.shared
app.setActivationPolicy(.regular)

// Menu bar — macOS routes ⌘C/⌘V/⌘X/⌘Z/⌘A through Edit-menu actions;
// without an Edit menu those shortcuts never reach the web view.
let menu = NSMenu()

let appItem = NSMenuItem()
menu.addItem(appItem)
let appMenu = NSMenu()
appMenu.addItem(NSMenuItem(title: "Quit Shelf", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
appItem.submenu = appMenu

let editItem = NSMenuItem()
menu.addItem(editItem)
let editMenu = NSMenu(title: "Edit")
editMenu.addItem(NSMenuItem(title: "Undo", action: Selector(("undo:")), keyEquivalent: "z"))
editMenu.addItem(NSMenuItem(title: "Redo", action: Selector(("redo:")), keyEquivalent: "Z"))
editMenu.addItem(NSMenuItem.separator())
editMenu.addItem(NSMenuItem(title: "Cut", action: Selector(("cut:")), keyEquivalent: "x"))
editMenu.addItem(NSMenuItem(title: "Copy", action: Selector(("copy:")), keyEquivalent: "c"))
editMenu.addItem(NSMenuItem(title: "Paste", action: Selector(("paste:")), keyEquivalent: "v"))
editMenu.addItem(NSMenuItem(title: "Select All", action: Selector(("selectAll:")), keyEquivalent: "a"))
editItem.submenu = editMenu

let winItem = NSMenuItem()
menu.addItem(winItem)
let winMenu = NSMenu(title: "Window")
winMenu.addItem(NSMenuItem(title: "Minimize", action: Selector(("performMiniaturize:")), keyEquivalent: "m"))
winMenu.addItem(NSMenuItem(title: "Close", action: Selector(("performClose:")), keyEquivalent: "w"))
winItem.submenu = winMenu

app.mainMenu = menu

let win = NSWindow(
  contentRect: NSRect(x: 0, y: 0, width: 1280, height: 860),
  styleMask: [.titled, .closable, .miniaturizable, .resizable],
  backing: .buffered, defer: false)
win.title = "Shelf"
win.minSize = NSSize(width: 720, height: 480)
win.center()
win.titlebarAppearsTransparent = false

// find the live app code: project folder first, then beside the bundle, then Resources
let fm = FileManager.default
var root = Bundle.main.bundleURL.deletingLastPathComponent()
var index = root.appendingPathComponent("index.html")
let candidates = [
  "/Users/shaun/Documents/SHAUNPROJECTS/Mystuff/index.html",
  root.appendingPathComponent("index.html").path,
  Bundle.main.resourceURL?.appendingPathComponent("index.html").path ?? "",
]
if let hit = candidates.first(where: { !($0.isEmpty) && fm.fileExists(atPath: $0) }) {
  index = URL(fileURLWithPath: hit)
  root = index.deletingLastPathComponent()
}

let config = WKWebViewConfiguration()
config.preferences.setValue(true, forKey: "developerExtrasEnabled")

let sync = ShelfSync()
config.userContentController.add(sync, name: "shelfBridge")

let web = WKWebView(frame: NSRect(x: 0, y: 0, width: 1280, height: 860), configuration: config)
web.autoresizingMask = [.width, .height]
win.contentView = web
sync.web = web
sync.startWatching()

let del = Del()
del.win = win
app.delegate = del
web.uiDelegate = del
web.navigationDelegate = del

if let iconPath = Bundle.main.path(forResource: "Shelf", ofType: "icns"),
   let icon = NSImage(contentsOfFile: iconPath) {
  app.applicationIconImage = icon
}

win.makeKeyAndOrderFront(nil)
app.activate(ignoringOtherApps: true)
web.loadFileURL(index, allowingReadAccessTo: root)
app.run()
