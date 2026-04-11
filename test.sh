#!/bin/bash

echo "=== DropAnywhere 测试脚本 ==="
echo ""

echo "1. 检查文件结构..."
ls -la *.swift

echo ""
echo "2. 检查可执行文件..."
file DropAnywhere

echo ""
echo "3. 检查编译产物大小..."
ls -lh DropAnywhere

echo ""
echo "4. 运行应用（后台模式）..."
echo "注意：应用将在后台运行，不会显示窗口"
echo "请手动测试以下功能："
echo "  - 在 Finder 中拖拽文件"
echo "  - 在拖拽过程中左右摇晃鼠标"
echo "  - 观察悬浮窗是否出现"
echo "  - 尝试将文件拖入悬浮窗"

echo ""
echo "要停止应用，请按 Ctrl+C"
echo ""

# 运行应用
./DropAnywhere