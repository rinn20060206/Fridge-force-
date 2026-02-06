import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'camera_screen.dart';
import '../services/database_service.dart';
import '../services/notification.dart';
import '../services/normalization.dart';

class InputScreen extends StatefulWidget {
  final FridgeItem? existingItem;
  const InputScreen({Key? key, this.existingItem}) : super(key: key);
  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  final TextEditingController _itemController = TextEditingController();
  final TextEditingController _beforeDaysController = TextEditingController(
    text: '5',
  );
  final TextEditingController _memoController = TextEditingController();

  final categoryDropdownFieldKey = GlobalKey<FormFieldState>();

  DateTime _registrationDate = DateTime.now();
  DateTime _afterDate = DateTime.now().add(const Duration(days: 1));

  int? _selectedCategoryId;
  Color _selectedCategoryColor = const Color.fromARGB(255, 166, 206, 239);

  List<Category> _categories = [];

  final Color _primaryColor = const Color.fromARGB(255, 156, 205, 244);

  @override
  @override
  void initState() {
    super.initState();
    _loadCategories();

    _itemController.addListener(() {
      setState(() {});
    });

    if (widget.existingItem != null) {
      final item = widget.existingItem!;
      _itemController.text = item.productName;
      _registrationDate = DateTime.fromMillisecondsSinceEpoch(
        item.creationDate,
      );
      _afterDate = DateTime.fromMillisecondsSinceEpoch(item.expiryDate);
      _beforeDaysController.text = item.daysBefore.toString();
      _memoController.text = item.memo ?? "";
      _selectedCategoryId = item.category.id;
      _selectedCategoryColor = Color(item.category.color);
    }
  }

  Future<void> _loadCategories() async {
    final categories = await DatabaseService.instance.getCategories();
    setState(() => _categories = categories.toList());
  }

  Future<void> _pickDate(
    BuildContext context,
    DateTime current,
    Function(DateTime) onPicked,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) onPicked(picked);
  }

  void _pickColor(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('色を選択'),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: _selectedCategoryColor,
            onColorChanged: (color) {
              setState(() => _selectedCategoryColor = color);
            },
          ),
        ),
        actions: [
          TextButton(
            child: const Text('閉じる'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400),
      border: const OutlineInputBorder(),
    );
  }

  Widget _buildDatePickerRow(
    String label,
    DateTime date,
    VoidCallback onPressed,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const SizedBox(width: 30),
          Text('$label ', style: const TextStyle(fontSize: 15)),
          const SizedBox(width: 80),
          SizedBox(
            width: 120,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color.fromARGB(255, 203, 202, 202),
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                DateFormat('yyyy/MM/dd').format(date),
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 30,
            height: 30,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(4),
                minimumSize: const Size(24, 24),
                backgroundColor: _primaryColor,
              ),
              child: const Icon(
                Icons.calendar_today,
                size: 17,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: false,
        title: Text('品目登録'),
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
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: FloatingActionButton(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: Color.fromARGB(255, 172, 172, 172),
                              width: 2.0,
                            ),
                          ),
                          backgroundColor: Colors.white,
                          foregroundColor: Color.fromARGB(255, 168, 168, 168),
                          elevation: 0,
                          onPressed: () async {
                            // Call this function before you initialize your camera or ML Kit detector
                            await requestCameraPermission();
                            final dates = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CameraScreen(),
                              ),
                            );
                            if (dates != null && dates.isNotEmpty) {
                              setState(() => _afterDate = dates[0]);

                              // Show a SnackBar to indicate the date was updated
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    "消費期限が ${DateFormat('yyyy/MM/dd').format(_afterDate)} に更新されました",
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                          child: const Icon(Icons.camera_alt, size: 40),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
                SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Autocomplete<String>(
                        optionsBuilder: (TextEditingValue textEditingValue) async {
                          final allExpDates = await DatabaseService.instance
                              .getAllDefaultExpDates();

                          // Always return all if the field is empty, otherwise filter
                          final normalizedInput = ItemNameNormalizer.normalize(
                            textEditingValue.text,
                          );
                          return allExpDates
                              .map((e) => e['name'] as String)
                              .where(
                                (name) => ItemNameNormalizer.normalize(
                                  name,
                                ).contains(normalizedInput),
                              )
                              .toList();
                        },
                        onSelected: (String selection) {
                          _itemController.text = selection;
                        },
                        fieldViewBuilder:
                            (
                              context,
                              controller,
                              focusNode,
                              onEditingComplete,
                            ) {
                              // Sync controller with your state
                              controller.addListener(
                                () => _itemController.text = controller.text,
                              );

                              // Show suggestions when field is tapped
                              focusNode.addListener(() {
                                if (focusNode.hasFocus) {
                                  controller.text =
                                      controller.text; // trigger options view
                                }
                              });

                              return TextFormField(
                                controller: controller,
                                focusNode: focusNode,
                                onEditingComplete: onEditingComplete,
                                decoration: InputDecoration(
                                  hintText: '品目名',
                                  border: const OutlineInputBorder(),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 18,
                                  ),
                                  // Clear button
                                  suffixIcon: controller.text.isEmpty
                                      ? null
                                      : IconButton(
                                          icon: const Icon(
                                            Icons.clear,
                                            size: 18,
                                          ),
                                          onPressed: () {
                                            controller.clear();
                                            _itemController.clear();
                                          },
                                        ),
                                ),
                              );
                            },
                        optionsViewBuilder: (context, onSelected, options) {
                          return Align(
                            alignment: Alignment.topLeft,
                            child: Material(
                              elevation: 4,
                              child: SizedBox(
                                height: options.length * 48.0,
                                child: ListView.builder(
                                  padding: EdgeInsets.zero,
                                  itemCount: options.length,
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                        final option = options.elementAt(index);
                                        return ListTile(
                                          title: Text(option),
                                          onTap: () => onSelected(option),
                                        );
                                      },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    OutlinedButton(
                      onPressed: _itemController.text.trim().isEmpty
                          ? null
                          : () async {
                              final expDate = await DatabaseService.instance
                                  .getDefaultExpDatesByName(
                                    _itemController.text.trim(),
                                  );
                              if (expDate != null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("デフォルト値見つかりました"),
                                  ),
                                );
                                setState(
                                  () => _afterDate = _registrationDate.add(
                                    Duration(days: expDate),
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("デフォルト値見つかりませんでした"),
                                  ),
                                );
                              }
                            },
                      child: const Text(
                        "デフォルト",
                        style: TextStyle(color: Colors.white, fontSize: 11),
                        textAlign: TextAlign.center,
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: _itemController.text.trim().isEmpty
                            ? Colors
                                  .grey
                                  .shade400 // grey out when empty
                            : _primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        fixedSize: const Size(110, 40),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),
                const Divider(
                  height: 20,
                  thickness: 1,
                  color: Color.fromARGB(255, 164, 164, 164),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // Category Dropdown (left/middle)
                    Expanded(
                      child: DropdownButtonFormField<int?>(
                        isExpanded: true,
                        key: categoryDropdownFieldKey,
                        value: _selectedCategoryId,
                        hint: const Text('カテゴリーを選択'),
                        dropdownColor: Colors.white,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 15,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 133, 133, 133),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 129, 129, 129),
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: [
                          ..._categories.map(
                            (cat) => DropdownMenuItem<int>(
                              value: cat.id,
                              child: Row(
                                children: [
                                  // Color preview circle
                                  Container(
                                    width: 16,
                                    height: 16,
                                    decoration: BoxDecoration(
                                      color: Color(cat.color),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(cat.name),
                                ],
                              ),
                            ),
                          ),
                          const DropdownMenuItem<int>(
                            value: -1,
                            child: Text('+ 新しいカテゴリーを作成'),
                          ),
                        ],
                        onChanged: (selectedId) async {
                          if (selectedId == -1) {
                            // Add new category dialog
                            final result = await showDialog(
                              context: context,
                              builder: (context) {
                                final TextEditingController
                                newCategoryController = TextEditingController();
                                newCategoryController.text = "";
                                Color newCategoryColor = _primaryColor;
                                return StatefulBuilder(
                                  builder: (context, setStateDialog) {
                                    return AlertDialog(
                                      title: const Text('新しいカテゴリーを作成'),
                                      content: Row(
                                        children: [
                                          Expanded(
                                            child: TextField(
                                              controller: newCategoryController,
                                              decoration: const InputDecoration(
                                                hintText: 'カテゴリー名',
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          GestureDetector(
                                            onTap: () async {
                                              await showDialog(
                                                context: context,
                                                builder: (_) => AlertDialog(
                                                  title: const Text('色を選択'),
                                                  content: SingleChildScrollView(
                                                    child: ColorPicker(
                                                      pickerColor:
                                                          newCategoryColor,
                                                      onColorChanged: (color) =>
                                                          setStateDialog(
                                                            () =>
                                                                newCategoryColor =
                                                                    color,
                                                          ),
                                                    ),
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                            context,
                                                          ),
                                                      child: const Text('OK'),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                            child: Container(
                                              width: 40,
                                              height: 40,
                                              decoration: BoxDecoration(
                                                color: newCategoryColor,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: Colors.grey.shade400,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(null),
                                          child: const Text('キャンセル'),
                                        ),
                                        ElevatedButton(
                                          onPressed: () {
                                            final name = newCategoryController
                                                .text
                                                .trim();
                                            if (name.isEmpty) return;
                                            Navigator.of(context).pop({
                                              "name": name,
                                              "color": newCategoryColor.value,
                                            });
                                          },
                                          child: const Text('作成'),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                            );

                            // Add new category if created
                            if (result != null) {
                              final name = result["name"];
                              final color = result["color"];
                              final newId = await DatabaseService.instance
                                  .addCategory(name, color);

                              setState(() {
                                _categories.add(
                                  Category(id: newId, name: name, color: color),
                                );
                                _selectedCategoryId = newId;
                              });
                            }
                          } else {
                            // Existing category selected
                            setState(() {
                              _selectedCategoryId = selectedId;
                            });
                          }
                        },
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Edit Button (only for existing category)
                    if (_selectedCategoryId != null &&
                        _selectedCategoryId != -1)
                      IconButton(
                        onPressed: () async {
                          final categoryToEdit = _categories.firstWhere(
                            (c) => c.id == _selectedCategoryId,
                          );

                          final result = await showDialog(
                            context: context,
                            builder: (context) {
                              final TextEditingController editController =
                                  TextEditingController(
                                    text: categoryToEdit.name,
                                  );
                              Color editColor = Color(categoryToEdit.color);

                              return StatefulBuilder(
                                builder: (context, setStateDialog) {
                                  return AlertDialog(
                                    title: const Text('カテゴリーを編集'),
                                    content: Row(
                                      children: [
                                        Expanded(
                                          child: TextField(
                                            controller: editController,
                                            decoration: const InputDecoration(
                                              hintText: 'カテゴリー名',
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        GestureDetector(
                                          onTap: () async {
                                            await showDialog(
                                              context: context,
                                              builder: (_) => AlertDialog(
                                                title: const Text('色を選択'),
                                                content: SingleChildScrollView(
                                                  child: ColorPicker(
                                                    pickerColor: editColor,
                                                    onColorChanged: (color) =>
                                                        setStateDialog(
                                                          () =>
                                                              editColor = color,
                                                        ),
                                                  ),
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(context),
                                                    child: const Text('OK'),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                          child: Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: editColor,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.grey.shade400,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(null),
                                        child: const Text('キャンセル'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          final name = editController.text
                                              .trim();
                                          if (name.isEmpty) return;
                                          Navigator.of(context).pop({
                                            "name": name,
                                            "color": editColor.value,
                                          });
                                        },
                                        child: const Text('保存'),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                          );

                          if (result != null) {
                            final updatedName = result["name"];
                            final updatedColor = result["color"];

                            // Update the database
                            await DatabaseService.instance.updateCategoryColor(
                              categoryToEdit.id,
                              updatedColor,
                            );
                            // TODO: implement updateCategoryName in DB if you want to edit names
                            // await DatabaseService.instance.updateCategoryName(categoryToEdit.id, updatedName);

                            // Replace the category in the local list
                            setState(() {
                              final index = _categories.indexWhere(
                                (c) => c.id == categoryToEdit.id,
                              );
                              if (index != -1) {
                                _categories[index] = Category(
                                  id: categoryToEdit.id,
                                  name: updatedName,
                                  color: updatedColor,
                                );
                              }
                            });
                          }
                        },
                        icon: Icon(Icons.edit, color: _primaryColor),
                        tooltip: 'カテゴリー編集',
                      ),

                    // Trash Can Button (always visible)
                    IconButton(
                      onPressed:
                          (_selectedCategoryId == null ||
                              _selectedCategoryId == -1)
                          ? null
                          : () async {
                              final categoryToDelete = _categories.firstWhere(
                                (c) => c.id == _selectedCategoryId,
                              );

                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    title: const Text('確認'),
                                    content: Text(
                                      '「${categoryToDelete.name}」を削除しますか？',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(false),
                                        child: const Text('キャンセル'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(true),
                                        child: const Text('削除'),
                                      ),
                                    ],
                                  );
                                },
                              );

                              if (confirmed == true) {
                                await DatabaseService.instance.deleteCategory(
                                  _selectedCategoryId!,
                                );
                                setState(() {
                                  _categories.removeWhere(
                                    (c) => c.id == _selectedCategoryId,
                                  );
                                  _selectedCategoryId = null;
                                });
                              }
                            },
                      icon: Icon(
                        Icons.delete,
                        color:
                            (_selectedCategoryId == null ||
                                _selectedCategoryId == -1)
                            ? Colors.grey
                            : _primaryColor,
                      ),
                      tooltip: 'カテゴリー削除',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(
                  height: 20,
                  thickness: 1,
                  color: Color.fromARGB(255, 164, 164, 164),
                ),
                const SizedBox(height: 12),
                _buildDatePickerRow(
                  '登録日　',
                  _registrationDate,
                  () => _pickDate(context, _registrationDate, (picked) {
                    setState(() => _registrationDate = picked);
                  }),
                ),
                const SizedBox(height: 12),
                _buildDatePickerRow(
                  '消費期限',
                  _afterDate,
                  () => _pickDate(context, _afterDate, (picked) {
                    setState(() => _afterDate = picked);
                  }),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const SizedBox(width: 30),
                    const Text('通知'),
                    const SizedBox(width: 190),
                    SizedBox(
                      width: 50,
                      height: 40,
                      child: TextFormField(
                        controller: _beforeDaysController,
                        decoration: _inputDecoration(''),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text('日前'),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(
                  height: 25,
                  thickness: 1,
                  color: Color.fromARGB(255, 164, 164, 164),
                ),
                const SizedBox(height: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Limit reached message (shown only at 250)
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _memoController,
                      builder: (context, value, _) {
                        final isLimitReached = value.text.length == 250;

                        if (!isLimitReached) return const SizedBox.shrink();

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '文字数の上限に達しました',
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      },
                    ),

                    // Character counter
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _memoController,
                      builder: (context, value, _) {
                        final length = value.text.length;
                        final isLimitReached = length == 250;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '$length / 250',
                            style: TextStyle(
                              fontSize: 12,
                              color: isLimitReached
                                  ? Colors.red
                                  : Colors.grey.shade600,
                            ),
                          ),
                        );
                      },
                    ),

                    // Memo input with visual indication
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _memoController,
                      builder: (context, value, _) {
                        final isLimitReached = value.text.length == 250;

                        return TextFormField(
                          controller: _memoController,
                          maxLength: 250,
                          maxLines: 3,
                          decoration: _inputDecoration('メモ').copyWith(
                            counterText: '',
                            filled: true,
                            fillColor: isLimitReached
                                ? Colors.red.withOpacity(0.05)
                                : Colors.white,
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: isLimitReached
                                    ? Colors.red
                                    : const Color.fromARGB(255, 203, 202, 202),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: isLimitReached
                                    ? Colors.red
                                    : Theme.of(context).colorScheme.primary,
                                width: 2,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // 保存ボタン
                Center(
                  child: SizedBox(
                    width: 140,
                    child: ElevatedButton(
                      onPressed:
                          (_itemController.text.trim().isEmpty ||
                              _selectedCategoryId == null)
                          ? null
                          : () async {
                              int daysBefore =
                                  int.tryParse(_beforeDaysController.text) ?? 1;

                              // 消費期限チェック
                              if (_afterDate.isBefore(_registrationDate) ||
                                  (_afterDate.year == _registrationDate.year &&
                                      _afterDate.month ==
                                          _registrationDate.month &&
                                      _afterDate.day ==
                                          _registrationDate.day)) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("消費期限は購入日より前に設定できません"),
                                  ),
                                );
                                return;
                              }

                              // もしカテゴリが選択されていて色が変更されていたら、DB更新
                              if (_selectedCategoryId != null) {
                                final currentCategory = _categories.firstWhere(
                                  (c) => c.id == _selectedCategoryId,
                                );
                                if (currentCategory.color !=
                                    _selectedCategoryColor.value) {
                                  await DatabaseService.instance
                                      .updateCategoryColor(
                                        _selectedCategoryId!,
                                        _selectedCategoryColor.value,
                                      );

                                  // Update _categories list to keep UI in sync
                                  final index = _categories.indexWhere(
                                    (c) => c.id == _selectedCategoryId,
                                  );
                                  if (index != -1) {
                                    _categories[index] = Category(
                                      id: _selectedCategoryId!,
                                      name: currentCategory.name,
                                      color: _selectedCategoryColor.value,
                                    );
                                  }
                                }
                              }

                              // 新規追加 or 編集更新
                              if (widget.existingItem == null) {
                                await DatabaseService.instance.addFridgeItem(
                                  productName: _itemController.text,
                                  categoryId: _selectedCategoryId!,
                                  creationDate: _registrationDate,
                                  expiryDate: _afterDate,
                                  daysBefore: daysBefore,
                                  memo: _memoController.text,
                                );
                              } else {
                                await DatabaseService.instance.updateFridgeItem(
                                  widget.existingItem!.id,
                                  productName: _itemController.text,
                                  categoryId: _selectedCategoryId!,
                                  creationDate: _registrationDate,
                                  expiryDate: _afterDate,
                                  daysBefore: daysBefore,
                                  memo: _memoController.text,
                                );
                              }

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('保存しました')),
                              );

                              // Schedule and show notifications...
                              NotificationService().scheduleNotification(
                                id: DateTime.now().millisecondsSinceEpoch
                                    .remainder(2147483647),
                                title: "食品の賞味期限が近づいています",
                                body: "${_itemController.text}の賞味期限が近づいています",
                                daysLater: _afterDate
                                    .subtract(Duration(days: daysBefore))
                                    .difference(DateTime.now())
                                    .inDays,
                                payload: "idk",
                              );

                              NotificationService().showNotification(
                                id: DateTime.now().millisecondsSinceEpoch
                                    .remainder(2147483647),
                                title: "食品の賞味期限が近づいています",
                                body: "${_itemController.text}の賞味期限が近づいています",
                                payload: "idk",
                              );

                              // Reset form
                              Navigator.pop(context);
                            },

                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor:
                            (_itemController.text.trim().isEmpty ||
                                _selectedCategoryId == null)
                            ? Colors.grey.shade400
                            : _primaryColor,
                      ),
                      child: const Text(
                        '保存',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// UTIL

Future<void> requestCameraPermission() async {
  var status = await Permission.camera.status;
  if (!status.isGranted) {
    status = await Permission.camera.request();
    if (!status.isGranted) {
      // The user denied the permission.
      // Handle this case, e.g., by showing a dialog.
      print('Camera permission is required.');
    }
  }
}
