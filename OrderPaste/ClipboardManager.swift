import Foundation
import AppKit
import UserNotifications

class ClipboardManager {
    static let shared = ClipboardManager()
    
    enum SortOrder {
        case ascending
        case descending
    }
    
    func sortClipboard(order: SortOrder) {
        let pasteboard = NSPasteboard.general
        
        // 1. 取得剪貼簿內容
        guard let content = pasteboard.string(forType: .string) else {
            sendNotification(title: "排序失敗", body: "剪貼簿中沒有文字內容")
            return
        }
        
        // 2. 按行分割並過濾空行，同時移除前後空白
        let lines = content.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        
        guard !lines.isEmpty else {
            sendNotification(title: "排序完成", body: "內容為空或僅包含空白行")
            return
        }
        
        // 3. 進行排序 (使用 locale-aware 排序以支援中文)
        let sortedLines = lines.sorted { (a, b) -> Bool in
            let keyA = a.components(separatedBy: " - ").dropFirst().joined(separator: " - ")
            let keyB = b.components(separatedBy: " - ").dropFirst().joined(separator: " - ")
            
            // 如果雙方都有 " - "，則比較後面的內容；否則比較原行
            let finalA = keyA.isEmpty ? a : keyA
            let finalB = keyB.isEmpty ? b : keyB
            
            let result = finalA.compare(finalB, options: [.caseInsensitive, .numeric], locale: .current)
            
            if result == .orderedSame {
                // 如果關鍵部分相同，則比較整行以確保穩定性
                return a.compare(b, options: [.caseInsensitive, .numeric], locale: .current) == .orderedAscending
            }
            
            return order == .ascending ? result == .orderedAscending : result == .orderedDescending
        }
        
        // 4. 合併並寫回剪貼簿
        let sortedContent = sortedLines.joined(separator: "\n")
        pasteboard.clearContents()
        pasteboard.setString(sortedContent, forType: .string)
        
        // 5. 顯示最上層彈出訊息
        let count = sortedLines.count
        showAlert(title: "排序完成", message: "已處理 \(count) 行文字 (\(order == .ascending ? "升冪" : "降冪"))")
        
        // 6. 任務完成後自動結束 App
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            NSApplication.shared.terminate(nil)
        }
    }
    
    private func showAlert(title: String, message: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.alertStyle = .informational
        
        // 強制將視窗置於最上層
        NSApp.activate(ignoringOtherApps: true)
        
        // 取得視窗實體
        let window = alert.window
        window.level = .floating // 確保漂浮於所有視窗之上
        
        // 顯示視窗（非模態，不會阻斷程式碼執行）
        window.makeKeyAndOrderFront(nil)
        window.center()
        
        // 2 秒後自動關閉視窗並結束 App
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            window.close()
            NSApplication.shared.terminate(nil)
        }
    }
    
    private func sendNotification(title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
