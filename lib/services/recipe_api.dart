import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RecipeScreen extends StatefulWidget {
  const RecipeScreen({Key? key}) : super(key: key);

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  final List<Map<String, String>> _translatedItems = [];
  bool _isLoading = false;

  String? _recipeTitle;
  int? _calories;

  // Example ingredients
  final List<String> ingredients = ["たまねぎ", "にんじん", "じゃがいも"];

  Future<void> fetchTranslations() async {
    setState(() {
      _translatedItems.clear();
      _recipeTitle = null;
      _calories = null;
      _isLoading = true;
    });

    final uri = Uri.parse("http://127.0.0.1:8000/stream");
    final request = http.Request('POST', uri);
    request.headers['Content-Type'] = 'application/json';
    request.body = jsonEncode({"ingredients": ingredients});

    final response = await request.send();

    response.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(
          (line) {
            if (line.trim().isEmpty) return;

            final data = jsonDecode(line) as Map<String, dynamic>;

            setState(() {
              switch (data['type']) {
                case 'recipe':
                  _recipeTitle = data['title'];
                  break;

                case 'ingredient':
                  _translatedItems.add({data['jp']: data['en']});
                  break;

                case 'calories':
                  _calories = data['value'];
                  break;
              }
            });
          },
          onDone: () {
            setState(() {
              _isLoading = false;
            });
          },
          onError: (error) {
            debugPrint("Stream error: $error");
            setState(() {
              _isLoading = false;
            });
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Recipe Suggestion")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElevatedButton(
              onPressed: _isLoading ? null : fetchTranslations,
              child: Text(_isLoading ? "Loading..." : "Generate Recipe"),
            ),

            const SizedBox(height: 16),

            if (_recipeTitle != null) ...[
              Text(
                _recipeTitle!,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],

            if (_calories != null) ...[
              const SizedBox(height: 4),
              Text(
                "🔥 推定カロリー：$_calories kcal",
                style: const TextStyle(fontSize: 16),
              ),
            ],

            const SizedBox(height: 16),

            const Text(
              "材料",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Expanded(
              child: ListView.builder(
                itemCount: _translatedItems.length,
                itemBuilder: (context, index) {
                  final item = _translatedItems[index];
                  final jp = item.keys.first;
                  final en = item.values.first;

                  return ListTile(
                    leading: Text("${index + 1}"),
                    title: Text("$jp → $en"),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
