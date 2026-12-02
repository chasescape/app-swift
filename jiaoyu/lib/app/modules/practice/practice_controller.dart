import 'dart:async';

import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart';

import '../../controllers/question_repository.dart';
import '../../controllers/wrong_book_controller.dart';
import '../../data/question.dart';
import '../../data/subject.dart';
import '../../data/wrong_question.dart';

class PracticeController extends GetxController {
  final subject = Subject.math.obs;
  final mathIndex = 0.obs;
  final selectedMathAnswer = ''.obs;
  final selectedJudgementAnswer = RxnBool();
  final mathTextAnswer = ''.obs;
  final chineseIndex = 0.obs;
  final chineseAnswer = ''.obs;
  final chineseSubmitted = false.obs;
  final englishIndex = 0.obs;
  final recording = false.obs;
  final englishAttempted = false.obs;
  final englishScore = 0.obs;

  Timer? _recordingTimer;
  final _audioPlayer = AudioPlayer();

  WrongBookController get wrongBook => Get.find<WrongBookController>();
  QuestionRepository get repository => Get.find<QuestionRepository>();

  List<MathQuestion> get mathQuestions => repository.mathQuestions;
  List<ChineseQuestion> get chineseQuestions => repository.chineseQuestions;
  List<EnglishSentence> get englishSentences => repository.englishSentences;

  MathQuestion get currentMathQuestion => mathQuestions[mathIndex.value];
  ChineseQuestion get currentChineseQuestion =>
      chineseQuestions[chineseIndex.value];
  EnglishSentence get currentEnglishSentence =>
      englishSentences[englishIndex.value];

  bool get hasNextMath => mathIndex.value < mathQuestions.length - 1;
  bool get hasNextChinese => chineseIndex.value < chineseQuestions.length - 1;
  bool get hasNextEnglish => englishIndex.value < englishSentences.length - 1;
  bool get mathAnswered {
    final question = currentMathQuestion;
    return switch (question.type) {
      MathQuestionType.choice => selectedMathAnswer.value.isNotEmpty,
      MathQuestionType.judgement => selectedJudgementAnswer.value != null,
      MathQuestionType.calculation ||
      MathQuestionType.application => selectedMathAnswer.value.isNotEmpty,
    };
  }

  bool get mathTextAnswered => mathTextAnswer.value.trim().isNotEmpty;

  void selectSubject(Subject value) {
    subject.value = value;
  }

  void submitMath(String answer) {
    selectedMathAnswer.value = answer;
    final question = currentMathQuestion;
    if (answer != question.answer) {
      wrongBook.add(
        WrongQuestion(
          subject: '数学',
          title: '数学选择题',
          detail: question.title,
          answer: question.answer,
          tag: '选择题',
        ),
      );
    }
  }

  void submitJudgement(bool answer) {
    selectedJudgementAnswer.value = answer;
    final question = currentMathQuestion;
    final isRight = answer.toString() == question.answer;
    if (!isRight) {
      wrongBook.add(
        WrongQuestion(
          subject: '数学',
          title: '偶数判断题',
          detail: question.title,
          answer: question.explanation,
          tag: '判断题',
        ),
      );
    }
  }

  void resetMath() {
    selectedMathAnswer.value = '';
    selectedJudgementAnswer.value = null;
    mathTextAnswer.value = '';
  }

  void submitMathText() {
    final answer = mathTextAnswer.value.trim();
    if (answer.isEmpty) return;
    final question = currentMathQuestion;
    selectedMathAnswer.value = answer;
    if (answer != question.answer) {
      wrongBook.add(
        WrongQuestion(
          subject: '数学',
          title: question.typeLabel,
          detail: question.title,
          answer: question.answer,
          tag: question.typeLabel,
        ),
      );
    }
  }

  void nextMathQuestion() {
    if (hasNextMath) {
      mathIndex.value++;
    } else {
      mathIndex.value = 0;
    }
    resetMath();
  }

  void submitChinese() {
    final question = currentChineseQuestion;
    chineseSubmitted.value = true;
    if (chineseAnswer.value.trim() != question.answer) {
      wrongBook.add(
        WrongQuestion(
          subject: '语文',
          title: '古诗填空',
          detail: question.stem,
          answer: question.answer,
          tag: '填空题',
        ),
      );
    }
  }

  void nextChineseQuestion() {
    if (hasNextChinese) {
      chineseIndex.value++;
    } else {
      chineseIndex.value = 0;
    }
    chineseAnswer.value = '';
    chineseSubmitted.value = false;
  }

  Future<void> playOriginalAudio() async {
    final source = currentEnglishSentence.audioSource.trim();
    if (source.isEmpty) {
      Get.snackbar('暂无原音', '这条测试题还没有上传音频，可在题目后台补充。');
      return;
    }
    try {
      await _audioPlayer.stop();
      if (source.startsWith('http://') || source.startsWith('https://')) {
        await _audioPlayer.play(UrlSource(source));
      } else {
        await _audioPlayer.play(DeviceFileSource(source));
      }
    } catch (_) {
      Get.snackbar('播放失败', '请检查音频文件或地址是否有效。');
    }
  }

  void toggleRecording() {
    if (recording.value) {
      _finishRecording();
      return;
    }

    recording.value = true;
    englishAttempted.value = false;
    englishScore.value = 0;
    _recordingTimer = Timer(const Duration(seconds: 3), _finishRecording);
  }

  void _finishRecording() {
    _recordingTimer?.cancel();
    recording.value = false;
    englishAttempted.value = true;
    englishScore.value = 86;
    final sentence = currentEnglishSentence;
    wrongBook.add(
      WrongQuestion(
        subject: '英语',
        title: '句子跟读',
        detail: sentence.text,
        answer: sentence.tip,
        tag: '跟读',
      ),
    );
  }

  void nextEnglishSentence() {
    if (hasNextEnglish) {
      englishIndex.value++;
    } else {
      englishIndex.value = 0;
    }
    recording.value = false;
    englishAttempted.value = false;
    englishScore.value = 0;
  }

  @override
  void onClose() {
    _recordingTimer?.cancel();
    _audioPlayer.dispose();
    super.onClose();
  }
}
