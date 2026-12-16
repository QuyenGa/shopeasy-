import 'package:flutter/material.dart';
import '../models/wallet.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../models/budget.dart';

class ExpenseState extends ChangeNotifier {
  // Singleton instance để dễ dàng dùng chung toàn ứng dụng
  static final ExpenseState _instance = ExpenseState._internal();
  factory ExpenseState() => _instance;

  ExpenseState._internal() {
    _initSampleData();
  }

  // --- CÀI ĐẶT ỨNG DỤNG ---
  bool isAmountHidden = false;
  String currency = 'VND'; // 'VND' hoặc 'USD'
  bool isDarkMode = false;
  String? pinCode; // Mã PIN bảo mật

  // --- DỮ LIỆU CỐT LÕI ---
  late List<WalletItem> wallets;
  late List<CategoryItem> categories;
  late List<TransactionItem> transactions;
  late List<BudgetItem> budgets;
  late List<SavingGoal> savingGoals;

  void toggleAmountVisibility() {
    isAmountHidden = !isAmountHidden;
    notifyListeners();
  }

  void toggleDarkMode() {
    isDarkMode = !isDarkMode;
    notifyListeners();
  }

  void setCurrency(String newCurrency) {
    currency = newCurrency;
    notifyListeners();
  }

  // ==========================================
  // KHỞI TẠO DỮ LIỆU MẪU ĐẦY ĐỦ 7 PHÂN HỆ
  // ==========================================
  void _initSampleData() {
    // 1. Phân hệ 4: Nguồn tiền / Ví
    wallets = [
      WalletItem(
        id: 'w_cash',
        name: 'Tiền mặt',
        type: WalletType.cash,
        balance: 2450000,
        icon: Icons.payments_rounded,
        color: const Color(0xFF10B981),
      ),
      WalletItem(
        id: 'w_vcb',
        name: 'Vietcombank',
        type: WalletType.bank,
        balance: 18200000,
        icon: Icons.account_balance_rounded,
        color: const Color(0xFF006837),
        accountNumber: '**** 8868',
      ),
      WalletItem(
        id: 'w_momo',
        name: 'Ví MoMo',
        type: WalletType.ewallet,
        balance: 1450000,
        icon: Icons.account_balance_wallet_rounded,
        color: const Color(0xFFA50064),
        accountNumber: '098****890',
      ),
      WalletItem(
        id: 'w_credit',
        name: 'Thẻ tín dụng VPBank',
        type: WalletType.credit,
        balance: -1200000,
        icon: Icons.credit_card_rounded,
        color: const Color(0xFFEF4444),
        accountNumber: '**** 1234',
      ),
    ];

    // 2. Phân hệ 3: Quản lý danh mục (Kèm danh mục con Sub-categories)
    categories = [
      CategoryItem(
        id: 'c_food',
        name: 'Ăn uống',
        type: CategoryType.expense,
        icon: Icons.restaurant,
        color: const Color(0xFFFF6B6B),
        subCategories: ['Bữa sáng', 'Cơm trưa', 'Ăn tối', 'Cafe & Trà sữa', 'Đi siêu thị'],
      ),
      CategoryItem(
        id: 'c_transport',
        name: 'Đi lại',
        type: CategoryType.expense,
        icon: Icons.directions_car,
        color: const Color(0xFF4D96FF),
        subCategories: ['Đổ xăng', 'Gửi xe', 'Bảo dưỡng xe', 'Taxi / Grab', 'Vé cầu đường'],
      ),
      CategoryItem(
        id: 'c_shopping',
        name: 'Mua sắm',
        type: CategoryType.expense,
        icon: Icons.shopping_bag,
        color: const Color(0xFF9B51E0),
        subCategories: ['Quần áo', 'Đồ công nghệ', 'Gia dụng', 'Mỹ phẩm'],
      ),
      CategoryItem(
        id: 'c_bills',
        name: 'Hóa đơn & Tiện ích',
        type: CategoryType.expense,
        icon: Icons.receipt_long,
        color: const Color(0xFFFF9F43),
        subCategories: ['Tiền điện', 'Tiền nước', 'Internet cáp quang', 'Tiền phòng trọ'],
      ),
      CategoryItem(
        id: 'c_entertainment',
        name: 'Giải trí & Du lịch',
        type: CategoryType.expense,
        icon: Icons.sports_esports,
        color: const Color(0xFF10AC84),
        subCategories: ['Xem phim', 'Game', 'Khách sạn', 'Vé tham quan'],
      ),
      CategoryItem(
        id: 'c_salary',
        name: 'Tiền lương',
        type: CategoryType.income,
        icon: Icons.monetization_on,
        color: const Color(0xFF10B981),
        subCategories: ['Lương cứng', 'Lương làm thêm', 'Phụ cấp'],
      ),
      CategoryItem(
        id: 'c_bonus',
        name: 'Thưởng & Đầu tư',
        type: CategoryType.income,
        icon: Icons.card_giftcard,
        color: const Color(0xFF059669),
        subCategories: ['Thưởng dự án', 'Tiền lãi ngân hàng', 'Cổ tức'],
      ),
      CategoryItem(
        id: 'c_transfer',
        name: 'Chuyển tiền',
        type: CategoryType.expense,
        icon: Icons.swap_horiz_rounded,
        color: const Color(0xFF0284C7),
        subCategories: ['Nạp ví', 'Rút tiền', 'Chuyển khoản nội bộ'],
      ),
    ];

    // 3. Phân hệ 2: Danh sách giao dịch
    final now = DateTime.now();
    transactions = [
      TransactionItem(
        id: 't_1',
        title: 'Nhận lương tháng 11',
        amount: 18000000,
        type: TransactionType.income,
        categoryId: 'c_salary',
        subCategory: 'Lương cứng',
        walletId: 'w_vcb',
        date: now.subtract(const Duration(hours: 3)),
        note: 'Công ty chuyển khoản lương tháng',
      ),
      TransactionItem(
        id: 't_2',
        title: 'Ăn trưa cơm tấm sườn chả',
        amount: 45000,
        type: TransactionType.expense,
        categoryId: 'c_food',
        subCategory: 'Cơm trưa',
        walletId: 'w_cash',
        date: now.subtract(const Duration(hours: 6)),
        note: 'Ăn cùng đồng nghiệp',
      ),
      TransactionItem(
        id: 't_3',
        title: 'Đổ xăng xe máy',
        amount: 90000,
        type: TransactionType.expense,
        categoryId: 'c_transport',
        subCategory: 'Đổ xăng',
        walletId: 'w_momo',
        date: now.subtract(const Duration(days: 1, hours: 2)),
        note: 'Đổ đầy bình cây xăng Petrolimex',
      ),
      TransactionItem(
        id: 't_4',
        title: 'Nạp tiền ví MoMo từ Vietcombank',
        amount: 500000,
        type: TransactionType.transfer,
        categoryId: 'c_transfer',
        walletId: 'w_vcb',
        toWalletId: 'w_momo',
        date: now.subtract(const Duration(days: 1, hours: 5)),
        note: 'Nạp ví để thanh toán hóa đơn',
      ),
      TransactionItem(
        id: 't_5',
        title: 'Mua tai nghe không dây',
        amount: 450000,
        type: TransactionType.expense,
        categoryId: 'c_shopping',
        subCategory: 'Đồ công nghệ',
        walletId: 'w_momo',
        date: now.subtract(const Duration(days: 2)),
        note: 'Mua trên sàn online',
      ),
      TransactionItem(
        id: 't_6',
        title: 'Thưởng KPI hoàn thành tốt',
        amount: 2500000,
        type: TransactionType.income,
        categoryId: 'c_bonus',
        subCategory: 'Thưởng dự án',
        walletId: 'w_vcb',
        date: now.subtract(const Duration(days: 3)),
        note: 'Thưởng quý 4',
      ),
      TransactionItem(
        id: 't_7',
        title: 'Tiền điện & Nước phòng trọ',
        amount: 550000,
        type: TransactionType.expense,
        categoryId: 'c_bills',
        subCategory: 'Tiền điện',
        walletId: 'w_vcb',
        date: now.subtract(const Duration(days: 4)),
        note: 'Chuyển khoản cho chủ trọ',
      ),
    ];

    // 4. Phân hệ 5: Ngân sách (Budgets)
    budgets = [
      BudgetItem(
        id: 'b_food',
        categoryId: 'c_food',
        limitAmount: 3000000, // Ngân sách ăn uống 3 triệu/tháng
        month: '11/2026',
      ),
      BudgetItem(
        id: 'b_shopping',
        categoryId: 'c_shopping',
        limitAmount: 2000000, // Ngân sách mua sắm 2 triệu/tháng
        month: '11/2026',
      ),
      BudgetItem(
        id: 'b_bills',
        categoryId: 'c_bills',
        limitAmount: 1500000,
        month: '11/2026',
      ),
    ];

    // 5. Phân hệ 5: Mục tiêu tiết kiệm (Saving Goals)
    savingGoals = [
      SavingGoal(
        id: 'g_bike',
        title: 'Mua xe máy tay ga mới',
        targetAmount: 35000000,
        currentAmount: 22000000,
        deadline: DateTime(2027, 3, 30),
        icon: Icons.two_wheeler_rounded,
        color: const Color(0xFF2563EB),
      ),
      SavingGoal(
        id: 'g_travel',
        title: 'Chuyến du lịch Đà Nẵng hè',
        targetAmount: 8000000,
        currentAmount: 5500000,
        deadline: DateTime(2027, 6, 15),
        icon: Icons.beach_access_rounded,
        color: const Color(0xFFF59E0B),
      ),
      SavingGoal(
        id: 'g_emergency',
        title: 'Quỹ dự phòng khẩn cấp',
        targetAmount: 20000000,
        currentAmount: 14000000,
        deadline: DateTime(2027, 12, 31),
        icon: Icons.shield_rounded,
        color: const Color(0xFF10B981),
      ),
    ];
  }

  // ==========================================
  // CÁC HÀM TÍNH TOÁN & THỐNG KÊ (Phân hệ 1 & 6)
  // ==========================================
  // Tổng tài sản từ tất cả các ví
  int get totalNetWorth {
    return wallets.fold(0, (sum, w) => sum + w.balance);
  }

  int get totalIncomeThisMonth {
    return transactions
        .where((t) => t.type == TransactionType.income)
        .fold(0, (sum, t) => sum + t.amount);
  }

  int get totalExpenseThisMonth {
    return transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0, (sum, t) => sum + t.amount);
  }

  // Lấy danh mục theo ID
  CategoryItem getCategoryById(String id) {
    return categories.firstWhere(
      (c) => c.id == id,
      orElse: () => CategoryItem(
        id: 'unknown',
        name: 'Khác',
        type: CategoryType.expense,
        icon: Icons.category,
        color: Colors.grey,
      ),
    );
  }

  // Lấy ví theo ID
  WalletItem getWalletById(String id) {
    return wallets.firstWhere(
      (w) => w.id == id,
      orElse: () => WalletItem(
        id: 'unknown',
        name: 'Ví mặc định',
        type: WalletType.cash,
        balance: 0,
        icon: Icons.wallet,
        color: Colors.grey,
      ),
    );
  }

  // Tổng chi tiêu cho một danh mục trong tháng
  int getSpentAmountForCategory(String categoryId) {
    return transactions
        .where((t) => t.type == TransactionType.expense && t.categoryId == categoryId)
        .fold(0, (sum, t) => sum + t.amount);
  }

  // ==========================================
  // CÁC HÀM NGHIỆP VỤ (CRUD & CHUYỂN TIỀN)
  // ==========================================
  // Thêm giao dịch (Thu, Chi, Chuyển tiền)
  void addTransaction(TransactionItem item) {
    transactions.insert(0, item);

    // Cập nhật số dư ví
    if (item.type == TransactionType.income) {
      final wallet = getWalletById(item.walletId);
      wallet.balance += item.amount;
    } else if (item.type == TransactionType.expense) {
      final wallet = getWalletById(item.walletId);
      wallet.balance -= item.amount;
    } else if (item.type == TransactionType.transfer && item.toWalletId != null) {
      // Chuyển tiền: trừ ví nguồn, cộng ví đích
      final fromWallet = getWalletById(item.walletId);
      final toWallet = getWalletById(item.toWalletId!);
      fromWallet.balance -= item.amount;
      toWallet.balance += item.amount;
    }

    notifyListeners();
  }

  // Xóa giao dịch (hoàn lại số dư ví tương ứng)
  void deleteTransaction(TransactionItem item) {
    transactions.removeWhere((t) => t.id == item.id);

    // Hoàn tác số dư ví
    if (item.type == TransactionType.income) {
      final wallet = getWalletById(item.walletId);
      wallet.balance -= item.amount;
    } else if (item.type == TransactionType.expense) {
      final wallet = getWalletById(item.walletId);
      wallet.balance += item.amount;
    } else if (item.type == TransactionType.transfer && item.toWalletId != null) {
      final fromWallet = getWalletById(item.walletId);
      final toWallet = getWalletById(item.toWalletId!);
      fromWallet.balance += item.amount;
      toWallet.balance -= item.amount;
    }

    notifyListeners();
  }

  // Thêm ví mới (Phân hệ 4)
  void addWallet(WalletItem wallet) {
    wallets.add(wallet);
    notifyListeners();
  }

  // Thêm danh mục mới (Phân hệ 3)
  void addCategory(CategoryItem category) {
    categories.add(category);
    notifyListeners();
  }

  // Thêm danh mục con (Sub-category)
  void addSubCategory(String categoryId, String subCategory) {
    final cat = getCategoryById(categoryId);
    if (!cat.subCategories.contains(subCategory)) {
      cat.subCategories.add(subCategory);
      notifyListeners();
    }
  }

  // Xóa danh mục
  void deleteCategory(String categoryId) {
    categories.removeWhere((c) => c.id == categoryId);
    notifyListeners();
  }

  // Trích tiền vào mục tiêu tiết kiệm (Phân hệ 5)
  bool depositToSavingGoal(String goalId, String fromWalletId, int amount) {
    final wallet = getWalletById(fromWalletId);
    if (wallet.balance < amount) {
      return false; // Không đủ tiền
    }

    final goal = savingGoals.firstWhere((g) => g.id == goalId);
    wallet.balance -= amount;
    goal.currentAmount += amount;

    // Tự động ghi lại một giao dịch chuyển tiền vào quỹ
    transactions.insert(
      0,
      TransactionItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'Trích tiền vào quỹ: ${goal.title}',
        amount: amount,
        type: TransactionType.expense,
        categoryId: 'c_transfer',
        subCategory: 'Tiết kiệm',
        walletId: fromWalletId,
        date: DateTime.now(),
        note: 'Góp quỹ ${goal.title}',
      ),
    );

    notifyListeners();
    return true;
  }

  // Thêm mục tiêu tiết kiệm mới (Phân hệ 5)
  void addSavingGoal(SavingGoal goal) {
    savingGoals.add(goal);
    notifyListeners();
  }

  // Đặt hoặc cập nhật ngân sách (Phân hệ 5)
  void setBudget(String categoryId, int limitAmount) {
    final index = budgets.indexWhere((b) => b.categoryId == categoryId);
    if (index >= 0) {
      budgets[index] = BudgetItem(
        id: budgets[index].id,
        categoryId: categoryId,
        limitAmount: limitAmount,
        month: '11/2026',
      );
    } else {
      budgets.add(
        BudgetItem(
          id: 'b_${DateTime.now().millisecondsSinceEpoch}',
          categoryId: categoryId,
          limitAmount: limitAmount,
          month: '11/2026',
        ),
      );
    }
    notifyListeners();
  }

  // Định dạng số tiền chuyên nghiệp
  String formatCurrency(int amount) {
    if (isAmountHidden) {
      return '••••••••';
    }

    final isNegative = amount < 0;
    final absAmount = amount.abs();
    final str = absAmount.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count % 3 == 0 && i > 0) {
        buffer.write('.');
      }
    }
    final prefix = isNegative ? '- ' : '';
    return '$prefix${buffer.toString().split('').reversed.join('')} $currency';
  }

  // Xuất dữ liệu giao dịch ra file CSV / Excel giả lập (Phân hệ 7)
  String exportTransactionsToCsv() {
    final buffer = StringBuffer();
    buffer.writeln('Mã giao dịch,Tiêu đề,Số tiền,Loại,Danh mục,Nguồn ví,Ngày tháng,Ghi chú');
    for (final t in transactions) {
      final cat = getCategoryById(t.categoryId).name;
      final wallet = getWalletById(t.walletId).name;
      final typeStr = t.type == TransactionType.income
          ? 'Thu nhập'
          : (t.type == TransactionType.expense ? 'Chi tiêu' : 'Chuyển tiền');
      final dateStr = '${t.date.day}/${t.date.month}/${t.date.year}';
      buffer.writeln(
        '${t.id},"${t.title}",${t.amount},$typeStr,"$cat","$wallet",$dateStr,"${t.note ?? ''}"',
      );
    }
    return buffer.toString();
  }
}
