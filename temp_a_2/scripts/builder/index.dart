import 'package:build/build.dart';
import 'package:source_gen/source_gen.dart';
import 'generator/class_add_method.dart';
import 'generator/class_shuffle_method.dart';
import 'generator/clean_confuse.dart';
import 'generator/with_part.dart';

/// 1. 文件增加part of 混淆代码
Builder confuseWithPartBuilder(BuilderOptions options) =>
    SharedPartBuilder([ConfuseWithPartGenerator()], 'confuseA');

/// 2. 文件class增加调用函数和变量的混淆
Builder confuseClassAddMethodBuilder(BuilderOptions options) =>
    SharedPartBuilder([ConfuseClassAddMethodGenerator()], 'confuseB');


/// 3. 清除文件的混淆内容
Builder confuseCleanBuilder(BuilderOptions options) =>
    SharedPartBuilder([ConfuseCleanGenerator()], 'confuseC');

/// 4. 文件class methods顺序打乱
Builder confuseClassShuffleMethodBuilder(BuilderOptions options) =>
    SharedPartBuilder([ConfuseClassShuffleMethodGenerator()], 'confuseD');





