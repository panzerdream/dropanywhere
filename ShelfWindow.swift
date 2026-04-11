import Cocoa
import SwiftUI

class ShelfWindow: NSObject {
    private var panel: NSPanel?
    private var hostingView: NSHostingView<ShelfView>?
    private var keyMonitor: Any?
    
    var isVisible: Bool {
        return panel?.isVisible ?? false
    }
    
    func show(at location: NSPoint) {
        if panel == nil {
            createPanel()
        }
        
        guard let panel = panel else { return }
        
        let screenFrame = NSScreen.main?.visibleFrame ?? .zero
        var windowFrame = panel.frame
        
        windowFrame.origin.x = location.x - windowFrame.width / 2
        windowFrame.origin.y = location.y - windowFrame.height / 2
        
        windowFrame.origin.x = max(0, min(windowFrame.origin.x, screenFrame.width - windowFrame.width))
        windowFrame.origin.y = max(0, min(windowFrame.origin.y, screenFrame.height - windowFrame.height))
        
        panel.setFrame(windowFrame, display: true)
        
        if !panel.isVisible {
            setupKeyMonitor(for: panel)
            panel.orderFront(nil)
        }
    }
    
    func hide() {
        panel?.orderOut(nil)
    }
    
    func close() {
        removeKeyMonitor()
        panel?.close()
        panel = nil
        hostingView = nil
    }
    
    private func setupKeyMonitor(for window: NSWindow) {
        removeKeyMonitor()
        
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.keyCode == 53 { // ESC key
                self?.close()
                return nil
            }
            return event
        }
    }
    
    private func removeKeyMonitor() {
        if let monitor = keyMonitor {
            NSEvent.removeMonitor(monitor)
            keyMonitor = nil
        }
    }
    
    func toggle() {
        if let panel = panel, panel.isVisible {
            hide()
        } else {
            show(at: NSEvent.mouseLocation)
        }
    }
    
    private func createPanel() {
        let contentRect = NSRect(x: 0, y: 0, width: 300, height: 200)
        
        let panel = NSPanel(contentRect: contentRect,
                           styleMask: [.nonactivatingPanel, .fullSizeContentView, .titled, .closable],
                           backing: .buffered,
                           defer: false)
        
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        panel.isFloatingPanel = true
        panel.becomesKeyOnlyIfNeeded = true
        panel.isMovableByWindowBackground = false  // 修复：防止拖拽文件时窗口移动
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.isOpaque = false
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.ignoresMouseEvents = false
        
        let hostingView = NSHostingView(rootView: ShelfView(onClose: { [weak self] in
            self?.close()
        }))
        hostingView.frame = contentRect
        hostingView.autoresizingMask = [.width, .height]
        
        panel.contentView = hostingView
        panel.contentView?.wantsLayer = true
        panel.contentView?.layer?.cornerRadius = 12
        panel.contentView?.layer?.masksToBounds = true
        
        self.panel = panel
        self.hostingView = hostingView
    }
}

struct ShelfView: View {
    @State private var droppedFiles: [URL] = []
    @State private var isDraggingFile = false
    @State private var draggedFileIndex: Int?
    var onClose: (() -> Void)?
    
    var body: some View {
        ZStack {
            VisualEffectView(material: .hudWindow, blendingMode: .behindWindow)
                .edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 12) {
                HStack {
                    Text("Drop Anywhere")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button(action: {
                        onClose?()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.7))
                            .font(.system(size: 16))
                    }
                    .buttonStyle(PlainButtonStyle())
                    .help("关闭窗口")
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                
                if droppedFiles.isEmpty {
                    Text("拖拽文件到这里")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                        .padding()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(spacing: 8) {
                            ForEach(Array(droppedFiles.enumerated()), id: \.element) { index, url in
                                FileItemView(
                                    url: url,
                                    onDragStarted: {
                                        isDraggingFile = true
                                        draggedFileIndex = index
                                    },
                                    onDragEnded: {
                                        isDraggingFile = false
                                        draggedFileIndex = nil
                                    }
                                )
                                .opacity(draggedFileIndex == index ? 0.5 : 1.0)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                HStack {
                    Button("清空") {
                        droppedFiles.removeAll()
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    Spacer()
                    
                    Text("\(droppedFiles.count) 个文件")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
        }
        .frame(width: 300, height: 200)
        .onDrop(of: [.fileURL], isTargeted: nil) { providers in
            handleDrop(providers: providers)
        }
    }
    
    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        for provider in providers {
            if provider.hasItemConformingToTypeIdentifier("public.file-url") {
                provider.loadItem(forTypeIdentifier: "public.file-url", options: nil) { item, error in
                    if let data = item as? Data,
                       let urlString = String(data: data, encoding: .utf8),
                       let url = URL(string: urlString) {
                        DispatchQueue.main.async {
                            if !self.droppedFiles.contains(url) {
                                self.droppedFiles.append(url)
                            }
                        }
                    }
                }
            }
        }
        return true
    }
}

struct FileItemView: View {
    let url: URL
    var onDragStarted: (() -> Void)?
    var onDragEnded: (() -> Void)?
    
    @State private var isDragging = false
    
    var body: some View {
        HStack {
            Image(systemName: "doc")
                .foregroundColor(.white)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(url.lastPathComponent)
                    .font(.system(size: 12))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text(url.path)
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.5))
                    .lineLimit(1)
            }
            
            Spacer()
            
            Image(systemName: "arrow.up.left.and.arrow.down.right")
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.5))
        }
        .padding(8)
        .background(Color.white.opacity(0.1))
        .cornerRadius(6)
        .contentShape(Rectangle())  // 确保整个区域可点击
        .onDrag {
            onDragStarted?()
            isDragging = true
            
            // 简单直接的文件URL拖拽
            let itemProvider = NSItemProvider()
            
            // 直接设置对象
            itemProvider.registerObject(url as NSURL, visibility: .all)
            
            // 也注册数据表示作为后备
            itemProvider.registerDataRepresentation(forTypeIdentifier: "public.file-url", visibility: .all) { completion in
                if let data = url.absoluteString.data(using: .utf8) {
                    completion(data, nil)
                } else {
                    completion(nil, NSError(domain: "DropAnywhere", code: -1, userInfo: [NSLocalizedDescriptionKey: "无法编码URL"]))
                }
                return nil
            }
            
            return itemProvider
        } preview: {
            // 简单的拖拽预览
            HStack {
                Image(systemName: "doc")
                    .foregroundColor(.white)
                Text(url.lastPathComponent)
                    .font(.caption)
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
            .padding(8)
            .background(Color.black.opacity(0.7))
            .cornerRadius(6)
        }
        .onDrop(of: [.fileURL], isTargeted: nil) { providers in
            isDragging = false
            onDragEnded?()
            return false
        }
    }
}

struct VisualEffectView: NSViewRepresentable {
    let material: NSVisualEffectView.Material
    let blendingMode: NSVisualEffectView.BlendingMode
    
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }
    
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}