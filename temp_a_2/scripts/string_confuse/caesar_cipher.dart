//凯撒密码（Caesar cipher）

const letterTotal = 26;
// 大写字母集合
const upperSet = [65, 65 + letterTotal - 1];
// 小写字母集合
const lowerSet = [97, 97 + letterTotal - 1];

// 遇到斜杠后面字符跳过不处理 例如 \n
bool slashNextChar = false;
String asciiChar(int codeUnit, int shift) {
  // \
  if (codeUnit == 92) {
    slashNextChar = true;
    return String.fromCharCode(codeUnit);
  }
  if (slashNextChar) {
    // 发斜杠后第一个字符 不进行处理
    slashNextChar = false;
    return String.fromCharCode(codeUnit);
  }
  if (codeUnit >= lowerSet[0] && codeUnit <= lowerSet[1]) {
    int offset = (codeUnit - lowerSet[0] + shift) % letterTotal;
    return String.fromCharCode(lowerSet[0] + offset);
  } else if (codeUnit >= upperSet[0] && codeUnit <= upperSet[1]) {
    int offset = (codeUnit - upperSet[0] + shift) % letterTotal;
    return String.fromCharCode(upperSet[0] + offset);
  }
  return String.fromCharCode(codeUnit);
}

String encrypt(String text, String password) {
  int count = 0;
  return text.runes.map((codeUnit) {
    int shift = password.codeUnitAt(count % password.length);
    count++;
    return asciiChar(codeUnit, shift);
  }).join();
}

String decrypt(String text, String password) {
  int count = 0;
  return text.runes.map((codeUnit) {
    int shift = password.codeUnitAt(count % password.length);
    count++;
    return asciiChar(codeUnit, -shift);
  }).join();
}

// 支持unicode (多语言考虑这个 对ASCII 处理，有转义字符的风险)
String encrypt2(String text, String password) {
  int count = 0;
  return text.runes.map((codeUnit) {
    int shift = password.codeUnitAt(count % password.length);
    count++;
    if (codeUnit < 255) {
      // ascii
      return asciiChar(codeUnit, shift);
    } else if (codeUnit < 500) {
      // print('codeUnit=$codeUnit');
      // 确保真空地带，不做处理
      return String.fromCharCode(codeUnit);
    }

    // 加密时使用模 0x110000 来避免超出 Unicode 范围
    return String.fromCharCode((codeUnit + shift) % 0x110000);
  }).join();
}

// 支持unicode
String decrypt2(String text, String password) {
  int count = 0;
  return text.runes.map((codeUnit) {
    int shift = password.codeUnitAt(count % password.length);
    count++;
    if (codeUnit < 255) {
      // ascii
      return asciiChar(codeUnit, -shift);
    } else if (codeUnit < 500) {
      // 确保真空地带，不做处理
      return String.fromCharCode(codeUnit);
    }

    // 加密时使用模 0x110000 来避免超出 Unicode 范围
    return String.fromCharCode((codeUnit - shift) % 0x110000);
  }).join();
}

//测试密码
String _password = 'hearken.zirroy';

void asciiTest() {
  // String originalText = 'tagDetails mediaPath';
  String originalText = "Recharge to continue chatting with her";
  String encryptedText = encrypt(originalText, _password);
  print("Encrypted: $encryptedText");

  // 为了演示，我们使用相同的偏移量进行解密
  // String decryptedText = decrypt(encryptedText, password);
  // print("Decrypted: $decryptedText");
  print("Decrypted: ${encryptedText.b}");
  print('result: ${originalText == encryptedText.b}');
}

void arabTest() {
  // String originalText = "الشبكة غير متاحة الآن. يرجى المحاولة مع شبكة أخرى!";
  // String originalText = "نحتاج للسماح لك باستخدام الكاميرا/الميكروفون لإنشاء رابط الفيديو.";
  // String originalText = "فشل الحظر";
  // 有ascii和unicode
  String originalText = "اسمح لـ {app} بالوصول إلى الكاميرا للمتابعة";
  String encryptedText = encrypt2(originalText, _password);
  print("originalT: $originalText");
  print("Decrypted: ${encryptedText.b2}");
  print("Encrypted: $encryptedText");
  print('result: ${originalText == encryptedText.b2}');
}

void spainTest() {
  String originalText = "Aún no es compatible";
  // String originalText = "Finalizaste la llamada Duración: ";
  // String originalText = "You'll be charged";
  // 有ascii和unicode
  // String originalText = "Permita que {app} acceda a su álbum para continuar";
  String encryptedText = encrypt2(originalText, _password);
  print("originalT: $originalText");
  print("Decrypted: ${encryptedText.b2}");
  print("Encrypted: $encryptedText");
  print('result: ${originalText == encryptedText.b2}');
}

void main() {
  asciiTest();
  // arabTest();
  // spainTest();
}

extension _bbbbb on String {
  String get b {
    return decrypt(this, _password);
  }

  String get b2 {
    return decrypt2(this, _password);
  }
}
