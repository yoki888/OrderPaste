import SwiftUI
import UserNotifications

@main
struct OrderPasteApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // 1. 建立選單欄項目
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem.button {
            // 使用 SF Symbol 圖示 (SF Symbol for "line sorting")
            button.image = NSImage(systemSymbolName: "list.bullet.indent", accessibilityDescription: "OrderPaste")
        }
        
        setupMenu()
        requestNotificationPermission()
        
        // 2. 程式啟動時自動讀取剪貼簿並進行排序 (預設升冪)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.sortAscending()
        }
    }
    
    func setupMenu() {
        let menu = NSMenu()
        
        menu.addItem(NSMenuItem(title: "按行排序 (升冪)", action: #selector(sortAscending), keyEquivalent: "s"))
        menu.addItem(NSMenuItem(title: "按行排序 (降冪)", action: #selector(sortDescending), keyEquivalent: "S"))
        
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "關於 OrderPaste", action: #selector(aboutApp), keyEquivalent: ""))
        menu.addItem(NSMenuItem(title: "結束", action: #selector(quitApp), keyEquivalent: "q"))
        
        statusItem.menu = menu
    }
    
    @objc func sortAscending() {
        ClipboardManager.shared.sortClipboard(order: .ascending)
    }
    
    @objc func sortDescending() {
        ClipboardManager.shared.sortClipboard(order: .descending)
    }
    
    @objc func aboutApp() {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.orderFrontStandardAboutPanel(nil)
    }
    
    @objc func quitApp() {
        NSApplication.shared.terminate(nil)
    }
    
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }
}
