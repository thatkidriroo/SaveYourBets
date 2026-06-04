import 'package:flutter/material.dart';
import '../widgets/app_logo.dart';
import '../widgets/bet_form.dart';
import '../widgets/bet_list.dart';
import '../widgets/calendar_dashboard.dart';
import '../widgets/stats_bar.dart';
import '../widgets/today_matches.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLogo(size: 30),
            const SizedBox(width: 10),
            const Text('SaveYourBets'),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const StatsBar(),
              const SizedBox(height: 16),
              const CalendarDashboard(),
              const SizedBox(height: 16),
              const BetForm(),
              const SizedBox(height: 16),
              const BetList(),
              const SizedBox(height: 16),
              const Divider(color: AppTheme.border),
              const SizedBox(height: 12),
              const TodayMatches(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
