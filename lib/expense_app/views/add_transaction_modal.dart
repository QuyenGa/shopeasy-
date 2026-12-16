import 'package:flutter/material.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../services/expense_state.dart';

class AddTransactionModal extends StatefulWidget {
  const AddTransactionModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const AddTransactionModal(),
    );
  }

  @override
  State<AddTransactionModal> createState() => _AddTransactionModalState();
}

class _AddTransactionModalState extends State<AddTransactionModal> with SingleTickerProviderStateMixin {
  final ExpenseState _state = ExpenseState();
  late TabController _tabController;

  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  late String _selectedWalletId;
  String? _selectedToWalletId;
  String? _selectedCategoryId;
  String? _selectedSubCategory;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          _updateDefaultCategory();
        });
      }
    });

    _selectedWalletId = _state.wallets.first.id;
    if (_state.wallets.length > 1) {
      _selectedToWalletId = _state.wallets[1].id;
    }
    _updateDefaultCategory();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _amountController.dispose();
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _updateDefaultCategory() {
    final type = _tabController.index == 0
        ? CategoryType.expense
        : (_tabController.index == 1 ? CategoryType.income : CategoryType.expense);

    final matching = _state.categories.where((c) => c.type == type).toList();
    if (matching.isNotEmpty) {
      _selectedCategoryId = matching.first.id;
      _selectedSubCategory = matching.first.subCategories.isNotEmpty
          ? matching.first.subCategories.first
          : null;
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (!mounted) return;
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _submit() {
    final amountText = _amountController.text.trim().replaceAll('.', '').replaceAll(',', '');
    final amount = int.tryParse(amountText);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập số tiền hợp lệ')),
      );
      return;
    }

    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tên giao dịch')),
      );
      return;
    }

    TransactionType type;
    String? toWalletId;
    String categoryId;

    if (_tabController.index == 0) {
      type = TransactionType.expense;
      categoryId = _selectedCategoryId ?? 'c_food';
    } else if (_tabController.index == 1) {
      type = TransactionType.income;
      categoryId = _selectedCategoryId ?? 'c_salary';
    } else {
      type = TransactionType.transfer;
      categoryId = 'c_transfer';
      toWalletId = _selectedToWalletId;
      if (toWalletId == _selectedWalletId) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ví nguồn và ví đích không được trùng nhau')),
        );
        return;
      }
    }

    final newTx = TransactionItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      amount: amount,
      type: type,
      categoryId: categoryId,
      subCategory: _selectedSubCategory,
      walletId: _selectedWalletId,
      toWalletId: toWalletId,
      date: _selectedDate,
      note: _noteController.text.trim().isNotEmpty ? _noteController.text.trim() : null,
    );

    _state.addTransaction(newTx);
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã thêm "${newTx.title}" thành công!'),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isExpense = _tabController.index == 0;
    final isIncome = _tabController.index == 1;
    final isTransfer = _tabController.index == 2;

    final currentCatType = isIncome ? CategoryType.income : CategoryType.expense;
    final categories = _state.categories.where((c) => c.type == currentCatType).toList();
    final currentCat = _selectedCategoryId != null ? _state.getCategoryById(_selectedCategoryId!) : null;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Tab chọn loại giao dịch
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: isExpense
                      ? const Color(0xFFEF4444)
                      : (isIncome ? const Color(0xFF10B981) : const Color(0xFF2563EB)),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: const Color(0xFF64748B),
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                dividerColor: Colors.transparent,
                tabs: const [
                  Tab(text: 'Chi tiêu'),
                  Tab(text: 'Thu nhập'),
                  Tab(text: 'Chuyển tiền'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 1. Nhập số tiền
            const Text('Số tiền giao dịch:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isExpense
                    ? const Color(0xFFEF4444)
                    : (isIncome ? const Color(0xFF10B981) : const Color(0xFF2563EB)),
              ),
              decoration: InputDecoration(
                hintText: '0',
                suffixText: _state.currency,
                suffixStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 14),

            // 2. Nhập tiêu đề
            const Text('Tiêu đề / Nội dung:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: isExpense
                    ? 'Ví dụ: Ăn trưa, Đổ xăng...'
                    : (isIncome ? 'Ví dụ: Lương tháng, Thưởng...' : 'Ví dụ: Chuyển tiền sang ví MoMo...'),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 14),

            // 3. Chọn Danh mục (Nếu không phải Chuyển tiền)
            if (!isTransfer) ...[
              const Text('Danh mục:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: categories.map((cat) {
                    final isSelected = _selectedCategoryId == cat.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        avatar: Icon(cat.icon, size: 16, color: isSelected ? Colors.white : cat.color),
                        label: Text(cat.name),
                        selected: isSelected,
                        selectedColor: cat.color,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF1E293B),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _selectedCategoryId = cat.id;
                              _selectedSubCategory = cat.subCategories.isNotEmpty ? cat.subCategories.first : null;
                            });
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              // Chọn Danh mục con (Sub-categories) nếu có
              if (currentCat != null && currentCat.subCategories.isNotEmpty) ...[
                const SizedBox(height: 10),
                const Text('Mục chi tiết (Sub-category):', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Color(0xFF64748B))),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: currentCat.subCategories.map((sub) {
                    final isSubSelected = _selectedSubCategory == sub;
                    return FilterChip(
                      label: Text(sub, style: const TextStyle(fontSize: 11)),
                      selected: isSubSelected,
                      selectedColor: currentCat.color.withValues(alpha: 0.2),
                      checkmarkColor: currentCat.color,
                      labelStyle: TextStyle(
                        color: isSubSelected ? currentCat.color : Colors.black87,
                        fontWeight: isSubSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (selected) {
                        setState(() {
                          _selectedSubCategory = selected ? sub : null;
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 14),
            ],

            // 4. Chọn Ví nguồn
            Text(isTransfer ? 'Ví nguồn (Trừ tiền):' : 'Chọn ví thanh toán:', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _selectedWalletId,
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              items: _state.wallets.map((w) {
                return DropdownMenuItem(
                  value: w.id,
                  child: Row(
                    children: [
                      Icon(w.icon, size: 18, color: w.color),
                      const SizedBox(width: 8),
                      Text('${w.name} (${_state.formatCurrency(w.balance)})'),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedWalletId = val);
              },
            ),
            const SizedBox(height: 14),

            // 5. Nếu Chuyển tiền: Chọn Ví đích
            if (isTransfer) ...[
              const Text('Ví nhận (Cộng tiền):', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _selectedToWalletId,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
                items: _state.wallets.where((w) => w.id != _selectedWalletId).map((w) {
                  return DropdownMenuItem(
                    value: w.id,
                    child: Row(
                      children: [
                        Icon(w.icon, size: 18, color: w.color),
                        const SizedBox(width: 8),
                        Text('${w.name} (${_state.formatCurrency(w.balance)})'),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedToWalletId = val);
                },
              ),
              const SizedBox(height: 14),
            ],

            // 6. Chọn Ngày
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // 7. Ghi chú
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                hintText: 'Ghi chú thêm (Tùy chọn)...',
                prefixIcon: const Icon(Icons.edit_note),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 20),

            // Nút Lưu giao dịch
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                ),
                child: const Text('Lưu giao dịch', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
