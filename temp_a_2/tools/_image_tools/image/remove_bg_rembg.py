#!/usr/bin/env python3
"""
使用 rembg 本地去除图片背景
依赖: pip install rembg Pillow

优点:
- 本地运行，无需 API key
- 无图片数量限制
- 支持多种图片格式
"""

import os
import sys
from pathlib import Path
from PIL import Image
from rembg import remove, new_session


def remove_background_rembg(input_path, output_path=None, model_name="u2net"):
    """
    使用 rembg 去除背景

    Args:
        input_path: 输入图片路径
        output_path: 输出图片路径
        model_name: 模型名称，可选:
            - u2net (默认): 通用模型，质量好但较慢
            - u2net_lite: 轻量级模型，速度快
            - u2netp: 人像专用模型
            - silueta: 超轻量级模型
            - isnet-generalism: 通用模型，新版本
            - isnet-anime: 动漫风格专用
    """
    if output_path is None:
        name, ext = os.path.splitext(input_path)
        output_path = f"{name}_no_bg{ext}"

    # 创建 session (复用会话可以提高批量处理速度)
    session = new_session(model_name)

    # 读取输入图片
    with open(input_path, 'rb') as f:
        input_data = f.read()

    # 去除背景
    output_data = remove(input_data, session=session)

    # 保存结果
    with open(output_path, 'wb') as f:
        f.write(output_data)

    print(f"已处理: {os.path.basename(input_path)}")
    return True


def batch_process_directory(input_dir, output_dir=None, model_name="u2net"):
    """批量处理目录"""
    input_path = Path(input_dir)
    if not input_path.exists():
        print(f"错误: 输入目录不存在: {input_dir}")
        return

    if output_dir is None:
        output_path = input_path.parent / f"{input_path.name}_no_bg"
    else:
        output_path = Path(output_dir)

    output_path.mkdir(exist_ok=True)

    # 创建 session (复用会话可以提高批量处理速度)
    session = new_session(model_name)

    # 支持的图片格式
    image_extensions = {'.png', '.jpg', '.jpeg', '.webp', '.bmp', '.tiff'}

    processed = 0
    for image_file in sorted(input_path.iterdir()):
        if image_file.suffix.lower() in image_extensions:
            # 确定输出路径
            output_file = output_path / image_file.name

            # 读取输入图片
            with open(image_file, 'rb') as f:
                input_data = f.read()

            # 去除背景
            output_data = remove(input_data, session=session)

            # 保存结果
            with open(output_file, 'wb') as f:
                f.write(output_data)

            processed += 1
            print(f"已处理: {image_file.name} [{processed}]")

    print(f"\n完成! 共处理 {processed} 张图片")
    print(f"输入目录: {input_path}")
    print(f"输出目录: {output_path}")


if __name__ == "__main__":
    script_dir = Path(__file__).parent
    input_dir = script_dir / "1"
    output_dir = script_dir / "1_rembg"

    if len(sys.argv) > 1:
        input_dir = sys.argv[1]
        if len(sys.argv) > 2:
            output_dir = sys.argv[2]
        if len(sys.argv) > 3:
            model_name = sys.argv[3]

    # 可选模型 (取消注释以使用):
    # model_name = "u2net_lite"  # 轻量级，速度快
    # model_name = "u2netp"  # 人像专用
    # model_name = "isnet-generalism"  # 新版通用模型

    batch_process_directory(input_dir, output_dir)
