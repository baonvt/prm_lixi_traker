import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_strings.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/transaction_viewmodel.dart';
import '../widgets/transaction_widgets.dart';
import '../transaction/add_transaction_screen.dart';
import '../history/history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  // Các tab trong bottom navigation
  late final List<Widget> _tabs = [
    const _DashboardTab(),
    const AddTransactionScreen(isTab: true),
    const HistoryScreen(),
    const _ProfileTab(),
  ];

  @override
  void initState() {
    super.initState();
    // Tải dữ liệu khi vào màn home
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionViewModel>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: AppStrings.navHome,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            activeIcon: Icon(Icons.add_circle),
            label: AppStrings.navTransaction,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: AppStrings.navHistory,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: AppStrings.navProfile,
          ),
        ],
      ),
    );
  }
}

// ── Tab Dashboard ─────────────────────────────────

class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionViewModel>(
      builder: (context, vm, _) {
        return Scaffold(
          body: vm.isLoading
              ? const Center(child: CircularProgressIndicator())
              : CustomScrollView(
                  slivers: [
                    _SliverHeader(
                      balance: vm.balance,
                      totalIncome: vm.totalIncome,
                      totalExpense: vm.totalExpense,
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.only(bottom: 24),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          _buildRecentHeader(context),
                          if (vm.recentTransactions.isEmpty)
                            _buildEmptyState()
                          else
                            ...vm.recentTransactions.map(
                              (tx) => TransactionCard(transaction: tx),
                            ),
                        ]),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildRecentHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            AppStrings.recentTransactions,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          TextButton(
            onPressed: () {},
            child: const Text(AppStrings.seeAll),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          
          const SizedBox(height: 12),
          const Text(AppStrings.noData,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  fontSize: 16)),
          const SizedBox(height: 4),
          const Text(AppStrings.noDataHint,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ── SliverAppBar với thẻ số dư ───────────────────

class _SliverHeader extends StatelessWidget {
  final double balance;
  final double totalIncome;
  final double totalExpense;

  const _SliverHeader({
    required this.balance,
    required this.totalIncome,
    required this.totalExpense,
  });

  @override
  Widget build(BuildContext context) {
    final authVm = context.read<AuthViewModel>();

    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: _buildHeaderContent(authVm.displayName),
      ),
      title: const Text(
        AppStrings.appName,
        style: TextStyle(color: Colors.white),
      )
    );
  }

  Widget _buildHeaderContent(String userName) {
    final fmt = NumberFormat('#,###', 'vi_VN');

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primary],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 80, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const Text(
            AppStrings.balance,
            style: TextStyle(fontSize: 14, color: Colors.white70),
          ),
          const SizedBox(height: 4),
          Text(
            '${fmt.format(balance)}${AppStrings.currencyUnit}',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SummaryCard(
                label: AppStrings.totalIncome,
                amount: totalIncome,
                isIncome: true,
              ),
              const SizedBox(width: 12),
              SummaryCard(
                label: AppStrings.totalExpense,
                amount: totalExpense,
                isIncome: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Tab Cá nhân ───────────────────────────────────

class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    final authVm = context.read<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Cá nhân')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: AppColors.primaryLight,
              child: ClipOval(
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              authVm.displayName,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary),
            ),
            Text(
              authVm.email,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 32),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.expense),
              title: const Text('Đăng xuất',
                  style: TextStyle(color: AppColors.expense)),
              onTap: () async {
                await context.read<AuthViewModel>().logout();
              },
            ),
          ],
        ),
      ),
    );
  }
}
