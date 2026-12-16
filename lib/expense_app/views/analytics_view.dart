import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../services/expense_state.dart';

class AnalyticsView extends StatefulWidget {
  const AnalyticsView({super.key});

  @override
  State<AnalyticsView> createState() => _AnalyticsViewState();
}

class _AnalyticsViewState extends State<AnalyticsView> {
  final ExpenseState _state = ExpenseState();
  String _timeRange = 'this_month'; // 'this_month', 'last_month', 'this_year'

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

  @override
  Widget build(BuildContext context) {
    // 1. Phân loại và tính toán dữ liệu theo danh mục chi tiêu
    final expenseMap = <String, int>{};
    int totalExpense = 0;
    int totalIncome = 0;

    for (final t in _state.transactions) {
      if (t.type == TransactionType.expense) {
        totalExpense += t.amount;
        expenseMap[t.categoryId] = (expenseMap[t.categoryId] ?? 0) + t.amount;
      } else if (t.type == TransactionType.income) {
        totalIncome += t.amount;
      }
    }

    final netCashflow = totalIncome - totalExpense;
    final savingsRate = totalIncome > 0 ? ((netCashflow / totalIncome) * 100).clamp(0, 100) : 0.0;

    // Sắp xếp danh mục theo số tiền giảm dần
    final sortedCategories = expenseMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Báo cáo & Phân tích', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Thanh chọn kỳ báo cáo
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6),
                ],
              ),
              child: Row(
                children: [
                  _timeChip('Tháng 11/2026', 'this_month'),
                  _timeChip('Tháng trước', 'last_month'),
                  _timeChip('Năm 2026', 'this_year'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. Thẻ dòng tiền ròng (Cashflow Card)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Báo cáo dòng tiền ròng',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Tỷ lệ tiết kiệm: ${savingsRate.toStringAsFixed(1)}%',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF10B981)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _cashflowColumn(
                          'Thu nhập',
                          '+${_state.formatCurrency(totalIncome)}',
                          const Color(0xFF10B981),
                          Icons.arrow_downward_rounded,
                        ),
                      ),
                      Container(height: 38, width: 1, color: Colors.grey.shade200),
                      Expanded(
                        child: _cashflowColumn(
                          'Chi tiêu',
                          '-${_state.formatCurrency(totalExpense)}',
                          const Color(0xFFEF4444),
                          Icons.arrow_upward_rounded,
                        ),
                      ),
                      Container(height: 38, width: 1, color: Colors.grey.shade200),
                      Expanded(
                        child: _cashflowColumn(
                          'Thặng dư ròng',
                          _state.formatCurrency(netCashflow),
                          netCashflow >= 0 ? const Color(0xFF2563EB) : const Color(0xFFDC2626),
                          Icons.savings_outlined,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 3. Biểu đồ cột: So sánh Thu vs Chi
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'So sánh Thu nhập vs Chi tiêu',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B)),
                  ),
                  const SizedBox(height: 20),
                  _buildComparisonBarChart(totalIncome, totalExpense),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 4. Biểu đồ tròn: Cơ cấu chi tiêu theo danh mục
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Cơ cấu chi tiêu theo danh mục',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B)),
                  ),
                  const SizedBox(height: 16),
                  if (totalExpense == 0)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('Chưa có khoản chi nào trong kỳ này'),
                      ),
                    )
                  else ...[
                    Center(
                      child: SizedBox(
                        width: 190,
                        height: 190,
                        child: CustomPaint(
                          painter: _PieChartPainter(
                            categories: sortedCategories,
                            total: totalExpense,
                            state: _state,
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Tổng chi',
                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _state.formatCurrency(totalExpense),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 8),
                    const Text(
                      'Chi tiết theo tỷ trọng',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
                    ),
                    const SizedBox(height: 8),

                    // Danh sách tỷ trọng từng danh mục
                    ...sortedCategories.map((entry) {
                      final category = _state.getCategoryById(entry.key);
                      final amount = entry.value;
                      final percent = (amount / totalExpense) * 100;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: category.color.withValues(alpha: 0.15),
                                  child: Icon(category.icon, size: 16, color: category.color),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    category.name,
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                                  ),
                                ),
                                Text(
                                  '${percent.toStringAsFixed(1)}%',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: category.color,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  _state.formatCurrency(amount),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: percent / 100,
                                minHeight: 6,
                                backgroundColor: Colors.grey.shade100,
                                valueColor: AlwaysStoppedAnimation<Color>(category.color),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _timeChip(String label, String key) {
    final isSelected = _timeRange == key;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _timeRange = key;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF1E3A8A) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? Colors.white : Colors.grey.shade700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _cashflowColumn(String title, String amount, Color color, IconData icon) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(title, style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          amount,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  Widget _buildComparisonBarChart(int income, int expense) {
    final maxAmount = math.max(income, expense);
    final incomeFraction = maxAmount > 0 ? (income / maxAmount) : 0.0;
    final expenseFraction = maxAmount > 0 ? (expense / maxAmount) : 0.0;

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Cột Thu nhập
            Column(
              children: [
                Text(
                  _state.formatCurrency(income),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF10B981)),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 50,
                  height: 140 * incomeFraction,
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF10B981).withValues(alpha: 0.3), blurRadius: 4),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Text('Thu nhập', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),

            // Cột Chi tiêu
            Column(
              children: [
                Text(
                  _state.formatCurrency(expense),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFEF4444)),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 50,
                  height: 140 * expenseFraction,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFFEF4444).withValues(alpha: 0.3), blurRadius: 4),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Text('Chi tiêu', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        const Divider(),
        Text(
          income >= expense
              ? 'Thặng dư ngân sách: ${_state.formatCurrency(income - expense)}'
              : 'Thâm hụt chi tiêu: ${_state.formatCurrency(expense - income)}',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: income >= expense ? const Color(0xFF10B981) : const Color(0xFFEF4444),
          ),
        ),
      ],
    );
  }
}

// CustomPainter vẽ biểu đồ tròn Donut Chart
class _PieChartPainter extends CustomPainter {
  final List<MapEntry<String, int>> categories;
  final int total;
  final ExpenseState state;

  _PieChartPainter({
    required this.categories,
    required this.total,
    required this.state,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final strokeWidth = 28.0;

    final rect = Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);

    double startAngle = -math.pi / 2;

    for (final entry in categories) {
      final category = state.getCategoryById(entry.key);
      final sweepAngle = (entry.value / total) * 2 * math.pi;

      final paint = Paint()
        ..color = category.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _PieChartPainter oldDelegate) {
    return oldDelegate.total != total || oldDelegate.categories != categories;
  }
}
