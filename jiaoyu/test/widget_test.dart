import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:jiaoyu/app/controllers/question_repository.dart';
import 'package:jiaoyu/app/data/question.dart';
import 'package:jiaoyu/main.dart';

Future<void> enterStudentApp(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const ValueKey('terms-checkbox')));
  await tester.tap(find.byKey(const ValueKey('terms-checkbox')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('student-login-button')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('logs in and shows the education home screen', (tester) async {
    await tester.pumpWidget(const EduSparkApp());

    expect(find.text('找到最适合孩子的学习节奏'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('student-login-button')),
          )
          .onPressed,
      isNull,
    );

    await tester.ensureVisible(find.text('《用户协议》'));
    await tester.tap(find.text('《用户协议》'));
    await tester.pumpAndSettle();
    expect(find.text('一、服务内容'), findsOneWidget);
    Get.back();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('《隐私政策》'));
    await tester.tap(find.text('《隐私政策》'));
    await tester.pumpAndSettle();
    expect(find.text('一、我们收集的信息'), findsOneWidget);
    Get.back();
    await tester.pumpAndSettle();

    await enterStudentApp(tester);

    expect(find.text('今天先从跟读热身'), findsOneWidget);
    expect(find.text('语文'), findsWidgets);
    expect(find.text('数学'), findsWidgets);
    expect(find.text('英语'), findsWidgets);
  });

  testWidgets('math judgement answers show feedback', (tester) async {
    await tester.pumpWidget(const EduSparkApp());

    await enterStudentApp(tester);

    await tester.tap(find.byKey(const ValueKey('tab-practice')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('24'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('下一题'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(Scrollable).last, const Offset(0, -120));
    await tester.pumpAndSettle();

    await tester.tap(find.text('错误'));
    await tester.pumpAndSettle();

    expect(find.textContaining('这题已加入错题本'), findsOneWidget);
  });

  testWidgets('chinese practice can move to the next question', (tester) async {
    await tester.pumpWidget(const EduSparkApp());

    await enterStudentApp(tester);

    await tester.tap(find.byKey(const ValueKey('tab-practice')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('语文'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText), '明月');
    await tester.tap(find.text('提交答案'));
    await tester.pumpAndSettle();

    expect(find.text('下一题'), findsOneWidget);

    await tester.tap(find.text('下一题'));
    await tester.pumpAndSettle();

    expect(find.text('春眠不觉晓，处处闻____。'), findsOneWidget);
  });

  testWidgets('math study plan opens the question bank page', (tester) async {
    await tester.pumpWidget(const EduSparkApp());

    await enterStudentApp(tester);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('plan-math')),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -140));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('plan-math')));
    await tester.pumpAndSettle();

    expect(find.text('数学题库'), findsWidgets);
    expect(find.text('乘法口诀专项'), findsOneWidget);
    expect(find.text('应用题'), findsWidgets);
  });

  testWidgets('question bank item opens the math practice page', (
    tester,
  ) async {
    await tester.pumpWidget(const EduSparkApp());

    await enterStudentApp(tester);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('plan-math')),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -140));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('plan-math')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('乘法口诀专项'));
    await tester.pumpAndSettle();

    expect(find.text('练习中心'), findsOneWidget);
    expect(find.text('6 x 4 = ?'), findsOneWidget);
  });

  testWidgets('question bank search filters cards', (tester) async {
    await tester.pumpWidget(const EduSparkApp());

    await enterStudentApp(tester);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('plan-math')),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -140));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('plan-math')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('question-bank-search')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText), '购物');
    await tester.pumpAndSettle();

    expect(find.text('购物应用题'), findsOneWidget);
    expect(find.text('乘法口诀专项'), findsNothing);

    await tester.enterText(find.byType(EditableText), '不存在');
    await tester.pumpAndSettle();

    expect(find.text('没有找到相关题库'), findsOneWidget);
  });

  testWidgets('wrong book status cards filter and update items', (
    tester,
  ) async {
    await tester.pumpWidget(const EduSparkApp());

    await enterStudentApp(tester);

    await tester.tap(find.byKey(const ValueKey('tab-wrong-book')));
    await tester.pumpAndSettle();

    expect(find.text('分数比较'), findsOneWidget);
    expect(find.text('跟读发音'), findsNothing);

    await tester.tap(find.text('已掌握'));
    await tester.pumpAndSettle();

    expect(find.text('跟读发音'), findsOneWidget);
    expect(find.text('分数比较'), findsNothing);

    await tester.tap(find.text('待复习'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('master-分数比较')));
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -120));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('master-分数比较')));
    await tester.pumpAndSettle();

    expect(find.text('分数比较'), findsNothing);

    await tester.tap(find.text('已掌握'));
    await tester.pumpAndSettle();

    expect(find.text('分数比较'), findsOneWidget);
  });

  testWidgets('profile actions open sheets and update state', (tester) async {
    await tester.pumpWidget(const EduSparkApp());

    await enterStudentApp(tester);

    await tester.tap(find.byKey(const ValueKey('tab-profile')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('profile-edit-icon')));
    await tester.pumpAndSettle();

    expect(find.text('编辑学生资料'), findsWidgets);
    expect(find.byKey(const ValueKey('profile-avatar-picker')), findsOneWidget);
    expect(find.text('选择头像'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, '林同学');
    await tester.tap(find.byKey(const ValueKey('profile-save-button')));
    await tester.pumpAndSettle();

    expect(find.text('林同学'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('profile-reminder-row')),
    );
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -120));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('profile-reminder-row')));
    await tester.pumpAndSettle();
    expect(find.text('每天 19:30 提醒学习'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('profile-reminder-switch')));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('profile-privacy-policy')),
    );
    await tester.tap(find.byKey(const ValueKey('profile-privacy-policy')));
    await tester.pumpAndSettle();
    expect(find.text('一、我们收集的信息'), findsOneWidget);
    Get.back();
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('profile-feedback-row')),
    );
    await tester.tap(find.byKey(const ValueKey('profile-feedback-row')));
    await tester.pumpAndSettle();
    expect(find.text('意见反馈'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('feedback-content')),
      '希望增加更多练习题。',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('feedback-submit')));
    await tester.tap(find.byKey(const ValueKey('feedback-submit')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('profile-about-row')));
    await tester.tap(find.byKey(const ValueKey('profile-about-row')));
    await tester.pumpAndSettle();
    expect(find.text('关于我们'), findsOneWidget);
    expect(find.text('版本 1.0.0'), findsOneWidget);
    Get.back();
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('profile-logout-row')),
    );
    await tester.tap(find.byKey(const ValueKey('profile-logout-row')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('profile-confirm-logout')));
    await tester.pumpAndSettle();
    expect(find.text('欢迎回来'), findsOneWidget);
  });

  testWidgets('question admin keeps demo data and creates an English item', (
    tester,
  ) async {
    await tester.pumpWidget(const EduSparkApp());

    await tester.ensureVisible(find.byKey(const ValueKey('admin-entry')));
    await tester.tap(find.byKey(const ValueKey('admin-entry')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('admin-account')),
      'admin',
    );
    await tester.enterText(
      find.byKey(const ValueKey('admin-password')),
      'admin123',
    );
    await tester.tap(find.byKey(const ValueKey('admin-login-button')));
    await tester.pumpAndSettle();

    expect(find.text('题目后台'), findsOneWidget);
    expect(find.text('测试数据'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('admin-add-question')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('英语').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('admin-field-英文原句')),
      'Good morning, everyone.',
    );
    await tester.enterText(
      find.byKey(const ValueKey('admin-field-单元 / 分类')),
      'Unit 1',
    );
    await tester.enterText(
      find.byKey(const ValueKey('admin-field-标准答案 / 跟读文本')),
      'Good morning, everyone.',
    );
    await tester.enterText(
      find.byKey(const ValueKey('admin-field-发音提示 / 评分要点')),
      '注意 morning 的重音。',
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('admin-save-question')),
      180,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.byKey(const ValueKey('admin-save-question')));
    await tester.pumpAndSettle();

    expect(find.text('Good morning, everyone.'), findsOneWidget);
  });

  testWidgets('math application shows its answer image after submission', (
    tester,
  ) async {
    await tester.pumpWidget(const EduSparkApp());
    Get.find<QuestionRepository>().save(
      MathQuestion(
        id: 'application-with-image',
        title: '小明有 12 支笔，送出 3 支，还剩几支？',
        type: MathQuestionType.application,
        answer: '9',
        explanation: '12 - 3 = 9',
        answerImageSource: '/tmp/demo-answer-image.png',
        createdAt: DateTime.now(),
      ),
    );

    await enterStudentApp(tester);
    await tester.tap(find.byKey(const ValueKey('tab-practice')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('math-0')), '9');
    await tester.tap(find.text('提交答案'));
    await tester.pumpAndSettle();

    expect(find.text('图片答案'), findsOneWidget);
  });
}
