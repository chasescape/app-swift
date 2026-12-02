import 'package:ttfluttersdk/util/const_calcute.dart';
import 'package:ttfluttersdk/util/msg/msg.dart';

class MinePersonModel {
  final String title;
  final String imageName;
  final String url;

  MinePersonModel({this.title = '', this.imageName = '', this.url = ''});

  factory MinePersonModel.fromJson(Map<String, dynamic> json) {
    return MinePersonModel(
      title: json['title'],
      imageName: json['imageName'],
      url: json['url'],
    );
  }

  static List<MinePersonModel> getMinePersonList() {
    final toplist = [
      MinePersonModel(title: '制作记录', imageName: 'assets/my/m_0.png', url: ''),
      MinePersonModel(
        title: '用户协议',
        imageName: 'assets/my/m_1.png',
        url: 'https://docs.qq.com/doc/DV1JQRWhaZUR1b2NK',
      ),
      MinePersonModel(
        title: '隐私政策',
        imageName: 'assets/my/m_2.png',
        url: 'https://docs.qq.com/doc/DV1hxRnRyTVdWVEdo',
      ),
      MinePersonModel(
        title: '退款指引',
        imageName: 'assets/my/m_2.png',
        url: 'assets/html/refund_guide_camera(1).html',
      ),
    ];

    final contact = MinePersonModel(
      title: '联系客服',
      imageName: 'assets/my/m_3.png',
      url: '',
    );
    final useNote = MinePersonModel(
      title: '使用说明',
      imageName: 'assets/my/m_4.png',
      url: '',
    );
    if (mlIsReView) {
      // toplist.add(useNote);
    } else {
      toplist.add(contact);
      toplist.add(useNote);
    }
    return toplist;
  }
}
