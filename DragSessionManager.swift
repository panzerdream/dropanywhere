import Cocoa

class DragSessionManager {
    static let shared = DragSessionManager()
    
    private var isDragging = false
    private var dragSourceWindow: NSWindow?
    
    private init() {}
    
    func startTrackingDragSession() {
        isDragging = true
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(dragSessionEnded),
            name: NSWindow.didResignKeyNotification,
            object: nil
        )
    }
    
    func stopTrackingDragSession() {
        isDragging = false
        dragSourceWindow = nil
        
        NotificationCenter.default.removeObserver(
            self,
            name: NSWindow.didResignKeyNotification,
            object: nil
        )
    }
    
    func isInDragSession() -> Bool {
        return isDragging
    }
    
    func setDragSourceWindow(_ window: NSWindow?) {
        dragSourceWindow = window
    }
    
    @objc private func dragSessionEnded() {
        if isDragging {
            stopTrackingDragSession()
        }
    }
    
    func canAcceptDrag(for window: NSWindow) -> Bool {
        guard isDragging else { return false }
        
        if let sourceWindow = dragSourceWindow {
            return sourceWindow != window
        }
        
        return true
    }
}