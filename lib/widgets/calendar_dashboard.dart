import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/bet_provider.dart';
import '../theme/app_theme.dart';

class CalendarDashboard extends StatelessWidget {
  const CalendarDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BetProvider>(
      builder: (context, provider, _) {
        final month = provider.viewMonth;
        final monthStr = DateFormat('MMMM yyyy').format(month);

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildHeader(context, provider, monthStr),
                const SizedBox(height: 16),
                _buildDayHeaders(context),
                const SizedBox(height: 4),
                _buildCalendarGrid(context, provider, month),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, BetProvider provider, String monthStr) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: provider.previousMonth,
          icon: const Icon(Icons.chevron_left),
          style: IconButton.styleFrom(
            foregroundColor: AppTheme.textPrimary,
            backgroundColor: AppTheme.surfaceLight,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        Text(monthStr, style: Theme.of(context).textTheme.headlineMedium),
        IconButton(
          onPressed: provider.nextMonth,
          icon: const Icon(Icons.chevron_right),
          style: IconButton.styleFrom(
            foregroundColor: AppTheme.textPrimary,
            backgroundColor: AppTheme.surfaceLight,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDayHeaders(BuildContext context) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Row(
      children: days.map((d) {
        return Expanded(
          child: Center(
            child: Text(
              d,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCalendarGrid(BuildContext context, BetProvider provider, DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final startWeekday = firstDay.weekday % 7;
    final daysInMonth = lastDay.day;
    final today = DateTime.now();

    final cells = <Widget>[];

    for (int i = 0; i < startWeekday; i++) {
      cells.add(const SizedBox());
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(month.year, month.month, day);
      final isToday = date.year == today.year && date.month == today.month && date.day == today.day;
      final isSelected = date.year == provider.selectedDate.year &&
          date.month == provider.selectedDate.month &&
          date.day == provider.selectedDate.day;

      final pl = provider.dailyPL(date);
      final count = provider.dailyBetCount(date);
      final bgColor = AppTheme.dayColor(pl, count);
      final borderColor = isSelected
          ? AppTheme.accent
          : isToday
              ? AppTheme.accent.withValues(alpha: 0.4)
              : Colors.transparent;
      final plSign = pl >= 0 ? '+' : '';
      final plStr = count > 0 ? '$plSign${pl.toStringAsFixed(0)}' : '';

      cells.add(
        GestureDetector(
          onTap: () {
            provider.setSelectedDate(date);
            provider.goToMonth(date);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: borderColor, width: isSelected ? 2 : 1),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$day',
                  style: TextStyle(
                    color: isToday || isSelected ? AppTheme.accent : AppTheme.textPrimary,
                    fontWeight: isToday || isSelected ? FontWeight.w800 : FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
                if (plStr.isNotEmpty)
                  Text(
                    plStr,
                    style: TextStyle(
                      color: pl >= 0 ? AppTheme.winGreen : AppTheme.lossRed,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final cellWidth = (constraints.maxWidth - 28) / 7;
        final cellHeight = cellWidth * 0.85;

        return GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: cellWidth / cellHeight,
          children: cells,
        );
      },
    );
  }
}
