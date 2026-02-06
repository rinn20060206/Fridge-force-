import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String selectedValue = "1";
  String selectedValue1 = "10";

  var selectedTags = <String>[];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('アプリの使い方'),
        centerTitle: false,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.fromARGB(255, 185, 220, 255),
                Color.fromARGB(255, 85, 162, 244),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              alignment: Alignment.centerLeft,
              width: 500,
              height: 500,
              child: Image.asset('assets/assets/one.png'),
            ),
            SizedBox(height: 20),
            Text(
              '① キーワード検索　多い食材の中から特定のものを探すことができます。',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 10),
            Text(
              '② カテゴリー表示　野菜やお肉などカテゴリー別で表示できます。',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 10),
            Text('③ レシピ提案　食材を選択してから提案できます。', style: TextStyle(fontSize: 18)),
            SizedBox(height: 10),
            Text('④ 削除　食材を選択してからまとめて削除できます。', style: TextStyle(fontSize: 18)),
            SizedBox(height: 10),
            Text('⑤ 食材を選択するチェックボックス。', style: TextStyle(fontSize: 18)),
            SizedBox(height: 20),
            Container(
              alignment: Alignment.centerLeft,
              width: 500,
              height: 500,
              child: Image.asset('assets/assets/two.png'),
            ),
            SizedBox(height: 10),
            Text(
              '① カメラ起動　賞味期限を読み取り、消費期限を自動入力します。',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 10),
            Text('② 品目名を入力します。', style: TextStyle(fontSize: 18)),
            SizedBox(height: 10),
            Text(
              '③ 消費期限デフォルトボタン　消費期限デフォルト設定画面で設定したキーワードと日数を消費期限入力に反映させます。',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 10),
            Text('④ カテゴリー選択　カテゴリーを選択 & 作成します', style: TextStyle(fontSize: 18)),
            SizedBox(height: 10),
            Text('⑤ 登録日 & 消費期限入力欄', style: TextStyle(fontSize: 18)),
            SizedBox(height: 10),
            Text(
              '⑥ 通知設定　消費期限がきれる ○ 日前に通知を送ります。',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 10),
            Text('⑦ メモ入力欄', style: TextStyle(fontSize: 18)),
            SizedBox(height: 10),
            Text('⑧ 保存ボタン', style: TextStyle(fontSize: 18)),
            SizedBox(height: 20),
            Container(
              alignment: Alignment.centerLeft,
              width: 500,
              height: 500,
              child: Image.asset('assets/assets/three.jpg'),
            ),

            Text(
              'このページでは生食材のデフォルト消費期限を設定しておくページです。',
              style: TextStyle(fontSize: 18),
            ),
            Text(
              'ここで設定したものは品目登録画面 ③ のボタンで消費期限に反映されるようになります。',
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
