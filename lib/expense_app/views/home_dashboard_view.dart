import 'package:flutter/material.dart';
import '../services/expense_state.dart';
import '../models/transaction.dart';
import '../models/wallet.dart';

class HomeDashboardView extends StatelessWidget {
  final VoidCallback onSeeAllTransactions;
  final VoidCallback onOpenAddTransaction;
  final VoidCallback onOpenTransfer;
  final VoidCallback onOpenAnalytics;

  const HomeDashboardView({
    super.key,
    required this.onSeeAllTransactions,
    required this.onOpenAddTransaction,
    required this.onOpenTransfer,
    required this.onOpenAnalytics,
  });

  @override
  Widget build(BuildContext context) {
    final state = ExpenseState();

    return ListenableBuilder(
      listenable: state,
      builder: (context, child) {
        final recentTransactions = state.transactions.take(6).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ------------------------------------------
              // 1. THẺ TỔNG TÀI SẢN (DASHBOARD CARD)
              // ------------------------------------------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1E3A8A).withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tổng tài sản ròng',
                          style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                        InkWell(
                          onTap: state.toggleAmountVisibility,
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              state.isAmountHidden
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      state.formatCurrency(state.totalNetWorth),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Tóm tắt Thu nhập & Chi tiêu tháng
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          // Thu nhập tháng
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF10B981).withValues(alpha: 0.25),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.add_circle_outline, color: Color(0xFF4ADE80), size: 18),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Thu nhập', style: TextStyle(color: Colors.white70, fontSize: 11)),
                                      const SizedBox(height: 2),
                                      Text(
                                        state.formatCurrency(state.totalIncomeThisMonth),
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
                          Container(width: 1, height: 32, color: Colors.white24),
                          const SizedBox(width: 12),
                          // Chi tiêu tháng
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEF4444).withValues(alpha: 0.25),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.remove_circle_outline, color: Color(0xFFF87171), size: 18),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Chi tiêu', style: TextStyle(color: Colors.white70, fontSize: 11)),
                                      const SizedBox(height: 2),
                                      Text(
                                        state.formatCurrency(state.totalExpenseThisMonth),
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
              ),

              const SizedBox(height: 20),

              // ------------------------------------------
              // PHÍM TẮT NHANH (QUICK ACTIONS)
              // ------------------------------------------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildQuickAction(
                    icon: Icons.add_circle,
                    color: const Color(0xFF2563EB),
                    label: 'Thêm giao dịch',
                    onTap: onOpenAddTransaction,
                  ),
                  _buildQuickAction(
                    icon: Icons.swap_horiz_rounded,
                    color: const Color(0xFF0284C7),
                    label: 'Chuyển tiền',
                    onTap: onOpenTransfer,
                  ),
                  _buildQuickAction(
                    icon: Icons.pie_chart_rounded,
                    color: const Color(0xFF7C3AED),
                    label: 'Xem thống kê',
                    onTap: onOpenAnalytics,
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // ------------------------------------------
              // 2. PHÂN HỆ VÍ / NGUỒN TIỀN CỦA TÔI
              // ------------------------------------------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Nguồn tiền / Ví',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                  ),
                  Text(
                    '${state.wallets.length} nguồn tiền',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              SizedBox(
                height: 112,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: state.wallets.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final wallet = state.wallets[index];
                    return _buildWalletCard(wallet, state);
                  },
                ),
              ),

              const SizedBox(height: 24),

              // ------------------------------------------
              // 3. GIAO DỊCH GẦN ĐÂY (RECENT TRANSACTIONS)
              // ------------------------------------------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Giao dịch gần đây',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                  ),
                  InkWell(
                    onTap: onSeeAllTransactions,
                    child: const Row(
                      children: [
                        Text(
                          'Xem tất cả',
                          style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        SizedBox(width: 2),
                        Icon(Icons.chevron_right, size: 16, color: Color(0xFF2563EB)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Danh sách giao dịch
              if (recentTransactions.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text('Chưa có giao dịch nào', style: TextStyle(color: Colors.grey)),
                  ),
                )
              else
                ...recentTransactions.map((item) {
                  return _buildTransactionRow(item, state);
                }),
            ],
          ),
        );
      },
    );
  }

  // Nút hành động nhanh
  Widget _buildQuickAction({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 102,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
            ),
          ],
        ),
      ),
    );
  }

  // Thẻ ví cuộn ngang
  Widget _buildWalletCard(WalletItem wallet, ExpenseState state) {
    return Container(
      width: 170,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(wallet.icon, color: wallet.color, size: 22),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: wallet.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  wallet.typeName,
                  style: TextStyle(fontSize: 9, color: wallet.color, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                wallet.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 2),
              Text(
                state.formatCurrency(wallet.balance),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: wallet.balance < 0 ? const Color(0xFFEF4444) : const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Từng dòng giao dịch
  Widget _buildTransactionRow(TransactionItem item, ExpenseState state) {
    final cat = state.getCategoryById(item.categoryId);
    final wallet = state.getWalletById(item.walletId);
    final isIncome = item.type == TransactionType.income;
    final isTransfer = item.type == TransactionType.transfer;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: cat.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(cat.icon, color: cat.color, size: 20),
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
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      wallet.name,
                      style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                    ),
                    if (isTransfer && item.toWalletId != null) ...[
                      const Text(' ➔ ', style: TextStyle(fontSize: 10, color: Color(0xFF0284C7))),
                      Text(
                        state.getWalletById(item.toWalletId!).name,
                        style: const TextStyle(fontSize: 11, color: Color(0xFF0284C7), fontWeight: FontWeight.bold),
                      ),
                    ],
                    const Text(' • ', style: TextStyle(color: Color(0xFF94A3B8))),
                    Text(
                      '${item.date.day.toString().padLeft(2, '0')}/${item.date.month.toString().padLeft(2, '0')}',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            isTransfer
                ? state.formatCurrency(item.amount)
                : '${isIncome ? '+' : '-'} ${state.formatCurrency(item.amount)}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isTransfer
                  ? const Color(0xFF0284C7)
                  : (isIncome ? const Color(0xFF10B981) : const Color(0xFFEF4444)),
            ),
          ),
        ],
      ),
    );
  }
}
