import 'package:flutter/material.dart';

// ==========================================
// 1. MODEL DỮ LIỆU GIAO DỊCH
// ==========================================
enum TransactionType { income, expense }

class TransactionItem {
  final String id;
  final String title;
  final int amount;
  final TransactionType type;
  final String category;
  final IconData icon;
  final Color color;
  final DateTime date;

  TransactionItem({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.icon,
    required this.color,
    required this.date,
  });
}

// ==========================================
// 2. MÀN HÌNH CHÍNH QUẢN LÝ CHI TIÊU
// ==========================================
class ExpenseTrackerScreen extends StatefulWidget {
  const ExpenseTrackerScreen({super.key});

  @override
  State<ExpenseTrackerScreen> createState() => _ExpenseTrackerScreenState();
}

class _ExpenseTrackerScreenState extends State<ExpenseTrackerScreen> {
  // Tab điều hướng dưới (0: Trang chủ, 1: Thống kê, 2: Ngân sách, 3: Cá nhân)
  int _currentNavIndex = 0;

  // 1. Trạng thái ẩn/hiện số tiền (Mặc định hiện, bấm icon mắt để ẩn/hiện)
  bool _isAmountHidden = false;

  // 2. Ngữ cảnh thời gian & Lọc theo ngày
  DateTime? _selectedFilterDate;

  // 3. Trạng thái tìm kiếm
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchKeyword = '';

  // 4. Bộ lọc loại giao dịch: 'all', 'expense', 'income'
  String _currentTypeFilter = 'all';

  // Danh mục chi tiêu & thu nhập kèm Icon & Màu sắc
  final List<Map<String, dynamic>> _expenseCategories = const [
    {'name': 'Ăn uống', 'icon': Icons.restaurant, 'color': Color(0xFFFF6B6B)},
    {'name': 'Đi lại', 'icon': Icons.directions_car, 'color': Color(0xFF4D96FF)},
    {'name': 'Mua sắm', 'icon': Icons.shopping_bag, 'color': Color(0xFF9B51E0)},
    {'name': 'Hóa đơn', 'icon': Icons.receipt_long, 'color': Color(0xFFFF9F43)},
    {'name': 'Giải trí', 'icon': Icons.sports_esports, 'color': Color(0xFF10AC84)},
    {'name': 'Khác', 'icon': Icons.category, 'color': Color(0xFF576574)},
  ];

  final List<Map<String, dynamic>> _incomeCategories = const [
    {'name': 'Tiền lương', 'icon': Icons.account_balance_wallet, 'color': Color(0xFF10B981)},
    {'name': 'Thưởng', 'icon': Icons.card_giftcard, 'color': Color(0xFF059669)},
    {'name': 'Bán hàng', 'icon': Icons.storefront, 'color': Color(0xFF047857)},
    {'name': 'Đầu tư', 'icon': Icons.trending_up, 'color': Color(0xFF065F46)},
    {'name': 'Khác', 'icon': Icons.attach_money, 'color': Color(0xFF14B8A6)},
  ];

  // Danh sách giao dịch
  late List<TransactionItem> _transactions;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();

    _transactions = [
      TransactionItem(
        id: '1',
        title: 'Nhận lương tháng 11',
        amount: 15000000,
        type: TransactionType.income,
        category: 'Tiền lương',
        icon: Icons.account_balance_wallet,
        color: const Color(0xFF10B981),
        date: now.subtract(const Duration(hours: 2)),
      ),
      TransactionItem(
        id: '2',
        title: 'Ăn trưa cơm tấm sườn trứng',
        amount: 45000,
        type: TransactionType.expense,
        category: 'Ăn uống',
        icon: Icons.restaurant,
        color: const Color(0xFFFF6B6B),
        date: now.subtract(const Duration(hours: 5)),
      ),
      TransactionItem(
        id: '3',
        title: 'Đổ xăng xe máy Honda',
        amount: 80000,
        type: TransactionType.expense,
        category: 'Đi lại',
        icon: Icons.directions_car,
        color: const Color(0xFF4D96FF),
        date: now.subtract(const Duration(days: 1)),
      ),
      TransactionItem(
        id: '4',
        title: 'Mua tai nghe bluetooth',
        amount: 350000,
        type: TransactionType.expense,
        category: 'Mua sắm',
        icon: Icons.shopping_bag,
        color: const Color(0xFF9B51E0),
        date: now.subtract(const Duration(days: 1, hours: 3)),
      ),
      TransactionItem(
        id: '5',
        title: 'Thưởng hoàn thành đồ án',
        amount: 2000000,
        type: TransactionType.income,
        category: 'Thưởng',
        icon: Icons.card_giftcard,
        color: const Color(0xFF059669),
        date: now.subtract(const Duration(days: 2)),
      ),
      TransactionItem(
        id: '6',
        title: 'Tiền điện nước phòng trọ',
        amount: 520000,
        type: TransactionType.expense,
        category: 'Hóa đơn',
        icon: Icons.receipt_long,
        color: const Color(0xFFFF9F43),
        date: now.subtract(const Duration(days: 3)),
      ),
      // Giao dịch mẫu cho ngày 15/10/2005
      TransactionItem(
        id: 'test_2005_1',
        title: 'Thu nhập ngày 15/10/2005',
        amount: 5000000,
        type: TransactionType.income,
        category: 'Thưởng',
        icon: Icons.card_giftcard,
        color: const Color(0xFF059669),
        date: DateTime(2005, 10, 15, 9, 30),
      ),
      TransactionItem(
        id: 'test_2005_2',
        title: 'Tiệc ăn mừng ngày 15/10/2005',
        amount: 250000,
        type: TransactionType.expense,
        category: 'Ăn uống',
        icon: Icons.restaurant,
        color: const Color(0xFFFF6B6B),
        date: DateTime(2005, 10, 15, 18, 0),
      ),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  // Lọc theo ngày
  List<TransactionItem> get _dateFilteredTransactions {
    if (_selectedFilterDate == null) {
      return _transactions;
    }
    return _transactions.where((t) => _isSameDay(t.date, _selectedFilterDate!)).toList();
  }

  // Lọc theo ngày + loại thu chi + từ khóa tìm kiếm
  List<TransactionItem> get filteredTransactions {
    var list = _dateFilteredTransactions;

    // Lọc theo loại thu chi
    if (_currentTypeFilter == 'expense') {
      list = list.where((t) => t.type == TransactionType.expense).toList();
    } else if (_currentTypeFilter == 'income') {
      list = list.where((t) => t.type == TransactionType.income).toList();
    }

    // Lọc theo từ khóa tìm kiếm
    if (_searchKeyword.isNotEmpty) {
      list = list.where((t) {
        final query = _searchKeyword.toLowerCase();
        return t.title.toLowerCase().contains(query) ||
            t.category.toLowerCase().contains(query);
      }).toList();
    }

    return list;
  }

  // Tính toán số dư dựa trên ngày đang lọc
  int get totalIncome {
    return _dateFilteredTransactions
        .where((t) => t.type == TransactionType.income)
        .fold(0, (sum, t) => sum + t.amount);
  }

  int get totalExpense {
    return _dateFilteredTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0, (sum, t) => sum + t.amount);
  }

  int get balance => totalIncome - totalExpense;

  // Định dạng số tiền
  String formatCurrency(int amount) {
    final str = amount.abs().toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count % 3 == 0 && i > 0) {
        buffer.write('.');
      }
    }
    final prefix = amount < 0 ? '-' : '';
    return '$prefix${buffer.toString().split('').reversed.join('')} đ';
  }

  String formatDisplayAmount(int amount) {
    if (_isAmountHidden) {
      return '••••••••';
    }
    return formatCurrency(amount);
  }

  String formatTransactionAmount(TransactionItem item) {
    if (_isAmountHidden) {
      return '••••••••';
    }
    final isIncome = item.type == TransactionType.income;
    return '${isIncome ? '+' : '-'} ${formatCurrency(item.amount)}';
  }

  // Chọn ngày lọc
  Future<void> _pickFilterDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedFilterDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2035),
      helpText: 'CHỌN NGÀY CẦN XEM THU CHI',
      cancelText: 'HỦY',
      confirmText: 'XEM NGÀY NÀY',
    );

    if (picked != null) {
      setState(() {
        _selectedFilterDate = picked;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Đang xem ngày: ${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}',
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  // Xóa giao dịch
  void _deleteTransaction(TransactionItem item, int index) {
    setState(() {
      _transactions.removeWhere((t) => t.id == item.id);
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã xóa "${item.title}"'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'HOÀN TÁC',
          textColor: Colors.amberAccent,
          onPressed: () {
            setState(() {
              _transactions.insert(index, item);
            });
          },
        ),
      ),
    );
  }

  void _showAddTransactionDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildAddTransactionSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),

      // ==========================================
      // APPBAR: TÍCH HỢP TÌM KIẾM & NGỮ CẢNH THỜI GIAN
      // ==========================================
      appBar: _isSearching ? _buildSearchAppBar() : _buildNormalAppBar(),

      // ==========================================
      // BODY: CHUYỂN ĐỔI THEO TAB ĐIỀU HƯỚNG
      // ==========================================
      body: _buildCurrentTabBody(),

      // ==========================================
      // NÚT NỔI FAB THU GỌN (CHỈ CHỨA ICON + TRÒN GỌN GÀNG)
      // ==========================================
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTransactionDialog,
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 4,
        shape: const CircleBorder(),
        tooltip: 'Thêm giao dịch mới',
        child: const Icon(Icons.add, size: 28),
      ),

      // ==========================================
      // THANH ĐIỀU HƯỚNG DƯỚI (BOTTOM NAVIGATION BAR)
      // ==========================================
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1.2)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentNavIndex,
          onTap: (index) {
            setState(() {
              _currentNavIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF1E3A8A),
          unselectedItemColor: const Color(0xFF94A3B8),
          selectedFontSize: 12,
          unselectedFontSize: 12,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Trang chủ',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_outlined),
              activeIcon: Icon(Icons.bar_chart_rounded),
              label: 'Thống kê',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.pie_chart_outline_rounded),
              activeIcon: Icon(Icons.pie_chart_rounded),
              label: 'Ngân sách',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Cá nhân',
            ),
          ],
        ),
      ),
    );
  }

  // --- APPBAR BÌNH THƯỜNG ---
  PreferredSizeWidget _buildNormalAppBar() {
    final dateDisplay = _selectedFilterDate != null
        ? '${_selectedFilterDate!.day.toString().padLeft(2, '0')}/${_selectedFilterDate!.month.toString().padLeft(2, '0')}/${_selectedFilterDate!.year}'
        : 'Tháng 11, 2026';

    return AppBar(
      backgroundColor: const Color(0xFF1E3A8A),
      elevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sổ Chi Tiêu',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          // NGỮ CẢNH THỜI GIAN HIỂN THỊ RÕ RÀNG
          InkWell(
            onTap: _pickFilterDate,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 11,
                  color: _selectedFilterDate != null ? Colors.amberAccent : Colors.white70,
                ),
                const SizedBox(width: 4),
                Text(
                  dateDisplay,
                  style: TextStyle(
                    color: _selectedFilterDate != null ? Colors.amberAccent : Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down,
                  size: 14,
                  color: _selectedFilterDate != null ? Colors.amberAccent : Colors.white70,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // CÔNG CỤ TÌM KIẾM: ICON KÍNH LÚP
        IconButton(
          icon: const Icon(Icons.search, color: Colors.white),
          tooltip: 'Tìm kiếm giao dịch',
          onPressed: () {
            setState(() {
              _isSearching = true;
            });
          },
        ),

        // ICON LỊCH CHỌN THỜI GIAN
        IconButton(
          icon: Badge(
            isLabelVisible: _selectedFilterDate != null,
            backgroundColor: Colors.amberAccent,
            smallSize: 8,
            child: Icon(
              _selectedFilterDate != null
                  ? Icons.calendar_month
                  : Icons.calendar_month_outlined,
              color: _selectedFilterDate != null ? Colors.amberAccent : Colors.white,
            ),
          ),
          tooltip: 'Chọn ngày xem thu chi',
          onPressed: _pickFilterDate,
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  // --- APPBAR KHI ĐANG TÌM KIẾM ---
  PreferredSizeWidget _buildSearchAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF1E3A8A),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () {
          setState(() {
            _isSearching = false;
            _searchKeyword = '';
            _searchController.clear();
          });
        },
      ),
      title: TextField(
        controller: _searchController,
        autofocus: true,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        cursorColor: Colors.white,
        decoration: const InputDecoration(
          hintText: 'Tìm theo tên, danh mục (ăn uống, xăng...)...',
          hintStyle: TextStyle(color: Colors.white60, fontSize: 14),
          border: InputBorder.none,
        ),
        onChanged: (val) {
          setState(() {
            _searchKeyword = val.trim();
          });
        },
      ),
      actions: [
        if (_searchController.text.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () {
              setState(() {
                _searchController.clear();
                _searchKeyword = '';
              });
            },
          ),
      ],
    );
  }

  // --- NỘI DUNG THEO TAB ---
  Widget _buildCurrentTabBody() {
    switch (_currentNavIndex) {
      case 1:
        return _buildStatisticsTab();
      case 2:
        return _buildBudgetTab();
      case 3:
        return _buildProfileTab();
      default:
        return _buildHomeTab();
    }
  }

  // ==========================================
  // TAB 1: TRANG CHỦ (DANH SÁCH & THẺ SỐ DƯ)
  // ==========================================
  Widget _buildHomeTab() {
    final dateString = _selectedFilterDate != null
        ? '${_selectedFilterDate!.day.toString().padLeft(2, '0')}/${_selectedFilterDate!.month.toString().padLeft(2, '0')}/${_selectedFilterDate!.year}'
        : null;

    return Column(
      children: [
        // 1. Thẻ tổng quan số dư
        _buildSummaryCard(),

        // 2. Banner báo hiệu ngày đang lọc
        if (_selectedFilterDate != null)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 6, 16, 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Row(
              children: [
                const Icon(Icons.event_note, size: 18, color: Color(0xFFB45309)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Đang xem ngày: $dateString',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF92400E),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    setState(() {
                      _selectedFilterDate = null;
                    });
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Xem tất cả',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.close, size: 14, color: Color(0xFF1E3A8A)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

        // 3. Thanh bộ lọc giao dịch (Tất cả, Chi tiêu, Thu nhập)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              _buildFilterChip('all', 'Tất cả (${_dateFilteredTransactions.length})'),
              const SizedBox(width: 8),
              _buildFilterChip(
                'expense',
                'Chi tiêu (${_dateFilteredTransactions.where((t) => t.type == TransactionType.expense).length})',
              ),
              const SizedBox(width: 8),
              _buildFilterChip(
                'income',
                'Thu nhập (${_dateFilteredTransactions.where((t) => t.type == TransactionType.income).length})',
              ),
            ],
          ),
        ),

        // 4. Danh sách giao dịch CÓ THÊM BOTTOM PADDING 90PX
        Expanded(
          child: filteredTransactions.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  // Thêm padding-bottom 90px để FAB không che khuất phần tử cuối cùng
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                  itemCount: filteredTransactions.length,
                  itemBuilder: (context, index) {
                    final item = filteredTransactions[index];
                    return _buildTransactionItem(item, index);
                  },
                ),
        ),
      ],
    );
  }

  // ==========================================
  // WIDGET: THẺ TỔNG QUAN SỐ DƯ
  // ==========================================
  Widget _buildSummaryCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E3A8A).withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // DÒNG TIÊU ĐỀ: CHỈ GIỮ LẠI ICON CON MẮT (ĐÃ XÓA CHỮ ẨN/HIỆN)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _selectedFilterDate != null
                    ? 'Số dư ngày ${_selectedFilterDate!.day}/${_selectedFilterDate!.month}/${_selectedFilterDate!.year}'
                    : 'Tổng số dư hiện tại',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              // Nút icon con mắt thuần túy (gọn gàng, không có chữ)
              InkWell(
                onTap: () {
                  setState(() {
                    _isAmountHidden = !_isAmountHidden;
                  });
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isAmountHidden
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // SỐ DƯ
          Text(
            formatDisplayAmount(balance),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 16),

          // KHUNG THU NHẬP & CHI TIÊU VỚI LOGIC ICON MỚI (+ VÀ - TRỰC QUAN)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                // Thu nhập: Dùng Icon cộng xanh lá (+) hoặc mũi tên tăng
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.25),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add_circle_outline,
                          color: Color(0xFF4ADE80),
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Thu nhập (+)',
                              style: TextStyle(color: Colors.white70, fontSize: 11),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              formatDisplayAmount(totalIncome),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(width: 1, height: 30, color: Colors.white24),
                const SizedBox(width: 12),
                // Chi tiêu: Dùng Icon trừ đỏ cam (-) hoặc mũi tên giảm
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withValues(alpha: 0.25),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.remove_circle_outline,
                          color: Color(0xFFF87171),
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Chi tiêu (-)',
                              style: TextStyle(color: Colors.white70, fontSize: 11),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              formatDisplayAmount(totalExpense),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- NÚT CHỌN BỘ LỌC ---
  Widget _buildFilterChip(String value, String label) {
    final isSelected = _currentTypeFilter == value;
    return InkWell(
      onTap: () {
        setState(() {
          _currentTypeFilter = value;
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1E3A8A) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF1E3A8A) : const Color(0xFFCBD5E1),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF475569),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  // --- DÒNG GIAO DỊCH KÈM VUỐT XÓA ---
  Widget _buildTransactionItem(TransactionItem item, int index) {
    final isIncome = item.type == TransactionType.income;
    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.red[600],
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Icon(Icons.delete_outline, color: Colors.white, size: 24),
            SizedBox(width: 4),
            Text('Xóa', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      onDismissed: (direction) {
        _deleteTransaction(item, index);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: item.color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(item.icon, color: item.color, size: 22),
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
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Text(
                        item.category,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                      const Text(' • ', style: TextStyle(color: Color(0xFF94A3B8))),
                      Text(
                        '${item.date.day.toString().padLeft(2, '0')}/${item.date.month.toString().padLeft(2, '0')}/${item.date.year}',
                        style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              formatTransactionAmount(item),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isIncome ? const Color(0xFF10B981) : const Color(0xFFEF4444),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- MÀN HÌNH RỖNG ---
  Widget _buildEmptyState() {
    final isDateFiltering = _selectedFilterDate != null;
    final isSearchFiltering = _searchKeyword.isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF1E3A8A).withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSearchFiltering
                    ? Icons.search_off
                    : (isDateFiltering ? Icons.event_busy_outlined : Icons.receipt_long_outlined),
                size: 56,
                color: const Color(0xFF1E3A8A),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              isSearchFiltering
                  ? 'Không tìm thấy kết quả cho "$_searchKeyword"'
                  : (isDateFiltering
                      ? 'Không có giao dịch ngày ${_selectedFilterDate!.day}/${_selectedFilterDate!.month}/${_selectedFilterDate!.year}'
                      : 'Chưa có giao dịch nào'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isSearchFiltering
                  ? 'Thử tìm với từ khóa khác như "cơm", "xăng", "lương"...'
                  : 'Hãy nhấn nút "+" bên dưới để ghi chép chi tiêu nhé!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
            if (isDateFiltering || isSearchFiltering) ...[
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _selectedFilterDate = null;
                    _searchKeyword = '';
                    _searchController.clear();
                    _isSearching = false;
                  });
                },
                icon: const Icon(Icons.clear_all),
                label: const Text('Xem tất cả giao dịch'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ==========================================
  // TAB 2: THỐNG KÊ (BIỂU ĐỒ & TỶ LỆ CHI TIÊU)
  // ==========================================
  Widget _buildStatisticsTab() {
    // Phân tích chi tiêu theo từng danh mục
    final expenseMap = <String, int>{};
    for (final t in _transactions.where((t) => t.type == TransactionType.expense)) {
      expenseMap[t.category] = (expenseMap[t.category] ?? 0) + t.amount;
    }

    final totalEx = totalExpense;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Phân Tích Chi Tiêu Theo Danh Mục',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
          ),
          const SizedBox(height: 14),

          // Tổng quan chi
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Tổng chi tiêu:', style: TextStyle(fontSize: 14, color: Color(0xFF64748B))),
                Text(
                  formatDisplayAmount(totalEx),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFEF4444)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Từng hạng mục kèm thanh tiến trình
          if (expenseMap.isEmpty)
            const Center(child: Text('Chưa có chi tiêu để thống kê'))
          else
            ...expenseMap.entries.map((entry) {
              final catName = entry.key;
              final amount = entry.value;
              final percent = totalEx > 0 ? (amount / totalEx) : 0.0;
              final catInfo = _expenseCategories.firstWhere(
                (c) => c['name'] == catName,
                orElse: () => {'name': catName, 'icon': Icons.category, 'color': Colors.blueGrey},
              );

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(catInfo['icon'] as IconData, color: catInfo['color'] as Color, size: 20),
                        const SizedBox(width: 8),
                        Text(catName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        const Spacer(),
                        Text(
                          formatDisplayAmount(amount),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '(${(percent * 100).toStringAsFixed(1)}%)',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: percent,
                        minHeight: 6,
                        backgroundColor: const Color(0xFFF1F5F9),
                        valueColor: AlwaysStoppedAnimation<Color>(catInfo['color'] as Color),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 3: NGÂN SÁCH THÁNG
  // ==========================================
  Widget _buildBudgetTab() {
    const int monthlyBudget = 10000000; // Ngân sách mẫu 10 triệu
    final spent = totalExpense;
    final remaining = monthlyBudget - spent;
    final budgetProgress = (spent / monthlyBudget).clamp(0.0, 1.0);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hạn Mức Ngân Sách Tháng 11',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
          ),
          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Hạn mức đặt ra:', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                    Text(
                      formatDisplayAmount(monthlyBudget),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: budgetProgress,
                    minHeight: 10,
                    backgroundColor: const Color(0xFFF1F5F9),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      budgetProgress > 0.8 ? Colors.redAccent : const Color(0xFF10B981),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Đã chi tiêu', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                        Text(
                          formatDisplayAmount(spent),
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFEF4444)),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Còn lại', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                        Text(
                          formatDisplayAmount(remaining),
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF10B981)),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 4: TRANG CÁ NHÂN & CÀI ĐẶT
  // ==========================================
  Widget _buildProfileTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 80),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 40,
            backgroundColor: Color(0xFF1E3A8A),
            child: Icon(Icons.person, size: 45, color: Colors.white),
          ),
          const SizedBox(height: 12),
          const Text(
            'Người Dùng Quản Lý Chi Tiêu',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
          ),
          const Text(
            'sinhvien@khoahoc.hue.vn',
            style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 24),

          _buildProfileTile(Icons.security, 'Bảo mật & Mã PIN'),
          _buildProfileTile(Icons.currency_exchange, 'Đơn vị tiền tệ (VND)'),
          _buildProfileTile(Icons.backup_outlined, 'Sao lưu & Đồng bộ SQLite'),
          _buildProfileTile(Icons.info_outline, 'Thông tin phiên bản v1.0.0'),
        ],
      ),
    );
  }

  Widget _buildProfileTile(IconData icon, String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF1E3A8A), size: 22),
        title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.chevron_right, size: 20, color: Color(0xFF94A3B8)),
        onTap: () {},
      ),
    );
  }

  // ==========================================
  // FORM THÊM GIAO DỊCH MỚI (BOTTOM SHEET)
  // ==========================================
  Widget _buildAddTransactionSheet() {
    return StatefulBuilder(
      builder: (context, setSheetState) {
        return _AddTransactionForm(
          initialDate: _selectedFilterDate ?? DateTime.now(),
          expenseCategories: _expenseCategories,
          incomeCategories: _incomeCategories,
          onSave: (newItem) {
            setState(() {
              _transactions.insert(0, newItem);
            });
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Đã thêm "${newItem.title}" thành công!'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
        );
      },
    );
  }
}

// ==========================================
// FORM NHẬP LIỆU GIAO DỊCH MỚI
// ==========================================
class _AddTransactionForm extends StatefulWidget {
  final DateTime initialDate;
  final List<Map<String, dynamic>> expenseCategories;
  final List<Map<String, dynamic>> incomeCategories;
  final ValueChanged<TransactionItem> onSave;

  const _AddTransactionForm({
    required this.initialDate,
    required this.expenseCategories,
    required this.incomeCategories,
    required this.onSave,
  });

  @override
  State<_AddTransactionForm> createState() => _AddTransactionFormState();
}

class _AddTransactionFormState extends State<_AddTransactionForm> {
  TransactionType _selectedType = TransactionType.expense;
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  late Map<String, dynamic> _selectedCategory;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.expenseCategories.first;
    _selectedDate = widget.initialDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    final amountText = _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final amount = int.tryParse(amountText) ?? 0;

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tên giao dịch!'), behavior: SnackBarBehavior.floating),
      );
      return;
    }
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập số tiền hợp lệ lớn hơn 0!'), behavior: SnackBarBehavior.floating),
      );
      return;
    }

    final newItem = TransactionItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      amount: amount,
      type: _selectedType,
      category: _selectedCategory['name'] as String,
      icon: _selectedCategory['icon'] as IconData,
      color: _selectedCategory['color'] as Color,
      date: _selectedDate,
    );

    widget.onSave(newItem);
  }

  @override
  Widget build(BuildContext context) {
    final currentCategories = _selectedType == TransactionType.expense
        ? widget.expenseCategories
        : widget.incomeCategories;

    return Container(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),

            const Center(
              child: Text(
                'Thêm Giao Dịch Mới',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
              ),
            ),
            const SizedBox(height: 16),

            // 1. CHỌN LOẠI: CHI TIÊU HOẶC THU NHẬP
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedType = TransactionType.expense;
                        _selectedCategory = widget.expenseCategories.first;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _selectedType == TransactionType.expense
                            ? const Color(0xFFEF4444)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.remove_circle_outline,
                            size: 18,
                            color: _selectedType == TransactionType.expense ? Colors.white : Colors.grey,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Chi tiêu',
                            style: TextStyle(
                              color: _selectedType == TransactionType.expense ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedType = TransactionType.income;
                        _selectedCategory = widget.incomeCategories.first;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _selectedType == TransactionType.income
                            ? const Color(0xFF10B981)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_circle_outline,
                            size: 18,
                            color: _selectedType == TransactionType.income ? Colors.white : Colors.grey,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Thu nhập',
                            style: TextStyle(
                              color: _selectedType == TransactionType.income ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 2. NHẬP SỐ TIỀN
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: _selectedType == TransactionType.expense
                    ? const Color(0xFFEF4444)
                    : const Color(0xFF10B981),
              ),
              decoration: InputDecoration(
                labelText: 'Số tiền (VNĐ)',
                hintText: 'ví dụ: 50.000',
                prefixIcon: const Icon(Icons.monetization_on_outlined),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: _selectedType == TransactionType.expense
                        ? const Color(0xFFEF4444)
                        : const Color(0xFF10B981),
                    width: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 3. NHẬP TÊN GIAO DỊCH
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Tên giao dịch / Ghi chú',
                hintText: 'ví dụ: Tiền ăn sáng, Cafe bạn bè...',
                prefixIcon: const Icon(Icons.edit_note),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 12),

            // 4. CHỌN NGÀY GIAO DỊCH
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2035),
                );
                if (picked != null) {
                  setState(() {
                    _selectedDate = picked;
                  });
                }
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 18, color: Color(0xFF1E3A8A)),
                    const SizedBox(width: 10),
                    Text(
                      'Ngày: ${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF334155),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'Thay đổi',
                      style: TextStyle(
                        color: Color(0xFF1E3A8A),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // 5. CHỌN DANH MỤC
            const Text(
              'Chọn danh mục:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF475569)),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: currentCategories.map((cat) {
                  final isCatSelected = _selectedCategory['name'] == cat['name'];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: isCatSelected,
                      onSelected: (val) {
                        setState(() {
                          _selectedCategory = cat;
                        });
                      },
                      avatar: Icon(cat['icon'] as IconData, size: 16, color: cat['color'] as Color),
                      label: Text(cat['name'] as String),
                      selectedColor: (cat['color'] as Color).withValues(alpha: 0.2),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),

            // 6. NÚT LƯU GIAO DỊCH
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 2,
                ),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text(
                  'Lưu giao dịch',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
