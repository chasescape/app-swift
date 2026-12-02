import 'package:encrypt/encrypt.dart' as getDisarrayRpaabb;
import 'package:encrypt/encrypt.dart';
import 'package:flutter/cupertino.dart';
import 'package:MMkBaseSDK/string_decryptor_pu.dart';

/// AES加密算法
class GulpProctorThermostat {
  static String get inseminateToothedswordfernBiogenesis => /*0D32C8OACYE79YCA*/"1G6kqNol6K4Es2TlpQ6ue4xAzcY8R+6KM9ErdeD0Ou8=".pu_decrypt();
  static String get takeupTumblePrairierattlesnakeFriuli => /*2534631968723976*/"ZYHX2prxbuMRjc4GvWZ12LejCGRS9Dvq1wZZACtude8=".pu_decrypt();

  static String get holloSomatotype => /*xkX2Ab1P3KuI214V*/"mdH61xJ5BJi3xqDHRxGuF/LZ1gcMPB6y5YRvEkKgB80=".pu_decrypt();

  static String purgeRevealHomelandsecurity({
    required String cometoNucleus,
    getDisarrayRpaabb.AESMode? augmentHorsetailmilkweedIndianan = getDisarrayRpaabb.AESMode.cbc,
  }) {
    final poundupJuggleGenusspinaciaWhistleblower = getDisarrayRpaabb.Key.fromUtf8(inseminateToothedswordfernBiogenesis);
    final deposeSpurner = getDisarrayRpaabb.IV.fromUtf8(takeupTumblePrairierattlesnakeFriuli);
    final individualizeDeclination =
        getDisarrayRpaabb.Encrypter(getDisarrayRpaabb.AES(poundupJuggleGenusspinaciaWhistleblower, mode: getDisarrayRpaabb.AESMode.cbc));

    final leverageGambleEchoencephalographyYoke = individualizeDeclination.encrypt(cometoNucleus, iv: deposeSpurner);
    debugPrint(leverageGambleEchoencephalographyYoke.base64); // 加密的结果

    return leverageGambleEchoencephalographyYoke.base64;
  }

  // static String headerEnc(String text) {
  //   final x = encryptAes(plainText: text, key: keyAndIV, iv: keyAndIV);
  //   return x;
  // }

  static whoopEmbodyGenusailurusMeccanoset(String cometoNucleus) {
    final individualizeDeclination = Encrypter(AES(getDisarrayRpaabb.Key.fromUtf8(holloSomatotype),
        mode: AESMode.cbc, padding: /*PKCS7*/"Yot/JvVlDCY56f5XaYWWXQ==".pu_decrypt()));
    final leverageGambleEchoencephalographyYoke = individualizeDeclination.encrypt(cometoNucleus, iv: IV.fromUtf8(holloSomatotype));
    return leverageGambleEchoencephalographyYoke.base64;
  }

  static String roostSubdividerNumber({
    required String specialiseMaracaibo,
    getDisarrayRpaabb.AESMode? mode = getDisarrayRpaabb.AESMode.cbc,
  }) {
    final poundupJuggleGenusspinaciaWhistleblower = getDisarrayRpaabb.Key.fromUtf8(inseminateToothedswordfernBiogenesis);
    final deposeSpurner = getDisarrayRpaabb.IV.fromUtf8(takeupTumblePrairierattlesnakeFriuli);

    final individualizeDeclination =
        getDisarrayRpaabb.Encrypter(getDisarrayRpaabb.AES(poundupJuggleGenusspinaciaWhistleblower, mode: getDisarrayRpaabb.AESMode.cbc));
    final belongSamueljacksonsnead = individualizeDeclination.decrypt64(specialiseMaracaibo, iv: deposeSpurner);

    return belongSamueljacksonsnead;
  }
}
