#!/bin/bash

# 添加iOS权限描述到Info.plist
# 使用PlistBuddy工具添加常用的权限描述

INFO_PLIST="ios/Runner/Info.plist"

# 检查Info.plist是否存在
if [ ! -f "$INFO_PLIST" ]; then
    echo "错误: 找不到 $INFO_PLIST 文件"
    exit 1
fi

# 使用PlistBuddy添加权限描述
# 如果key已存在，会显示警告但不会影响脚本执行

echo "正在添加权限描述到 $INFO_PLIST ..."

# 麦克风权限
/usr/libexec/PlistBuddy -c "Add :NSMicrophoneUsageDescription string '我们需要访问您的麦克风以进行语音通话和录音功能'" "$INFO_PLIST" 2>/dev/null || \
/usr/libexec/PlistBuddy -c "Set :NSMicrophoneUsageDescription '我们需要访问您的麦克风以进行语音通话和录音功能'" "$INFO_PLIST"

# 相册权限
/usr/libexec/PlistBuddy -c "Add :NSPhotoLibraryUsageDescription string '我们需要访问您的相册以选择和上传图片'" "$INFO_PLIST" 2>/dev/null || \
/usr/libexec/PlistBuddy -c "Set :NSPhotoLibraryUsageDescription '我们需要访问您的相册以选择和上传图片'" "$INFO_PLIST"

# 相机权限
/usr/libexec/PlistBuddy -c "Add :NSCameraUsageDescription string '我们需要访问您的相机以拍摄照片和视频'" "$INFO_PLIST" 2>/dev/null || \
/usr/libexec/PlistBuddy -c "Set :NSCameraUsageDescription '我们需要访问您的相机以拍摄照片和视频'" "$INFO_PLIST"

# 用户追踪权限 (iOS 14+)
/usr/libexec/PlistBuddy -c "Add :NSUserTrackingUsageDescription string '我们需要您的同意以提供个性化的广告和内容'" "$INFO_PLIST" 2>/dev/null || \
/usr/libexec/PlistBuddy -c "Set :NSUserTrackingUsageDescription '我们需要您的同意以提供个性化的广告和内容'" "$INFO_PLIST"

# 语音识别权限 - 添加为XML注释（如需使用请取消注释）
# 检查是否已存在该key，如果存在则先删除
/usr/libexec/PlistBuddy -c "Delete :NSSpeechRecognitionUsageDescription" "$INFO_PLIST" 2>/dev/null

# 在UIApplicationSupportsIndirectInputEvents之前插入注释的权限描述
if ! grep -q "NSSpeechRecognitionUsageDescription" "$INFO_PLIST"; then
    sed -i '' '/<key>UIApplicationSupportsIndirectInputEvents<\/key>/i\
	<!-- 语音识别权限 - 如需使用请取消注释 -->\
	<!-- <key>NSSpeechRecognitionUsageDescription<\/key> -->\
	<!-- <string>我们需要访问语音识别功能以提供语音输入服务<\/string> -->
' "$INFO_PLIST"
fi

echo "✅ 权限描述添加完成"
echo ""
echo "已添加以下权限描述:"
echo "  - NSMicrophoneUsageDescription (麦克风)"
echo "  - NSPhotoLibraryUsageDescription (相册)"
echo "  - NSCameraUsageDescription (相机)"
echo "  - NSUserTrackingUsageDescription (用户追踪)"
echo "  - NSSpeechRecognitionUsageDescription (语音识别) [已注释]"
echo ""
echo "💡 提示: 您可以在 $INFO_PLIST 中根据实际需求修改权限描述文本"

exit 0
