import 'package:flutter/material.dart';
import '../models/budget.dart';
import '../models/category.dart';
import '../services/expense_state.dart';

class BudgetsGoalsView extends StatefulWidget {
  const BudgetsGoalsView({super.key});

  @override
  State<BudgetsGoalsView> createState() => _BudgetsGoalsViewState();
}

class _BudgetsGoalsViewState extends State<BudgetsGoalsView> with SingleTickerProviderStateMixin {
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

  // Dialog thiết lập hạn mức ngân sách
  void _showSetBudgetDialog([String? existingCategoryId]) {
    final expenseCategories = _state.categories.where((c) => c.type == CategoryType.expense).toList();
    String selectedCatId = existingCategoryId ?? expenseCategories.first.id;
    final limitController = TextEditingController();

    // Nếu đã có ngân sách trước đó, điền sẵn
    final existing = _state.budgets.where((b) => b.categoryId == selectedCatId).toList();
    if (existing.isNotEmpty) {
      limitController.text = existing.first.limitAmount.toString();
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Row(
                children: [
                  Icon(Icons.tune_rounded, color: Color(0xFF2563EB)),
                  SizedBox(width: 8),
                  Text('Đặt hạn mức chi tiêu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Chọn danh mục chi tiêu:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCatId,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF1F5F9),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                    ),
                    items: expenseCategories.map((c) {
                      return DropdownMenuItem(
                        value: c.id,
                        child: Row(
                          children: [
                            Icon(c.icon, size: 18, color: c.color),
                            const SizedBox(width: 8),
                            Text(c.name),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() {
                          selectedCatId = val;
                          final match = _state.budgets.where((b) => b.categoryId == val).toList();
                          if (match.isNotEmpty) {
                            limitController.text = match.first.limitAmount.toString();
                          } else {
                            limitController.clear();
                          }
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text('Hạn mức tối đa (tháng này):', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: limitController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Ví dụ: 3000000',
                      suffixText: _state.currency,
                      filled: true,
                      fillColor: const Color(0xFFF1F5F9),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final text = limitController.text.trim().replaceAll('.', '').replaceAll(',', '');
                    final limit = int.tryParse(text);
                    if (limit == null || limit <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Vui lòng nhập hạn mức hợp lệ')),
                      );
                      return;
                    }

                    _state.setBudget(selectedCatId, limit);
                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Đã cập nhật hạn mức ${_state.getCategoryById(selectedCatId).name}'),
                        backgroundColor: const Color(0xFF10B981),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A8A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Lưu hạn mức'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Dialog nạp tiền vào quỹ tiết kiệm
  void _showDepositDialog(SavingGoal goal) {
    String fromWalletId = _state.wallets.first.id;
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Icon(goal.icon, color: goal.color),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Nạp quỹ: ${goal.title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Chọn nguồn tiền trích:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: fromWalletId,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF1F5F9),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                    ),
                    items: _state.wallets.map((w) {
                      return DropdownMenuItem(
                        value: w.id,
                        child: Text('${w.name} (${_state.formatCurrency(w.balance)})'),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() {
                          fromWalletId = val;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text('Số tiền trích gửi vào quỹ:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Ví dụ: 1000000',
                      suffixText: _state.currency,
                      filled: true,
                      fillColor: const Color(0xFFF1F5F9),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final text = amountController.text.trim().replaceAll('.', '').replaceAll(',', '');
                    final amount = int.tryParse(text);
                    if (amount == null || amount <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Vui lòng nhập số tiền hợp lệ')),
                      );
                      return;
                    }

                    final success = _state.depositToSavingGoal(goal.id, fromWalletId, amount);
                    if (!success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Số dư ví không đủ để trích gửi quỹ!')),
                      );
                      return;
                    }

                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Đã nạp ${_state.formatCurrency(amount)} vào quỹ "${goal.title}"'),
                        backgroundColor: const Color(0xFF10B981),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A8A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Xác nhận nạp quỹ'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Dialog thêm mục tiêu mới
  void _showAddGoalDialog() {
    final titleController = TextEditingController();
    final targetController = TextEditingController();
    DateTime deadline = DateTime.now().add(const Duration(days: 90));

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Row(
                children: [
                  Icon(Icons.flag_rounded, color: Color(0xFF10B981)),
                  SizedBox(width: 8),
                  Text('Tạo mục tiêu tiết kiệm mới', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Tên mục tiêu:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(
                        hintText: 'Ví dụ: Đổi điện thoại iPhone, Mua Laptop...',
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Số tiền mục tiêu cần đạt:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: targetController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Ví dụ: 25000000',
                        suffixText: _state.currency,
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Hạn hoàn thành:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: deadline,
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) {
                          setDialogState(() {
                            deadline = picked;
                          });
                        }
                      },
                      icon: const Icon(Icons.calendar_month, size: 18),
                      label: Text('${deadline.day}/${deadline.month}/${deadline.year}'),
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
                    final title = titleController.text.trim();
                    if (title.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Vui lòng nhập tên mục tiêu')),
                      );
                      return;
                    }
                    final targetText = targetController.text.trim().replaceAll('.', '').replaceAll(',', '');
                    final target = int.tryParse(targetText);
                    if (target == null || target <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Vui lòng nhập số tiền mục tiêu hợp lệ')),
                      );
                      return;
                    }

                    _state.addSavingGoal(
                      SavingGoal(
                        id: 'g_${DateTime.now().millisecondsSinceEpoch}',
                        title: title,
                        targetAmount: target,
                        currentAmount: 0,
                        deadline: deadline,
                        icon: Icons.savings_rounded,
                        color: const Color(0xFF0284C7),
                      ),
                    );

                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Đã tạo mục tiêu "$title" thành công!')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A8A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Tạo mục tiêu'),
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
        title: const Text('Ngân sách & Mục tiêu', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          tabs: const [
            Tab(icon: Icon(Icons.pie_chart_outline), text: 'Hạn mức chi tiêu'),
            Tab(icon: Icon(Icons.savings_outlined), text: 'Mục tiêu tiết kiệm'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildBudgetsTab(),
          _buildGoalsTab(),
        ],
      ),
    );
  }

  // TAB 1: HẠN MỨC CHI TIÊU
  Widget _buildBudgetsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Hạn mức tháng 11/2026',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
              ),
              TextButton.icon(
                onPressed: () => _showSetBudgetDialog(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Thêm / Sửa hạn mức'),
              ),
            ],
          ),
          const SizedBox(height: 8),

          ..._state.budgets.map((budget) {
            final category = _state.getCategoryById(budget.categoryId);
            final spent = _state.getSpentAmountForCategory(budget.categoryId);
            final percent = (spent / budget.limitAmount).clamp(0.0, 1.5);

            Color statusColor;
            String statusText;
            if (percent > 1.0) {
              statusColor = const Color(0xFFEF4444); // Đỏ - Vượt mức
              statusText = 'Vượt hạn mức ${((percent - 1.0) * 100).toStringAsFixed(0)}%!';
            } else if (percent >= 0.8) {
              statusColor = const Color(0xFFF59E0B); // Vàng - Cảnh báo sắp hết
              statusText = 'Đã dùng ${(percent * 100).toStringAsFixed(0)}% (Cảnh báo)';
            } else {
              statusColor = const Color(0xFF10B981); // Xanh - An toàn
              statusText = 'Còn lại ${_state.formatCurrency(budget.limitAmount - spent)}';
            }

            return Card(
              margin: const EdgeInsets.only(bottom: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 1.5,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: category.color.withValues(alpha: 0.15),
                          child: Icon(category.icon, color: category.color, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(category.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Text(
                                statusText,
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: statusColor),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 18, color: Colors.grey),
                          onPressed: () => _showSetBudgetDialog(budget.categoryId),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: percent.clamp(0.0, 1.0),
                        minHeight: 10,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Đã chi: ${_state.formatCurrency(spent)}',
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                        ),
                        Text(
                          'Hạn mức: ${_state.formatCurrency(budget.limitAmount)}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // TAB 2: MỤC TIÊU TIẾT KIỆM
  Widget _buildGoalsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Kế hoạch tích lũy tài sản',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
              ),
              ElevatedButton.icon(
                onPressed: _showAddGoalDialog,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Thêm mục tiêu', style: TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  elevation: 0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          ..._state.savingGoals.map((goal) {
            final progressPercent = (goal.progress * 100).clamp(0, 100).toStringAsFixed(0);

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: goal.color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(goal.icon, color: goal.color, size: 26),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(goal.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(height: 2),
                              Text(
                                'Hạn chót: ${goal.deadline.day}/${goal.deadline.month}/${goal.deadline.year}',
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: goal.color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$progressPercent%',
                            style: TextStyle(fontWeight: FontWeight.bold, color: goal.color, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: goal.progress,
                        minHeight: 10,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(goal.color),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Đã gom: ${_state.formatCurrency(goal.currentAmount)}',
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          'Mục tiêu: ${_state.formatCurrency(goal.targetAmount)}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _showDepositDialog(goal),
                        icon: const Icon(Icons.add_circle_outline, size: 18),
                        label: const Text('+ Nạp tiền vào quỹ này'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: goal.color,
                          side: BorderSide(color: goal.color),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
