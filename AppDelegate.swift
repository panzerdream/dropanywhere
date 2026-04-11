import Cocoa
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    private var globalMonitor: Any?
    private var shakeDetector: ShakeDetector?
    private var shelfWindow: ShelfWindow?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        setupGlobalDragMonitor()
        setupShakeDetector()
        
        NSApp.setActivationPolicy(.accessory)
    }
    
    private func setupGlobalDragMonitor() {
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDragged, .leftMouseUp]) { [weak self] event in
            self?.handleMouseEvent(event)
        }
    }
    
    private func setupShakeDetector() {
        shakeDetector = ShakeDetector { [weak self] in
            self?.showShelfWindow(at: NSEvent.mouseLocation)
        }
    }
    
    private func handleMouseEvent(_ event: NSEvent) {
        switch event.type {
        case .leftMouseDragged:
            let location = event.locationInWindow
            shakeDetector?.addMousePosition(location)
            
            if !DragSessionManager.shared.isInDragSession() {
                DragSessionManager.shared.startTrackingDragSession()
            }
            
        case .leftMouseUp:
            DragSessionManager.shared.stopTrackingDragSession()
            
        default:
            break
        }
    }
    
    private func showShelfWindow(at location: NSPoint) {
        if shelfWindow == nil {
            shelfWindow = ShelfWindow()
        }
        
        shelfWindow?.show(at: location)
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        if let monitor = globalMonitor {
            NSEvent.removeMonitor(monitor)
        }
    }
}