//
//  string_decryptor_pu.dart
//
//  Created on 2025/12/10
//  String Decryptor for Flutter
//
//  Note: This file requires 'encrypt' package in pubspec.yaml:
//    dependencies:
//      encrypt: ^5.0.0

import 'dart:convert';
import 'package:encrypt/encrypt.dart';

class StringDecryptorPu {
  static final String _keyStr = "VVTMWYK8VO28H0EB";
  static final String _ivStr = "VVTMWYK8VO28H0EB";
  
  static Key get _key => Key(utf8.encode(_keyStr));
  static IV get _iv => IV(utf8.encode(_ivStr));
  
  /// 解密字符串
  static String decrypt(String encryptedText) {
    try {
      // Base64解码
      final encrypted = Encrypted(base64Decode(encryptedText));
      
      // 创建AES解密器
      final encrypter = Encrypter(AES(_key, mode: AESMode.cbc));
      
      // 解密
      final decrypted = encrypter.decrypt(encrypted, iv: _iv);
      
      return decrypted;
    } catch (e) {
      return "";
    }
  }
  
  /// 加密字符串（用于测试）
  static String encrypt(String plainText) {
    try {
      // 创建AES加密器
      final encrypter = Encrypter(AES(_key, mode: AESMode.cbc));
      
      // 加密
      final encrypted = encrypter.encrypt(plainText, iv: _iv);
      
      // Base64编码
      return encrypted.base64;
    } catch (e) {
      return "";
    }
  }
}

extension StringDecryptExtension on String {
  /// 解密字符串扩展方法
  String pu_decrypt() {
    return StringDecryptorPu.decrypt(this);
  }
}
