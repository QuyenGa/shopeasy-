import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../services/expense_state.dart';

class TransactionsView extends StatefulWidget {
  const TransactionsView({super.key});

  @override
  State<TransactionsView> createState() => _TransactionsViewState();
}

class _TransactionsViewState extends State<TransactionsView> {
  final ExpenseState _state = ExpenseState();
  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'all'; // 'all', 'expense', 'income', 'transfer'
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _state.addListener(_onStateChange);
    _searchController.addListener(_onSearchChange);
  }

  @override
  void dispose() {
    _state.removeListener(_onStateChange);
    _searchController.removeListener(_onSearchChange);
    _searchController.dispose();
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  void _onSearchChange() {
    if (mounted) setState(() {});
  }

  List<TransactionItem> get _filteredTransactions {
    final query = _searchController.text.trim().toLowerCase();
    return _state.transactions.where((t) {
      // 1. Lọc theo loại
      if (_selectedFilter == 'expense' && t.type != TransactionType.expense) return false;
      if (_selectedFilter == 'income' && t.type != TransactionType.income) return false;
      if (_selectedFilter == 'transfer' && t.type != TransactionType.transfer) return false;

      // 2. Lọc theo ngày
      if (_selectedDate != null) {
        if (t.date.year != _selectedDate!.year ||
            t.date.month != _selectedDate!.month ||
            t.date.day != _selectedDate!.day) {
          return false;
        }
      }

      // 3. Tìm kiếm theo từ khóa
      if (query.isNotEmpty) {
        final category = _state.getCategoryById(t.categoryId).name.toLowerCase();
        final wallet = _state.getWalletById(t.walletId).name.toLowerCase();
        final title = t.title.toLowerCase();
        final sub = (t.subCategory ?? '').toLowerCase();
        final note = (t.note ?? '').toLowerCase();

        final match = title.contains(query) ||
            category.contains(query) ||
            wallet.contains(query) ||
            sub.contains(query) ||
            note.contains(query);
        if (!match) return false;
      }

      return true;
    }).toList();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      helpText: 'CHỌN NGÀY LỌC GIAO DỊCH',
      cancelText: 'HỦY',
      confirmText: 'CHỌN',
    );
    if (!mounted) return;
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _clearDateFilter() {
    setState(() {
      _selectedDate = null;
    });
  }

  void _showDetailBottomSheet(TransactionItem item) {
    final category = _state.getCategoryById(item.categoryId);
    final wallet = _state.getWalletById(item.walletId);
    final toWallet = item.toWalletId != null ? _state.getWalletById(item.toWalletId!) : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              CircleAvatar(
                radius: 32,
                backgroundColor: category.color.withValues(alpha: 0.15),
                child: Icon(category.icon, color: category.color, size: 34),
              ),
              const SizedBox(height: 12),
              Text(
                item.title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                item.type == TransactionType.income
                    ? '+${_state.formatCurrency(item.amount)}'
                    : (item.type == TransactionType.expense
                        ? '-${_state.formatCurrency(item.amount)}'
                        : _state.formatCurrency(item.amount)),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: item.type == TransactionType.income
                      ? const Color(0xFF10B981)
                      : (item.type == TransactionType.expense
                          ? const Color(0xFFEF4444)
                          : const Color(0xFF2563EB)),
                ),
              ),
              const SizedBox(height: 20),
              const Divider(),
              _detailRow(Icons.calendar_today, 'Thời gian',
                  '${item.date.hour.toString().padLeft(2, '0')}:${item.date.minute.toString().padLeft(2, '0')} • ${item.date.day}/${item.date.month}/${item.date.year}'),
              _detailRow(Icons.category, 'Danh mục', '${category.name} ${item.subCategory != null ? "(${item.subCategory})" : ""}'),
              _detailRow(Icons.account_balance_wallet, 'Ví nguồn', wallet.name),
              if (toWallet != null)
                _detailRow(Icons.arrow_forward_rounded, 'Ví nhận', toWallet.name),
              if (item.note != null && item.note!.isNotEmpty)
                _detailRow(Icons.notes, 'Ghi chú', item.note!),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _confirmDelete(item);
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  label: const Text('Xóa giao dịch này', style: TextStyle(color: Colors.red)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
          const Spacer(),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(TransactionItem item) {
    _state.deleteTransaction(item);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã xóa "${item.title}"'),
        action: SnackBarAction(
          label: 'Hoàn tác',
          onPressed: () {
            _state.addTransaction(item);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _filteredTransactions;
    final totalExpense = list
        .where((t) => t.type == TransactionType.expense)
        .fold(0, (sum, t) => sum + t.amount);
    final totalIncome = list
        .where((t) => t.type == TransactionType.income)
        .fold(0, (sum, t) => sum + t.amount);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Lịch sử giao dịch', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              _selectedDate != null ? Icons.event_available : Icons.event,
              color: _selectedDate != null ? Colors.amberAccent : Colors.white,
            ),
            tooltip: 'Lọc theo ngày',
            onPressed: _pickDate,
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Thanh tìm kiếm & bộ lọc ngày đang chọn
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Tìm kiếm tiêu đề, danh mục, ví, ghi chú...',
                      hintStyle: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                      prefixIcon: const Icon(Icons.search, color: Color(0xFF64748B)),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () => _searchController.clear(),
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                if (_selectedDate != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.calendar_month, size: 16, color: Color(0xFF2563EB)),
                            const SizedBox(width: 8),
                            Text(
                              'Đang lọc ngày: ${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1E40AF)),
                            ),
                          ],
                        ),
                        InkWell(
                          onTap: _clearDateFilter,
                          child: const Icon(Icons.close, size: 18, color: Color(0xFF1E40AF)),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          // 2. Filter Chips (Tất cả, Chi tiêu, Thu nhập, Chuyển tiền)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                _filterChip('Tất cả', 'all'),
                const SizedBox(width: 8),
                _filterChip('Chi tiêu', 'expense'),
                const SizedBox(width: 8),
                _filterChip('Thu nhập', 'income'),
                const SizedBox(width: 8),
                _filterChip('Chuyển tiền', 'transfer'),
              ],
            ),
          ),

          // 3. Thanh tổng hợp kết quả lọc
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: const Color(0xFFF1F5F9),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${list.length} giao dịch',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                ),
                Row(
                  children: [
                    Text(
                      'Chi: -${_state.formatCurrency(totalExpense)}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFEF4444)),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Thu: +${_state.formatCurrency(totalIncome)}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF10B981)),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 4. Danh sách giao dịch với Dismissible Swipe to Delete
          Expanded(
            child: list.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded, size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        Text(
                          'Không tìm thấy giao dịch nào',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Thử thay đổi từ khóa tìm kiếm hoặc bỏ chọn lọc ngày',
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 100), // Bottom padding 100px to avoid FAB
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final item = list[index];
                      final category = _state.getCategoryById(item.categoryId);
                      final wallet = _state.getWalletById(item.walletId);

                      return Dismissible(
                        key: Key(item.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.red.shade600,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Icon(Icons.delete_forever, color: Colors.white, size: 28),
                              SizedBox(width: 8),
                              Text('XÓA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        onDismissed: (_) {
                          _confirmDelete(item);
                        },
                        child: Card(
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          elevation: 1,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => _showDetailBottomSheet(item),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 24,
                                    backgroundColor: category.color.withValues(alpha: 0.15),
                                    child: Icon(category.icon, color: category.color, size: 24),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            if (item.subCategory != null) ...[
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey.shade100,
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  item.subCategory!,
                                                  style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                            ],
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: wallet.color.withValues(alpha: 0.1),
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                wallet.name,
                                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: wallet.color),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${item.date.day}/${item.date.month} • ${item.date.hour.toString().padLeft(2, '0')}:${item.date.minute.toString().padLeft(2, '0')}',
                                          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        item.type == TransactionType.income
                                            ? '+${_state.formatCurrency(item.amount)}'
                                            : (item.type == TransactionType.expense
                                                ? '-${_state.formatCurrency(item.amount)}'
                                                : _state.formatCurrency(item.amount)),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: item.type == TransactionType.income
                                              ? const Color(0xFF10B981)
                                              : (item.type == TransactionType.expense
                                                  ? const Color(0xFFEF4444)
                                                  : const Color(0xFF2563EB)),
                                        ),
                                      ),
                                      if (item.note != null && item.note!.isNotEmpty)
                                        Icon(Icons.notes, size: 14, color: Colors.grey.shade400),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String title, String key) {
    final isSelected = _selectedFilter == key;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilter = key;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF1E3A8A) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? Colors.white : const Color(0xFF475569),
            ),
          ),
        ),
      ),
    );
  }
}
