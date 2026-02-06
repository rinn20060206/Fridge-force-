# 冷蔵庫管理アプリ 仕様設計書

**バージョン:** 1.0.0  
**作成日:** 2026年2月6日  
**プラットフォーム:** Flutter (iOS/Android)

---

## 目次

1. [アプリ概要](#1-アプリ概要)
2. [技術スタック](#2-技術スタック)
3. [機能要件](#3-機能要件)
4. [画面設計](#4-画面設計)
5. [API設計](#6-api設計)
6. [通知設計](#7-通知設計)

---

## 1. アプリ概要

### 1.1 アプリ名
**fridge force 冷倉庫管理×レシピ提案**

### 1.2 目的
- 冷蔵庫内の食材を効率的に管理
- 賞味期限切れを防ぐ通知機能
- 手持ちの食材からAIがレシピを提案
- 食品ロスの削減

### 1.3 主要機能
1. 食材登録・管理
2. 賞味期限管理・通知
3. Gemini APIによるレシピ提案
4. 食材検索・フィルタリング
5. 統計・レポート機能

---

## 2. 技術スタック

### 2.1 フロントエンド
- **Framework:** Flutter 3.x
- **言語:** Dart 3.x
- **状態管理:** Provider / Riverpod
- **ナビゲーション:** go_router

### 2.2 データベース
- **ローカルDB:** sqflite (SQLite)
- **キャッシュ:** shared_preferences

### 2.3 外部API
- **AI:** Google Gemini API (gemini-pro)
- **通知:** flutter_local_notifications

### 2.4 その他ライブラリ
- intl (日付フォーマット)
- image_picker (将来的な写真機能用)
- fl_chart (統計グラフ)

---

## 3. 機能要件

### 3.1 食材管理機能

#### 3.1.1 食材登録
- SQLマスタから食材を選択
- カテゴリ別分類（野菜、肉、魚、調味料など）
- 賞味期限/消費期限入力
- メモ機能

#### 3.1.2 食材編集・削除
- 登録済み食材の編集
- 使い切った食材の削除
- 一括削除機能

#### 3.1.3 食材検索・フィルタ
- 名前検索
- カテゴリフィルタ
- 賞味期限ソート

### 3.2 賞味期限管理機能

#### 3.2.1 期限表示
- 期限までの日数をカラー表示
  - 青：当日
  - 赤：期限切れ

#### 3.2.2 通知機能
- 通知日のカスタマイズ（デフォルト：３日前）

### 3.3 レシピ提案機能

#### 3.3.1 Gemini API連携
- 冷蔵庫内の食材リストを送信
- レシピ提案を受信
- 複数レシピの表示

#### 3.3.2 レシピ表示
- 材料リスト
- 調理手順
- 調理時間
- お気に入り保存機能

## 4. 画面設計

### 4.1 画面構成

#### 4.1.1 サイドバー（画面左部）
1. **ホーム**（冷蔵庫アイコン）
2. **ブックマーク**（本アイコン）
3. **利用規約**（紙アイコン）
4. **アプリの使い方**（？アイコン）
5. **問い合わせ**（吹き出しアイコン）
6. **消費期限デフォルト設定**（カレンダーアイコン）
      
#### 4.1.2 フローティングアクションボタン
- 食材追加ボタン（+アイコン）
- 全画面で常時表示

### 4.2 各画面詳細

#### 4.2.1 ホーム画面
**目的:** 冷蔵庫内の食材一覧表示

**表示要素:**
- 検索バー
- カテゴリー別表示
- 食材リスト
  - 食材名
  - 賞味期限（カラー表示）
  - カテゴリアイコン

**アクション:**
- タップ→食材詳細画面へ
- 長押し→選択状態

#### 4.2.2 食材追加画面
**目的:** 新しい食材の登録

**入力フォーム:**
1. カテゴリ選択
2. 消費期限画像認識
3. 食材名
4. 通知何日まえか
5. 賞味期限
6. メモ（任意）

#### 4.2.3 食材詳細画面
**目的:** 食材情報の詳細表示

**表示要素:**
- 食材名
- 消費期限
- カテゴリ
- メモ


#### 4.2.4 レシピ詳細画面
**目的:** レシピの詳細表示

**表示要素:**
- レシピ名
- 調理時間
- 難易度
- 材料リスト（分量付き）
- 調理手順（番号付き）
- お気に入りボタン



## 5. API設計

### 5.1 Gemini API連携

#### 5.1.1 エンドポイント
```
POST https://generativelanguage.googleapis.com/v1/models/gemini-pro:generateContent
```

#### 5.1.2 リクエスト形式

```dart
final prompt = '''
以下の食材を使って、美味しいレシピを3つ提案してください。

【手持ちの食材】
$ingredientsList

【条件】
- 人数: $numberOfPeople人分
- 調理時間: $cookingTime分以内
- 優先的に使いたい食材: $priorityIngredients（賞味期限が近い）

【出力形式】
各レシピについて以下の情報をJSON形式で返してください：
{
  "recipes": [
    {
      "title": "レシピ名",
      "cookingTime": 調理時間（分）,
      "difficulty": "簡単/普通/難しい",
      "ingredients": [
        {"name": "材料名", "quantity": "分量"}
      ],
      "steps": [
        "手順1",
        "手順2"
      ]
    }
  ]
}
''';
```

#### 5.1.3 レスポンス処理

```dart
class RecipeResponse {
  final List<Recipe> recipes;
  
  RecipeResponse.fromJson(Map<String, dynamic> json)
      : recipes = (json['recipes'] as List)
            .map((r) => Recipe.fromJson(r))
            .toList();
}

class Recipe {
  final String title;
  final int cookingTime;
  final String difficulty;
  final List<Ingredient> ingredients;
  final List<String> steps;
  
  Recipe.fromJson(Map<String, dynamic> json)
      : title = json['title'],
        cookingTime = json['cookingTime'],
        difficulty = json['difficulty'],
        ingredients = (json['ingredients'] as List)
            .map((i) => Ingredient.fromJson(i))
            .toList(),
        steps = List<String>.from(json['steps']);
}
```

---

## 6. 通知設計

### 6.1 通知タイプ

#### 6.1.1 賞味期限通知
- **3日前通知**
  - タイトル: 「賞味期限が近づいています」
  - 本文: 「{食材名}の賞味期限まであと3日です」
  
- **1日前通知**
  - タイトル: 「明日が賞味期限です！」
  - 本文: 「{食材名}の賞味期限は明日です」
  
- **当日通知**
  - タイトル: 「本日が賞味期限です！」
  - 本文: 「{食材名}の賞味期限は今日までです」

#### 6.1.2 期限切れ通知
- **タイトル:** 「期限切れの食材があります」
- **本文:** 「{食材名}が期限切れです。確認してください」

### 6.2 通知スケジュール

```dart
// 毎日指定時刻にチェック
await flutterLocalNotificationsPlugin.zonedSchedule(
  0,
  'title',
  'body',
  _nextInstanceOf(9, 0), // 9:00
  const NotificationDetails(...),
  androidAllowWhileIdle: true,
  uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
  matchDateTimeComponents: DateTimeComponents.time,
);
```

### 6.3 通知タップ時の動作
- アプリ起動
- 該当食材の詳細画面へ遷移

---

---

**作成者:** システム設計チーム  
**最終更新:** 2026年2月6日
