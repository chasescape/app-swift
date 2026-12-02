import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 隐私说明弹框
class PrivacyDialog extends StatelessWidget {
  const PrivacyDialog({Key? key}) : super(key: key);

  /// 显示隐私说明弹框
  static void show(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return const PrivacyDialog();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    
    return Dialog(
      alignment: Alignment.center, // 确保居中
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: screenHeight * 0.8,
          maxWidth: screenWidth * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 标题栏
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.grey[200]!,
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '特别说明',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF333333),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.close,
                        size: 24,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // 内容区域（可滚动）
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: screenHeight * 0.65, // 留出标题栏和padding的空间
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildSection(
                      title: '1. 服务说明',
                      content: _getServiceContent(),
                    ),
                    SizedBox(height: 24.h),
                    _buildSection(
                      title: '2. 收集人脸数据的目的及流程',
                      content: _getFaceDataContent(),
                    ),
                    SizedBox(height: 24.h),
                    _buildSection(
                      title: '3. 人脸数据共享及存储',
                      content: _getDataStorageContent(),
                    ),
                    SizedBox(height: 16.h), // 底部留白，确保内容不被遮挡
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建段落
  Widget _buildSection({required String title, required String content}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF333333),
            height: 1.5,
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          content,
          style: TextStyle(
            fontSize: 14.sp,
            color: const Color(0xFF666666),
            height: 1.8,
          ),
        ),
      ],
    );
  }

  /// 服务说明内容
  String _getServiceContent() {
    return '魅力相机（Aimyan）仅提供图像处理服务，不会提取或识别您的个人信息，不会将您的照片用于任何识别用途。为了满足您后期查阅、下载作品的需求，以及为了能够快速对比处理前后照片以解决您遇到的问题，我们会暂时存储您上传的照片和付费生成的作品。存储期限为60天，存储期满后系统将自动删除上述信息，不予留存。\n\n如因新冠疫情等不可抗力因素、或快递丢失后重新发送导致服务时间延长的情况，存储期限将相应延长，以实际服务完成时间为准。\n\n我们严格遵守最小必要原则，仅收集和处理为实现图像处理功能所必需的信息。我们承诺按照相关法律法规的要求，对您的信息在传输和存储过程中采取严格的加密措施，确保您的信息安全。我们仅将这些信息用于为您提供本应用的功能服务。';
  }

  /// 收集人脸数据的目的及流程内容
  String _getFaceDataContent() {
    return '为了给您提供"换脸"相关的AI效果，魅力相机需要在您的照片中识别并提取人脸特征点（如眼睛、鼻子、嘴巴等关键位置点）。完整的处理流程如下：\n\n（1）上传照片：您选择照片后，我们会以加密方式将照片提交到我们的服务器；\n\n（2）人脸分析：服务器分析您照片中的人脸数据，提取人脸特征点，并将特征点应用到您所选择的模板中；\n\n（3）效果合成：服务器完成AI合成处理，生成最终的渲染效果；\n\n（4）返回结果：合成完成后，服务器将最终的渲染效果通过应用返回给您；\n\n（5）临时存储：合成的最终效果（即您的"作品"）会暂时存储在加密存储中，在一定时间后将被永久删除；\n\n（6）立即删除：合成过程完成后，我们会立即将您提交至服务器的人脸图片删除。';
  }

  /// 人脸数据共享及存储内容
  String _getDataStorageContent() {
    return '我们承诺不会与任何第三方共享您的人脸数据，也不会存储您提交的任何人脸信息。所有人脸数据的处理均在服务器端临时进行，分析过程结束后，您上传的原始照片将立即被删除。我们仅将处理后的作品（不包含人脸特征数据）临时存储，用于您查阅和下载，存储期满后将永久删除。';
  }
}

