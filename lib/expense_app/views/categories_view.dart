import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/expense_state.dart';

class CategoriesView extends StatefulWidget {
  const CategoriesView({super.key});

  @override
  State<CategoriesView> createState() => _CategoriesViewState();
}

class _CategoriesViewState extends State<CategoriesView> with SingleTickerProviderStateMixin {
  final ExpenseState _state = ExpenseState();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _state.addListener(_onStateChange);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _state.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  // Dialog thêm danh mục con (Sub-category)
  void _showAddSubCategoryDialog(CategoryItem parentCategory) {
    final subController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Thêm mục con cho "${parentCategory.name}"',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: subController,
            decoration: InputDecoration(
              hintText: 'Ví dụ: Đổ xăng, Cà phê...',
              filled: true,
              fillColor: const Color(0xFFF1F5F9),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                final text = subController.text.trim();
                if (text.isNotEmpty) {
                  _state.addSubCategory(parentCategory.id, text);
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Đã thêm mục con "$text"')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E3A8A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Thêm mục con'),
            ),
          ],
        );
      },
    );
  }

  // Dialog thêm danh mục cha mới
  void _showAddCategoryDialog() {
    final nameController = TextEditingController();
    CategoryType selectedType = _tabController.index == 0 ? CategoryType.expense : CategoryType.income;
    IconData selectedIcon = Icons.stars_rounded;
    Color selectedColor = const Color(0xFF2563EB);

    final availableIcons = [
      Icons.fastfood,
      Icons.local_cafe,
      Icons.shopping_cart,
      Icons.flight,
      Icons.fitness_center,
      Icons.medical_services,
      Icons.school,
      Icons.pets,
      Icons.card_giftcard,
      Icons.savings,
      Icons.work,
      Icons.trending_up,
      Icons.home,
      Icons.directions_bus,
    ];

    final availableColors = [
      const Color(0xFFEF4444),
      const Color(0xFFF59E0B),
      const Color(0xFF10B981),
      const Color(0xFF0284C7),
      const Color(0xFF6366F1),
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
      const Color(0xFF14B8A6),
    ];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Row(
                children: [
                  Icon(Icons.category_rounded, color: Color(0xFF2563EB)),
                  SizedBox(width: 8),
                  Text('Thêm danh mục mới', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Tên danh mục:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        hintText: 'Ví dụ: Sức khỏe, Thú cưng, Học tập...',
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Phân loại:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Chi tiêu'),
                            selected: selectedType == CategoryType.expense,
                            onSelected: (selected) {
                              if (selected) setDialogState(() => selectedType = CategoryType.expense);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Thu nhập'),
                            selected: selectedType == CategoryType.income,
                            onSelected: (selected) {
                              if (selected) setDialogState(() => selectedType = CategoryType.income);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text('Chọn biểu tượng (Icon):', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: availableIcons.map((ic) {
                        final isChosen = selectedIcon == ic;
                        return GestureDetector(
                          onTap: () => setDialogState(() => selectedIcon = ic),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isChosen ? selectedColor.withValues(alpha: 0.2) : const Color(0xFFF1F5F9),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isChosen ? selectedColor : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Icon(ic, size: 20, color: isChosen ? selectedColor : Colors.grey.shade700),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    const Text('Chọn màu sắc:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: availableColors.map((cl) {
                        final isChosen = selectedColor == cl;
                        return GestureDetector(
                          onTap: () => setDialogState(() => selectedColor = cl),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: cl,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isChosen ? Colors.black : Colors.transparent,
                                width: 2,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Vui lòng nhập tên danh mục')),
                      );
                      return;
                    }

                    _state.addCategory(
                      CategoryItem(
                        id: 'c_${DateTime.now().millisecondsSinceEpoch}',
                        name: name,
                        type: selectedType,
                        icon: selectedIcon,
                        color: selectedColor,
                        subCategories: [],
                      ),
                    );

                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Đã thêm danh mục "$name" thành công!')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A8A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Lưu danh mục'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Quản lý Danh mục chi tiêu', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Thêm danh mục mới',
            onPressed: _showAddCategoryDialog,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          tabs: const [
            Tab(text: 'Danh mục Chi tiêu'),
            Tab(text: 'Danh mục Thu nhập'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCategoryList(CategoryType.expense),
          _buildCategoryList(CategoryType.income),
        ],
      ),
    );
  }

  Widget _buildCategoryList(CategoryType type) {
    final list = _state.categories.where((c) => c.type == type).toList();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final category = list[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 1,
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              leading: CircleAvatar(
                radius: 20,
                backgroundColor: category.color.withValues(alpha: 0.15),
                child: Icon(category.icon, color: category.color, size: 22),
              ),
              title: Text(
                category.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              subtitle: Text(
                '${category.subCategories.length} mục con',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline, size: 20, color: Color(0xFF2563EB)),
                    tooltip: 'Thêm mục con',
                    onPressed: () => _showAddSubCategoryDialog(category),
                  ),
                  const Icon(Icons.expand_more, color: Colors.grey),
                ],
              ),
              children: [
                if (category.subCategories.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Chưa có mục con nào',
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade500, fontStyle: FontStyle.italic),
                        ),
                        TextButton(
                          onPressed: () => _showAddSubCategoryDialog(category),
                          child: const Text('+ Thêm ngay'),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: category.subCategories.map((sub) {
                        return Chip(
                          label: Text(sub, style: const TextStyle(fontSize: 12)),
                          backgroundColor: const Color(0xFFF1F5F9),
                          side: BorderSide(color: Colors.grey.shade300),
                          avatar: Icon(Icons.subdirectory_arrow_right, size: 14, color: category.color),
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
