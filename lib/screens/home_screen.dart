import 'package:flutter/material.dart';
import 'package:fridgeforce/screens/input_screen.dart';
import '../services/database_service.dart';
import 'recipe_overview_screen.dart';
import 'saved_recipe_screen.dart';
import 'settings/syokudata.dart';
import 'settings/contact.dart';
import 'settings/riyoukiyaku.dart';
import 'settings/profill.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool get _isAllSelected =>
      _displayedFridgeItems.isNotEmpty &&
      _selectedFridgeItems.length == _displayedFridgeItems.length;
  late Future<List<FridgeItem>> _allFridgeItemsFuture;
  List<FridgeItem> _displayedFridgeItems = [];
  final TextEditingController _searchController = TextEditingController();

  Future<void> _refreshItems() async {
    final items = await DatabaseService.instance.getFridgeItems();
    setState(() {
      _allFridgeItemsFuture = Future.value(items);
      _displayedFridgeItems = _filterAndSortFridgeItems(items);
      _selectedFridgeItems.clear();
      _selectionMode = false;
    });
  }

  // Selection state
  Set<FridgeItem> _selectedFridgeItems = {};
  bool _selectionMode = false;

  List<Category> _categories = [];
  Category? _selectedCategory;

  final Color _primaryColor = const Color.fromRGBO(112, 176, 228, 1);

  @override
  void initState() {
    super.initState();

    _loadCategories();

    _allFridgeItemsFuture = _fetchDatabaseItems();
    _allFridgeItemsFuture.then((fridgeItems) {
      setState(() {
        _displayedFridgeItems = _filterAndSortFridgeItems(fridgeItems);
      });
    });

    _searchController.addListener(() {
      _allFridgeItemsFuture.then((fridgeItems) {
        setState(() {
          _displayedFridgeItems = _filterAndSortFridgeItems(fridgeItems);
        });
      });
    });
  }

  Future<void> _loadCategories() async {
    final cats = await DatabaseService.instance.getCategories();
    setState(() {
      _categories = cats;
      _selectedCategory = null;
    });
  }

  Future<List<FridgeItem>> _fetchDatabaseItems() async {
    return await DatabaseService.instance.getFridgeItems();
  }

  List<FridgeItem> _filterAndSortFridgeItems(List<FridgeItem> fridgeItems) {
    final filteredByCategory = _selectedCategory == null
        ? fridgeItems
        : fridgeItems
              .where((item) => item.category.id == _selectedCategory!.id)
              .toList();

    final filteredBySearch = filteredByCategory
        .where(
          (t) => t.productName.toLowerCase().contains(
            _searchController.text.toLowerCase(),
          ),
        )
        .toList();

    filteredBySearch.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));

    return filteredBySearch;
  }

  void _deleteSelectedFridgeItems() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("${_selectedFridgeItems.length} 件のアイテムを削除しますか？"),
        content: Text("選択したアイテムを削除してもよろしいですか？"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text("キャンセル"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text("削除", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      _selectedFridgeItems.forEach(
        (fridgeItem) async =>
            await DatabaseService.instance.removeFridgeItem(fridgeItem.id),
      );
      _allFridgeItemsFuture = _fetchDatabaseItems();
      _allFridgeItemsFuture.then((fridgeItems) {
        setState(() {
          _displayedFridgeItems = _filterAndSortFridgeItems(fridgeItems);
          _selectedFridgeItems.clear();
          _selectionMode = false;
        });
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 254, 249, 255),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                // const を削除
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.fromARGB(255, 185, 220, 255),
                    Color.fromARGB(255, 85, 162, 244),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: const [
                  Text(
                    'FRIDGE FORCE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '冷蔵庫管理アプリ',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),

            ListTile(
              leading: const Icon(Icons.kitchen),
              title: const Text('冷蔵庫'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.menu_book),
              title: const Text('ブックマーク'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SavedRecipeScreen()),
                );
              },
            ),

            const Divider(),

            ListTile(title: const Text('設定')),

            ListTile(
              leading: const Icon(Icons.description),
              title: const Text('利用規約'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => RiyoukiyakuPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.help),
              title: const Text('アプリの使い方'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProfilePage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.chat),
              title: const Text('問い合わせ'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ContactPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.event),
              title: const Text('消費期限デフォルト設定'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SyokudataPage()),
                );
              },
            ),
          ],
        ),
      ),

      appBar: AppBar(
        title: const Text('品目リスト'),
        backgroundColor: const Color.fromARGB(255, 255, 255, 255),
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
        centerTitle: false,

        actions: _selectedFridgeItems.isNotEmpty
            ? [
                TextButton(
                  onPressed: () {
                    setState(() {
                      if (_isAllSelected) {
                        _selectedFridgeItems.clear();
                        _selectionMode = false;
                      } else {
                        _selectedFridgeItems = _displayedFridgeItems.toSet();
                        _selectionMode = true;
                      }
                    });
                  },
                  child: Text(
                    _isAllSelected ? '全解除' : '全選択',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ]
            : null,
      ),

      body: Column(
        children: [
          // Toolbar row
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              children: [
                SizedBox(width: 15),

                DropdownButton<Category?>(
                  value: _selectedCategory,
                  hint: const Text("カテゴリを選択"),
                  items: [
                    const DropdownMenuItem<Category?>(
                      value: null,
                      child: Text("全て"),
                    ),
                    ..._categories.map(
                      (cat) => DropdownMenuItem<Category?>(
                        value: cat,
                        child: Text(cat.name),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value;
                      _allFridgeItemsFuture.then((fridgeItems) {
                        _displayedFridgeItems = _filterAndSortFridgeItems(
                          fridgeItems,
                        );
                      });
                    });
                  },
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: "検索",
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        filled: true,
                        fillColor: const Color.fromARGB(
                          255,
                          240,
                          240,
                          240,
                        ), // greyish background
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            20,
                          ), // rounded border
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                        suffixIcon: const Icon(
                          Icons.search,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // List
          Expanded(
            child: FutureBuilder<List<FridgeItem>>(
              future: _allFridgeItemsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text("アイテムの読み込み中にエラーが発生しました"));
                } else {
                  if (_displayedFridgeItems.isEmpty) {
                    return const Center(child: Text("アイテムが見つかりません"));
                  }
                  return ListView.separated(
                    itemCount: _displayedFridgeItems.length,
                    separatorBuilder: (_, __) =>
                        Divider(color: Colors.grey.shade300, height: 1),
                    itemBuilder: (context, index) {
                      final fridgeItem = _displayedFridgeItems[index];
                      final isSelected = _selectedFridgeItems.contains(
                        fridgeItem,
                      );

                      final daysRemaining = fridgeItem.getDaysRemaining();
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            // Vertical color strip
                            Container(
                              width: 4,
                              height: 60,
                              color: Color(fridgeItem.category.color),
                            ),
                            const SizedBox(width: 8),
                            // Expanded ListTile
                            Expanded(
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                title: Text(
                                  fridgeItem.productName,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Memo
                                    Text(
                                      "メモ： ${fridgeItem.memo ?? ''}",
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    // Only show expiry below memo if expired
                                    if (daysRemaining < 0)
                                      Text(
                                        "消費期限切れています",
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.red.shade600,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                  ],
                                ),
                                trailing: _selectionMode
                                    ? Checkbox(
                                        value: isSelected,
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        onChanged: (checked) {
                                          setState(() {
                                            _selectionMode = true;
                                            if (checked == true) {
                                              _selectedFridgeItems.add(
                                                fridgeItem,
                                              );
                                            } else {
                                              _selectedFridgeItems.remove(
                                                fridgeItem,
                                              );
                                              if (_selectedFridgeItems
                                                  .isEmpty) {
                                                _selectionMode = false;
                                              }
                                            }
                                          });
                                        },
                                      )
                                    : daysRemaining < 0
                                    ? Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: Colors.red,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: IconButton(
                                          icon: const Icon(
                                            Icons.delete_forever,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                          padding: EdgeInsets.zero,
                                          onPressed: () async {
                                            final confirmed = await showDialog<bool>(
                                              context: context,
                                              builder: (context) => AlertDialog(
                                                title: Text(
                                                  "${fridgeItem.productName} を削除しますか？",
                                                ),
                                                content: const Text(
                                                  "このアイテムを削除してもよろしいですか？",
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.of(
                                                          context,
                                                        ).pop(false),
                                                    child: const Text("キャンセル"),
                                                  ),
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.of(
                                                          context,
                                                        ).pop(true),
                                                    child: const Text(
                                                      "削除",
                                                      style: TextStyle(
                                                        color: Colors.red,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );

                                            if (confirmed == true) {
                                              await DatabaseService.instance
                                                  .removeFridgeItem(
                                                    fridgeItem.id,
                                                  );
                                              _refreshItems();
                                            }
                                          },
                                        ),
                                      )
                                    : Text(
                                        daysRemaining > 0
                                            ? "残り ${daysRemaining}日"
                                            : "本日消費期限が切れます",
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: daysRemaining > 0
                                              ? Colors.grey.shade600
                                              : const Color.fromARGB(
                                                  255,
                                                  48,
                                                  89,
                                                  255,
                                                ),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),

                                onLongPress: () {
                                  setState(() {
                                    _selectionMode = true;
                                    _selectedFridgeItems.add(fridgeItem);
                                  });
                                },
                                onTap: () {
                                  if (_selectionMode) {
                                    setState(() {
                                      if (isSelected) {
                                        _selectedFridgeItems.remove(fridgeItem);
                                        if (_selectedFridgeItems.isEmpty)
                                          _selectionMode = false;
                                      } else {
                                        _selectedFridgeItems.add(fridgeItem);
                                      }
                                    });
                                  } else {
                                    final _nameController =
                                        TextEditingController(
                                          text: fridgeItem.productName,
                                        );
                                    final _memoController =
                                        TextEditingController(
                                          text: fridgeItem.memo ?? '',
                                        );
                                    int _selectedCategoryId =
                                        fridgeItem.category.id;
                                    DateTime _expiryDate =
                                        DateTime.fromMillisecondsSinceEpoch(
                                          fridgeItem.expiryDate,
                                        );

                                    bool _hasChanged() {
                                      return _nameController.text !=
                                              fridgeItem.productName ||
                                          _memoController.text !=
                                              (fridgeItem.memo ?? '') ||
                                          _selectedCategoryId !=
                                              fridgeItem.category.id ||
                                          _expiryDate.millisecondsSinceEpoch !=
                                              fridgeItem.expiryDate;
                                    }

                                    showDialog(
                                      context: context,
                                      builder: (context) {
                                        return StatefulBuilder(
                                          builder: (context, setDialogState) {
                                            return Dialog(
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
                                              child: SingleChildScrollView(
                                                child: Padding(
                                                  padding: const EdgeInsets.all(
                                                    16,
                                                  ),
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      // Title row
                                                      Row(
                                                        children: [
                                                          Container(
                                                            width: 6,
                                                            height: 40,
                                                            color: Color(
                                                              _categories
                                                                  .firstWhere(
                                                                    (cat) =>
                                                                        cat.id ==
                                                                        _selectedCategoryId,
                                                                  )
                                                                  .color,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width: 12,
                                                          ),
                                                          Expanded(
                                                            child: TextField(
                                                              controller:
                                                                  _nameController,
                                                              decoration: const InputDecoration(
                                                                border:
                                                                    InputBorder
                                                                        .none,
                                                                hintText: "商品名",
                                                                hintStyle: TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize: 20,
                                                                ),
                                                              ),
                                                              style: const TextStyle(
                                                                fontSize: 20,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                              onChanged: (_) =>
                                                                  setDialogState(
                                                                    () {},
                                                                  ), // trigger rebuild
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(
                                                        height: 16,
                                                      ),

                                                      // Category dropdown using ID
                                                      const Text(
                                                        "カテゴリ:",
                                                        style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize: 16,
                                                        ),
                                                      ),
                                                      DropdownButton<int>(
                                                        value:
                                                            _selectedCategoryId,
                                                        items: _categories.map((
                                                          cat,
                                                        ) {
                                                          return DropdownMenuItem<
                                                            int
                                                          >(
                                                            value: cat.id,
                                                            child: Text(
                                                              cat.name,
                                                            ),
                                                          );
                                                        }).toList(),
                                                        onChanged: (id) {
                                                          if (id != null) {
                                                            setDialogState(() {
                                                              _selectedCategoryId =
                                                                  id;
                                                            });
                                                          }
                                                        },
                                                      ),
                                                      const SizedBox(height: 8),

                                                      // Memo
                                                      const Text(
                                                        "メモ:",
                                                        style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize: 16,
                                                        ),
                                                      ),
                                                      TextField(
                                                        controller:
                                                            _memoController,
                                                        maxLength: 250,
                                                        maxLines: null,
                                                        decoration:
                                                            const InputDecoration(
                                                              hintText: "メモ",
                                                            ),
                                                        onChanged: (_) =>
                                                            setDialogState(
                                                              () {},
                                                            ), // trigger rebuild
                                                      ),
                                                      const SizedBox(height: 8),

                                                      // Expiry date picker
                                                      Row(
                                                        children: [
                                                          const Text(
                                                            "消費期限:",
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              fontSize: 16,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width: 8,
                                                          ),
                                                          TextButton(
                                                            onPressed: () async {
                                                              final picked = await showDatePicker(
                                                                context:
                                                                    context,
                                                                initialDate:
                                                                    _expiryDate,
                                                                firstDate: DateTime.now()
                                                                    .subtract(
                                                                      const Duration(
                                                                        days:
                                                                            365,
                                                                      ),
                                                                    ),
                                                                lastDate:
                                                                    DateTime.now().add(
                                                                      const Duration(
                                                                        days:
                                                                            365 *
                                                                            5,
                                                                      ),
                                                                    ),
                                                              );
                                                              if (picked !=
                                                                  null) {
                                                                setDialogState(
                                                                  () {
                                                                    _expiryDate =
                                                                        picked;
                                                                  },
                                                                );
                                                              }
                                                            },
                                                            child: Text(
                                                              "${_expiryDate.toLocal().toString().split(' ')[0]}",
                                                              style:
                                                                  const TextStyle(
                                                                    fontSize:
                                                                        16,
                                                                  ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(
                                                        height: 24,
                                                      ),

                                                      // Buttons
                                                      Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .end,
                                                        children: [
                                                          TextButton(
                                                            onPressed: () async {
                                                              final confirmed = await showDialog<bool>(
                                                                context:
                                                                    context,
                                                                builder: (context) => AlertDialog(
                                                                  title: Text(
                                                                    "${fridgeItem.productName} を削除しますか？",
                                                                  ),
                                                                  content:
                                                                      const Text(
                                                                        "このアイテムを削除してもよろしいですか？",
                                                                      ),
                                                                  actions: [
                                                                    TextButton(
                                                                      onPressed: () =>
                                                                          Navigator.of(
                                                                            context,
                                                                          ).pop(
                                                                            false,
                                                                          ),
                                                                      child: const Text(
                                                                        "キャンセル",
                                                                      ),
                                                                    ),
                                                                    TextButton(
                                                                      onPressed: () =>
                                                                          Navigator.of(
                                                                            context,
                                                                          ).pop(
                                                                            true,
                                                                          ),
                                                                      child: const Text(
                                                                        "削除",
                                                                        style: TextStyle(
                                                                          color:
                                                                              Colors.red,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              );
                                                              if (confirmed ==
                                                                  true) {
                                                                await DatabaseService
                                                                    .instance
                                                                    .removeFridgeItem(
                                                                      fridgeItem
                                                                          .id,
                                                                    );
                                                                Navigator.of(
                                                                  context,
                                                                ).pop(); // close main dialog
                                                                _refreshItems();
                                                              }
                                                            },
                                                            child: const Text(
                                                              "削除",
                                                              style: TextStyle(
                                                                color:
                                                                    Colors.red,
                                                              ),
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width: 12,
                                                          ),
                                                          TextButton(
                                                            onPressed:
                                                                _hasChanged()
                                                                ? () async {
                                                                    await DatabaseService.instance.updateFridgeItem(
                                                                      fridgeItem
                                                                          .id,
                                                                      productName:
                                                                          _nameController
                                                                              .text,
                                                                      categoryId:
                                                                          _selectedCategoryId,
                                                                      expiryDate:
                                                                          _expiryDate,
                                                                      memo: _memoController
                                                                          .text,
                                                                    );
                                                                    Navigator.of(
                                                                      context,
                                                                    ).pop();
                                                                    _refreshItems();
                                                                  }
                                                                : null, // disabled if nothing changed
                                                            child: Text(
                                                              "保存",
                                                              style: TextStyle(
                                                                color:
                                                                    _hasChanged()
                                                                    ? Colors
                                                                          .blue
                                                                    : Colors
                                                                          .grey,
                                                              ),
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width: 12,
                                                          ),
                                                          TextButton(
                                                            onPressed: () =>
                                                                Navigator.of(
                                                                  context,
                                                                ).pop(),
                                                            child: const Text(
                                                              "閉じる",
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      },
                                    );
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(right: 10.0, bottom: 10.0),
        child: _selectedFridgeItems.isEmpty
            // ─────────────── ADD FAB ───────────────
            ? SizedBox(
                width: 65,
                height: 65,
                child: FloatingActionButton(
                  backgroundColor: const Color.fromARGB(255, 85, 162, 244),
                  shape: const CircleBorder(),
                  elevation: 4,
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const InputScreen(),
                      ),
                    );
                    _refreshItems();
                  },
                  child: const Icon(Icons.add, color: Colors.white, size: 40),
                ),
              )
            // ───────── SELECTION FABs (RECIPE + DELETE) ─────────
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FloatingActionButton(
                    heroTag: "recipeFab",
                    backgroundColor: const Color.fromARGB(255, 85, 162, 244),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => RecipeOverviewScreen(
                            ingredients: _selectedFridgeItems
                                .map((item) => item.productName)
                                .toList(),
                          ),
                        ),
                      );
                    },
                    child: const Icon(
                      Icons.assignment_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FloatingActionButton(
                    heroTag: "deleteFab",
                    backgroundColor: Colors.red,
                    onPressed: _deleteSelectedFridgeItems,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                ],
              ),
      ),
    );
  }
}
