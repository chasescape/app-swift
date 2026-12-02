#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Flutter项目清理和依赖安装脚本
执行步骤：
1. flutter clean
2. flutter pub get
3. cd ios && pod install --verbose
"""

import subprocess
import os
import sys


def run_command(command, cwd=None, description=""):
    """执行命令并实时打印输出"""
    print(f"\n{'='*60}")
    print(f"📌 {description}")
    print(f"💻 执行命令: {command}")
    print(f"📁 工作目录: {cwd if cwd else os.getcwd()}")
    print(f"{'='*60}\n")
    
    try:
        # 使用 Popen 实现实时输出
        process = subprocess.Popen(
            command,
            shell=True,
            cwd=cwd,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            bufsize=1,
            universal_newlines=True
        )
        
        # 实时读取并打印输出
        for line in process.stdout:
            print(line, end='')
        
        # 等待进程结束
        return_code = process.wait()
        
        if return_code == 0:
            print(f"\n✅ {description} - 成功完成\n")
            return True
        else:
            print(f"\n❌ {description} - 执行失败 (退出码: {return_code})\n")
            return False
            
    except Exception as e:
        print(f"❌ {description} - 执行失败")
        print(f"错误信息: {str(e)}")
        return False


def main():
    """主函数"""
    # 获取脚本所在目录（项目根目录）
    project_root = os.path.dirname(os.path.abspath(__file__))
    ios_dir = os.path.join(project_root, 'ios')
    
    print(f"\n🚀 开始清理和安装 Flutter 项目依赖")
    print(f"📂 项目根目录: {project_root}\n")
    
    # 步骤1: flutter clean
    if not run_command(
        "flutter clean",
        cwd=project_root,
        description="步骤1: 清理 Flutter 项目"
    ):
        print("❌ flutter clean 失败，终止执行")
        sys.exit(1)
    
    # 步骤2: flutter pub get
    if not run_command(
        "flutter pub get",
        cwd=project_root,
        description="步骤2: 获取 Flutter 依赖"
    ):
        print("❌ flutter pub get 失败，终止执行")
        sys.exit(1)
    
    # 步骤3: pod install --verbose
    if not os.path.exists(ios_dir):
        print(f"❌ iOS 目录不存在: {ios_dir}")
        sys.exit(1)
    
    if not run_command(
        "pod install --verbose",
        cwd=ios_dir,
        description="步骤3: 安装 CocoaPods 依赖"
    ):
        print("❌ pod install 失败，终止执行")
        sys.exit(1)
    
    print(f"\n{'='*60}")
    print("🎉 所有步骤执行完成！")
    print(f"{'='*60}\n")


if __name__ == "__main__":
    main()
