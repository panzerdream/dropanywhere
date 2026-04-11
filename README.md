# DropAnywhere - macOS 悬浮窗拖拽助手

一个仿 Dropover 的 macOS 原生应用，通过摇晃鼠标唤出悬浮窗来接收拖拽文件。

## 功能特性

- **全局拖拽监听**：后台监听全局鼠标拖拽事件
- **摇晃检测**：在拖拽过程中摇晃鼠标（左右快速移动）唤出悬浮窗
- **悬浮窗交互**：无边框、半透明的悬浮窗口，始终浮在所有窗口之上
- **不中断拖拽**：悬浮窗出现不会打断当前的拖拽会话
- **文件管理**：支持拖拽文件到悬浮窗，显示文件列表，支持清空操作

## 技术实现

### 核心组件

1. **全局事件监听**：使用 `NSApplication.shared.addGlobalMonitorForEvents` 监听全局鼠标拖拽事件
2. **摇晃检测算法**：实时计算鼠标移动轨迹，检测高频左右往复移动
3. **悬浮窗口**：使用 `NSPanel` 配合 `.floating` level 和 `.canJoinAllSpaces` 属性
4. **拖拽会话管理**：确保悬浮窗不会中断正在进行的拖拽操作

### 关键技术点

- **窗口层级**：`level = .floating` 确保窗口始终在最上层
- **非激活面板**：`becomesKeyOnlyIfNeeded = true` 避免窗口激活导致拖拽中断
- **SwiftUI 集成**：使用 `NSHostingView` 在 AppKit 窗口中嵌入 SwiftUI 视图
- **视觉效果**：使用 `NSVisualEffectView` 实现毛玻璃效果

## 使用方法

### 编译运行

```bash
# 使用 Swift Package Manager 编译
swift build -c release

# 运行应用
./.build/release/DropAnywhere
```

### 操作流程

1. **启动应用**：应用会在后台运行，不显示 Dock 图标
2. **拖拽文件**：在 Finder 或其他应用中拖拽文件
3. **摇晃唤出**：在拖拽过程中快速左右摇晃鼠标（0.5秒内左右移动3次以上）
4. **使用悬浮窗**：悬浮窗会在鼠标位置出现，继续拖拽文件到悬浮窗中
5. **文件管理**：悬浮窗中会显示已拖入的文件列表，支持清空操作

## 项目结构

```
DropAnywhere/
├── DropAnywhereApp.swift      # 应用入口
├── AppDelegate.swift          # 应用委托，全局事件监听
├── ShakeDetector.swift        # 摇晃检测算法
├── ShelfWindow.swift          # 悬浮窗口实现
├── DragSessionManager.swift   # 拖拽会话管理
├── Package.swift              # Swift Package Manager 配置
└── Info.plist                 # 应用信息配置
```

## 配置说明

### 摇晃检测参数

可以在 `ShakeDetector.swift` 中调整以下参数：

- `detectionThreshold`：检测时间窗口（默认 0.5秒）
- `shakeThreshold`：最小移动距离阈值（默认 20像素）
- `minShakeCount`：最小方向变化次数（默认 3次）

### 窗口样式

可以在 `ShelfWindow.swift` 中调整以下属性：

- 窗口大小：`contentRect` 参数
- 视觉效果：`material` 和 `blendingMode` 参数
- 圆角半径：`cornerRadius` 参数

## 注意事项

1. **权限要求**：macOS 需要辅助功能权限来监听全局事件
2. **系统兼容**：需要 macOS 12.0 或更高版本
3. **性能考虑**：全局事件监听会持续运行，但算法经过优化，资源占用较低

## 开发说明

### 依赖项

- Swift 5.7+
- macOS 12.0+
- Xcode 14.0+（推荐）

### 构建选项

```bash
# 调试模式
swift build

# 发布模式
swift build -c release

# 清理构建
swift package clean
```

## 许可证

本项目仅供学习和演示使用。