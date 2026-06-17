import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../providers/payments_provider.dart';

/// Payments Screen
class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<PaymentsProvider>().loadPayments());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDim],
                ),
              ),
              padding: const EdgeInsets.all(20),
              child: SafeArea(
                child: Text(
                  'Payments',
                  style: AppTheme.fredokaLarge.copyWith(color: Colors.white),
                ),
              ),
            ),
          ),
          Consumer<PaymentsProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading) {
                return const SliverFillRemaining(
                  child: Center(
                      child:
                          CircularProgressIndicator(color: AppColors.primary)),
                );
              }
              if (provider.error != null) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 64, color: AppColors.error),
                        const SizedBox(height: 16),
                        Text(
                          provider.error!,
                          style: const TextStyle(color: AppColors.onSurfaceVariant),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () =>
                              context.read<PaymentsProvider>().loadPayments(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (provider.payments.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.payment, size: 64, color: AppColors.primary),
                        SizedBox(height: 16),
                        Text('No payments yet', style: AppTheme.fredokaMedium),
                      ],
                    ),
                  ),
                );
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final payment = Map<String, dynamic>.from(
                      provider.payments[index],
                    );
                    final date = DateTime.tryParse(
                      payment['payment_date']?.toString() ?? '',
                    );
                    final amount = (payment['amount'] is num)
                        ? (payment['amount'] as num).toDouble()
                        : 0.0;
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      child: ListTile(
                        leading:
                            const Icon(Icons.receipt_long, color: AppColors.primary),
                        title: Text(payment['description'] ?? 'Payment'),
                        subtitle: Text(
                          date != null
                              ? DateFormatters.formatDateTime(date)
                              : 'N/A',
                        ),
                        trailing: Text(
                          NumberFormatters.formatCurrency(
                            amount,
                            payment['currency']?.toString() ?? 'EGP',
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: provider.payments.length,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
