import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../services/expense_service.dart';

class ChartsScreen extends StatefulWidget {
  final List<Expense> expenses;

  const ChartsScreen({super.key, required this.expenses});

  @override
  _ChartsScreenState createState() => _ChartsScreenState();
}

class _ChartsScreenState extends State<ChartsScreen> {
  final ExpenseService _expenseService = ExpenseService();
  final String _selectedPeriod = 'All Time';

  @override
  Widget build(BuildContext context) {
    final categoryTotals = _expenseService.getCategoryTotals(widget.expenses);
    final total = categoryTotals.values.fold(
      0.0,
      (sum, amount) => sum + amount,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Spending Analytics')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Period Selector
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      'Total Spending',
                      style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Spending by Category',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            // Category Breakdown
            Expanded(
              child: ListView(
                children: categoryTotals.entries.map((entry) {
                  final percentage =
                      total > 0 ? (entry.value / total * 100) : 0;

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: _getCategoryColor(entry.key),
                        child: Icon(
                          _getCategoryIcon(entry.key),
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      title: Text(entry.key),
                      subtitle: LinearProgressIndicator(
                        value: total > 0 ? entry.value / total : 0,
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _getCategoryColor(entry.key),
                        ),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '\$${entry.value.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                          Text(
                            '${percentage.toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            // Simple Bar Chart Visualization
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Category Comparison',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: CustomPaint(
                        painter: BarChartPainter(
                          categoryTotals: categoryTotals,
                          total: total,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Food':
        return Colors.green;
      case 'Transport':
        return Colors.blue;
      case 'Entertainment':
        return Colors.orange;
      case 'Bills':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Food':
        return Icons.restaurant;
      case 'Transport':
        return Icons.directions_car;
      case 'Entertainment':
        return Icons.movie;
      case 'Bills':
        return Icons.receipt;
      default:
        return Icons.attach_money;
    }
  }
}

class BarChartPainter extends CustomPainter {
  final Map<String, double> categoryTotals;
  final double total;

  BarChartPainter({required this.categoryTotals, required this.total});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    final barWidth = size.width / categoryTotals.length * 0.6;
    final spacing = size.width / categoryTotals.length * 0.4;
    final maxHeight = size.height * 0.8;

    int index = 0;
    categoryTotals.forEach((category, amount) {
      final barHeight = total > 0 ? (amount / total * maxHeight) : 0;
      final x = index * (barWidth + spacing) + spacing / 2;
      final y = size.height - barHeight;

      paint.color = _getCategoryColor(category);
      canvas.drawRect(
          Rect.fromLTWH(x.toDouble(), y.toDouble(), barWidth.toDouble(),
              barHeight.toDouble()),
          paint);

      // Draw category label
      final textPainter = TextPainter(
        text: TextSpan(
          text: category.substring(0, 3),
          style: const TextStyle(color: Colors.black, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x + barWidth / 2 - textPainter.width / 2, size.height - 15),
      );

      // Draw amount
      final amountPainter = TextPainter(
        text: TextSpan(
          text: '\$${amount.toStringAsFixed(0)}',
          style: const TextStyle(color: Colors.black, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      );
      amountPainter.layout();
      amountPainter.paint(
        canvas,
        Offset(x + barWidth / 2 - amountPainter.width / 2, y - 15),
      );

      index++;
    });
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Food':
        return Colors.green;
      case 'Transport':
        return Colors.blue;
      case 'Entertainment':
        return Colors.orange;
      case 'Bills':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}
