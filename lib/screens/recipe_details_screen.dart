import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

const IP_ADDRESS = "https://sushi-production-539f.up.railway.app/";

String recipeNameToFileName(String recipeName) {
  final hash = sha1.convert(utf8.encode(recipeName)).toString();
  return hash.substring(0, 10); // short safe filename
}

class RecipeDetailsScreen extends StatefulWidget {
  final String recipeName;
  const RecipeDetailsScreen({required this.recipeName, Key? key})
      : super(key: key);

  @override
  _RecipeDetailsScreenState createState() => _RecipeDetailsScreenState();
}

class _RecipeDetailsScreenState extends State<RecipeDetailsScreen> {
  Map<String, dynamic>? _meal;
  bool _loading = true;
  String? _error;
  bool _isBookmarked = false;

  @override
  void initState() {
    super.initState();
    _fetchMealDetails();
  }

  Future<void> _checkIfBookmarked() async {
    if (_meal == null) return;

    final name = _meal!['recipeName'];
    final fileName = recipeNameToFileName(name);

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName.json');

    setState(() {
      _isBookmarked = file.existsSync();
    });
  }

  Future<void> _fetchMealDetails() async {
    final uri = Uri.parse("${IP_ADDRESS}details/${widget.recipeName}");
    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        setState(() {
          _meal = data;
          _loading = false;
        });

        
        await _checkIfBookmarked();
      } else {
        setState(() {
          _loading = false;
          _error = "レシピの取得に失敗しました (コード: ${response.statusCode})";
        });
      }
    } catch (e) {
      setState(() {
        _loading = false;
        _error = "エラーが発生しました: $e";
      });
    }
  }

  
  Future<void> _launchAmazonUrl() async {
    // 現在表示しているレシピ名を取得
    final String keyword = _meal?['recipeName'] ?? widget.recipeName;

    // Amazonでそのキーワードを検索するURLを作る
    final Uri url = Uri.https('www.amazon.co.jp', '/s', {
      'k': keyword,                 // 検索ワード
      'tag': 'rinn206-22' 
    });

    try {
      // mode: LaunchMode.externalApplication
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        throw Exception('Could not launch $url');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('リンクを開けませんでした')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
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
        title: Text(_meal?['recipeName'] ?? widget.recipeName),
        actions: [
          IconButton(
            icon: Icon(_isBookmarked ? Icons.bookmark : Icons.add),
            tooltip: _isBookmarked ? 'すでにブックマーク済み' : 'ブックマークに追加',
            onPressed: _isBookmarked
                ? null
                : () async {
                    if (_meal == null) return;

                    final name = _meal?['recipeName'];
                    final fileName = recipeNameToFileName(name);

                    final dir = await getApplicationDocumentsDirectory();
                    final file = File('${dir.path}/$fileName.json');

                    await file.writeAsString(jsonEncode(_meal));

                    setState(() {
                      _isBookmarked = true;
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('ブックマークに追加しました')),
                    );
                  },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // タイトル
                        Text(
                          _meal?['recipeName'] ?? "",
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // 説明
                        if (_meal?['description'] != null)
                          Text(
                            _meal!['description'],
                            style: const TextStyle(fontSize: 16, height: 1.5),
                          ),
                        const SizedBox(height: 20),

                        // 調理時間
                        if (_meal?['prepTime'] != null)
                          Text(
                            "準備時間: ${_meal!['prepTime']}",
                            style: const TextStyle(fontSize: 18),
                          ),
                        if (_meal?['coolTime'] != null)
                          Text(
                            "冷却時間: ${_meal!['coolTime']}",
                            style: const TextStyle(fontSize: 18),
                          ),
                        const SizedBox(height: 24),

                        // 材料
                        const Text(
                          "材料",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),

                        ...(_meal?['ingredients'] as List<dynamic>).map(
                          (ing) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              "・${ing['item']}：${ing['quantity']}",
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        
                        const Text(
                          "作り方",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _meal?['instructions'] ?? "",
                          style: const TextStyle(fontSize: 16, height: 1.6),
                        ),
                        const SizedBox(height: 32), 
                        SizedBox(
                          width: double.infinity, 
                          child: ElevatedButton.icon(
                            onPressed: _launchAmazonUrl, 
                            icon: const Icon(Icons.shopping_cart),
                            label: const Text(
                              "Amazonで材料を探す",
                              style: TextStyle(fontSize: 16),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange, // Amazonっぽい色
                              foregroundColor: Colors.white, // 文字色
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
    );
  }
}