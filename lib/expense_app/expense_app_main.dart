import 'package:flutter/material.dart';
import 'services/expense_state.dart';
import 'views/home_dashboard_view.dart';
import 'views/transactions_view.dart';
import 'views/wallets_view.dart';
import 'views/budgets_goals_view.dart';
import 'views/analytics_view.dart';
import 'views/categories_view.dart';
import 'views/profile_settings_view.dart';
import 'views/add_transaction_modal.dart';

class ExpenseAppMain extends StatefulWidget {
  const ExpenseAppMain({super.key});

  @override
  State<ExpenseAppMain> createState() => _ExpenseAppMainState();
}

class _ExpenseAppMainState extends State<ExpenseAppMain> {
  final ExpenseState _state = ExpenseState();
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _state.addListener(_onStateChange);
  }

  @override
  void dispose() {
    _state.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  void _openAddTransaction() {
    AddTransactionModal.show(context);
  }

  @override
  Widget build(BuildContext context) {
    // Các màn hình chính trong BottomNavigationBar
    final pages = [
      HomeDashboardView(
        onSeeAllTransactions: () => setState(() => _currentIndex = 1),
        onOpenAddTransaction: _openAddTransaction,
        onOpenTransfer: () => setState(() => _currentIndex = 2),
        onOpenAnalytics: () => setState(() => _currentIndex = 4),
      ),
      const TransactionsView(),
      const WalletsView(),
      const BudgetsGoalsView(),
      const AnalyticsView(),
    ];

    return MaterialApp(
      title: 'Quản Lý Chi Tiêu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: _state.isDarkMode ? Brightness.dark : Brightness.light,
        colorSchemeSeed: const Color(0xFF1E3A8A),
        scaffoldBackgroundColor: _state.isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Color(0xFF1E3A8A),
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
      ),
      home: Scaffold(
        appBar: _currentIndex == 0
            ? AppBar(
                title: const Row(
                  children: [
                    Icon(Icons.account_balance_wallet, size: 22),
                    SizedBox(width: 10),
                    Text(
                      'Sổ Chi Tiêu Cá Nhân',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                actions: [
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.calendar_today, size: 14, color: Colors.white),
                        SizedBox(width: 6),
                        Text(
                          'Tháng 11, 2026',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.category_outlined),
                    tooltip: 'Quản lý danh mục',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CategoriesView()),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings_outlined),
                    tooltip: 'Cài đặt & Tài khoản',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ProfileSettingsView()),
                      );
                    },
                  ),
                  const SizedBox(width: 4),
                ],
              )
            : null,
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.account_balance_wallet, size: 32, color: Color(0xFF1E3A8A)),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Sổ Chi Tiêu Pro',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Tổng số dư: ${_state.formatCurrency(_state.totalNetWorth)}',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.dashboard_outlined, color: Color(0xFF1E3A8A)),
                title: const Text('1. Phân hệ Tổng quan (Dashboard)'),
                selected: _currentIndex == 0,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _currentIndex = 0);
                },
              ),
              ListTile(
                leading: const Icon(Icons.receipt_long_outlined, color: Color(0xFF1E3A8A)),
                title: const Text('2. Quản lý Giao dịch (CRUD & Lọc)'),
                selected: _currentIndex == 1,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _currentIndex = 1);
                },
              ),
              ListTile(
                leading: const Icon(Icons.category_outlined, color: Color(0xFF1E3A8A)),
                title: const Text('3. Quản lý Danh mục (Cha & Con)'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoriesView()));
                },
              ),
              ListTile(
                leading: const Icon(Icons.account_balance_outlined, color: Color(0xFF1E3A8A)),
                title: const Text('4. Quản lý Nguồn tiền & Ví'),
                selected: _currentIndex == 2,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _currentIndex = 2);
                },
              ),
              ListTile(
                leading: const Icon(Icons.pie_chart_outline, color: Color(0xFF1E3A8A)),
                title: const Text('5. Ngân sách & Mục tiêu'),
                selected: _currentIndex == 3,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _currentIndex = 3);
                },
              ),
              ListTile(
                leading: const Icon(Icons.bar_chart_outlined, color: Color(0xFF1E3A8A)),
                title: const Text('6. Báo cáo & Thống kê'),
                selected: _currentIndex == 4,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _currentIndex = 4);
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.settings_outlined, color: Color(0xFF1E3A8A)),
                title: const Text('7. Tài khoản & Cài đặt (Xuất Excel)'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileSettingsView()));
                },
              ),
            ],
          ),
        ),
        body: IndexedStack(
          index: _currentIndex,
          children: pages,
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _openAddTransaction,
          backgroundColor: const Color(0xFF1E3A8A),
          foregroundColor: Colors.white,
          shape: const CircleBorder(),
          elevation: 4,
          tooltip: 'Thêm giao dịch mới',
          child: const Icon(Icons.add, size: 28),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          height: 65,
          elevation: 8,
          onDestinationSelected: (idx) {
            setState(() {
              _currentIndex = idx;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Tổng quan',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Giao dịch',
            ),
            NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: Icon(Icons.account_balance_wallet),
              label: 'Ví tiền',
            ),
            NavigationDestination(
              icon: Icon(Icons.pie_chart_outline),
              selectedIcon: Icon(Icons.pie_chart),
              label: 'Ngân sách',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'Báo cáo',
            ),
          ],
        ),
      ),
    );
  }
}
