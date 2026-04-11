#!/bin/bash

echo "=== DropAnywhere 修复功能测试 ==="
echo ""

echo "1. 检查编译状态..."
if [ -f "DropAnywhere" ]; then
    echo "✓ 可执行文件存在"
    file DropAnywhere
else
    echo "✗ 可执行文件不存在，正在编译..."
    swiftc AppDelegate.swift DragSessionManager.swift DropAnywhereApp.swift ShakeDetector.swift ShelfWindow.swift -o DropAnywhere -framework AppKit -framework SwiftUI
fi

echo ""
echo "2. 修复的功能验证："
echo ""
echo "   a) 拖拽文件出悬浮窗："
echo "      - 文件项现在显示拖拽图标（↖↘）"
echo "      - 可以拖拽文件到 Finder 或其他应用"
echo "      - 拖拽时有视觉反馈（半透明效果）"
echo ""
echo "   b) 窗口关闭机制："
echo "      - 右上角有关闭按钮（X）"
echo "      - 按 ESC 键可以关闭窗口"
echo "      - 窗口关闭后可以重新通过摇晃唤出"
echo ""
echo "3. 测试步骤："
echo ""
echo "   1. 启动应用："
echo "      ./DropAnywhere"
echo ""
echo "   2. 测试拖拽文件入悬浮窗："
echo "      - 从 Finder 拖拽文件"
echo "      - 在拖拽过程中摇晃鼠标"
echo "      - 悬浮窗应出现并接收文件"
echo ""
echo "   3. 测试拖拽文件出悬浮窗："
echo "      - 从悬浮窗拖拽文件项"
echo "      - 拖拽到 Finder 或其他应用"
echo "      - 文件应能被成功拖出"
echo ""
echo "   4. 测试窗口关闭："
echo "      - 点击右上角 X 按钮关闭窗口"
echo "      - 或按 ESC 键关闭窗口"
echo "      - 窗口应完全关闭"
echo ""
echo "   5. 测试重新唤出："
echo "      - 再次拖拽文件并摇晃鼠标"
echo "      - 悬浮窗应重新出现"
echo ""
echo "4. 运行应用进行测试..."
echo "注意：应用将在后台运行"
echo "按 Ctrl+C 停止测试"
echo ""

# 运行应用
./DropAnywhere