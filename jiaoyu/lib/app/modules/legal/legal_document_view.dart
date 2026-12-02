import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

enum LegalDocumentType { userAgreement, privacyPolicy }

class LegalDocumentView extends StatelessWidget {
  const LegalDocumentView({super.key, required this.type});

  final LegalDocumentType type;

  @override
  Widget build(BuildContext context) {
    final document = type == LegalDocumentType.userAgreement
        ? _userAgreement
        : _privacyPolicy;
    return Scaffold(
      appBar: AppBar(title: Text(document.title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    document.title,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '更新日期：2026年10月27日\n生效日期：2026年10月27日',
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    document.introduction,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.75,
                      color: AppColors.ink,
                    ),
                  ),
                  for (final section in document.sections) ...[
                    const SizedBox(height: 20),
                    Text(
                      section.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      section.content,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.75,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegalDocument {
  const _LegalDocument({
    required this.title,
    required this.introduction,
    required this.sections,
  });

  final String title;
  final String introduction;
  final List<_LegalSection> sections;
}

class _LegalSection {
  const _LegalSection(this.title, this.content);
  final String title;
  final String content;
}

const _userAgreement = _LegalDocument(
  title: '用户协议',
  introduction: '欢迎使用“小宇学习”。请在使用本应用前认真阅读本协议。勾选同意并继续使用，即表示你和你的监护人理解并接受本协议。',
  sections: [
    _LegalSection(
      '一、服务内容',
      '本应用提供语文、数学、英语练习、错题整理、学习记录和英语跟读等学习辅助功能。学习内容仅用于辅助学习，不能替代学校教学或专业教育意见。',
    ),
    _LegalSection(
      '二、账号与使用',
      '用户应提供真实、合法的信息并妥善保管账号。不得转让账号，不得利用本应用发布违法内容、干扰服务运行、侵害他人权益或实施其他不当行为。',
    ),
    _LegalSection(
      '三、未成年人保护',
      '未成年人应在监护人同意和指导下使用本应用。监护人应合理安排学习时长，关注未成年人的账号、隐私和网络安全。',
    ),
    _LegalSection(
      '四、学习内容与知识产权',
      '应用中的界面、文字、图形和课程内容受法律保护。未经授权，不得复制、传播、出售或用于商业用途。用户上传的题目、图片和音频应当来源合法且不侵犯第三方权利。',
    ),
    _LegalSection(
      '五、服务变更与中断',
      '为优化功能、维护安全或符合法律要求，我们可能更新或调整服务。因设备、网络、系统维护或不可抗力导致的暂时中断，我们会在合理范围内尽快恢复。',
    ),
    _LegalSection(
      '六、协议更新与联系',
      '协议发生重要变化时，我们会通过应用内提示等合理方式告知。对协议或服务有疑问，可通过应用运营方公布的客服渠道联系处理。',
    ),
  ],
);

const _privacyPolicy = _LegalDocument(
  title: '隐私政策',
  introduction: '“小宇学习”重视用户隐私。本政策说明我们在提供学习服务时处理哪些信息、为何处理，以及用户和监护人可以如何管理这些信息。',
  sections: [
    _LegalSection(
      '一、我们收集的信息',
      '为了提供服务，我们可能处理账号或学号、年级、昵称、练习答案、错题记录、学习进度及设备运行信息。使用英语跟读时，经用户授权后会使用麦克风；上传题目图片或音频时，经授权后会访问用户选择的文件。',
    ),
    _LegalSection(
      '二、信息使用目的',
      '相关信息用于账号登录、展示学习内容、保存练习进度、生成学习反馈、提供错题复习、播放或评估跟读内容，以及保障应用稳定和安全运行。',
    ),
    _LegalSection(
      '三、设备权限',
      '麦克风权限仅用于用户主动发起的跟读录音；文件或相册权限仅用于用户主动选择题目图片、答案图片或英语原音。用户可在系统设置中关闭权限，但对应功能可能无法使用。',
    ),
    _LegalSection(
      '四、信息存储与保护',
      '我们采取合理的访问控制、传输保护和最小化处理措施。信息仅在实现本政策所述目的所需期间内保留，超过期限后将依法删除或匿名化处理。',
    ),
    _LegalSection(
      '五、信息共享',
      '除非取得用户或监护人同意，或法律法规另有要求，我们不会出售个人信息。为实现必要功能而使用服务提供方时，会要求其仅按约定目的处理信息并采取安全措施。',
    ),
    _LegalSection(
      '六、未成年人信息',
      '我们遵循未成年人个人信息保护要求。监护人如发现未成年人在未获同意的情况下提供了信息，可通过运营方公布的客服渠道联系我们进行核实和处理。',
    ),
    _LegalSection(
      '七、用户权利与政策更新',
      '用户或监护人可依法申请查询、更正、删除相关信息或注销账号。政策发生重要变化时，我们会以应用内提示等合理方式告知。',
    ),
  ],
);
