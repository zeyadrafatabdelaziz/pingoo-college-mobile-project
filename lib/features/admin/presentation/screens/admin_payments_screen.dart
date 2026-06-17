import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../providers/admin_provider.dart';

/// Admin Payments Screen - Manage all payments
class AdminPaymentsScreen extends StatefulWidget {
  const AdminPaymentsScreen({super.key});

  @override
  State<AdminPaymentsScreen> createState() => _AdminPaymentsScreenState();
}

class _AdminPaymentsScreenState extends State<AdminPaymentsScreen> {
  String _selectedStatus = 'all';

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<AdminProvider>().loadPayments());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payments'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (status) {
              setState(() => _selectedStatus = status);
              if (status == 'all') {
                context.read<AdminProvider>().loadPayments();
              } else {
                context.read<AdminProvider>().loadPayments(status: status);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('All Payments')),
              const PopupMenuItem(value: 'paid', child: Text('Paid')),
              const PopupMenuItem(value: 'pending', child: Text('Pending')),
              const PopupMenuItem(value: 'cancelled', child: Text('Cancelled')),
              const PopupMenuItem(value: 'refunded', child: Text('Refunded')),
            ],
          ),
        ],
      ),
      body: Consumer<AdminProvider>(
        builder: (context, admin, _) {
          if (admin.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (admin.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(
                    admin.error!,
                    style: const TextStyle(color: AppColors.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<AdminProvider>().loadPayments(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (admin.payments.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.payment,
                      size: 64, color: AppColors.onSurfaceVariant),
                  SizedBox(height: 16),
                  Text('No payments yet'),
                ],
              ),
            );
          }

          final filteredPayments = _selectedStatus == 'all'
              ? admin.payments
              : admin.payments.where((payment) {
                  return payment['status']?.toString() == _selectedStatus;
                }).toList();

          return RefreshIndicator(
            onRefresh: () => context.read<AdminProvider>().loadPayments(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredPayments.length,
              itemBuilder: (context, index) {
                final payment = Map<String, dynamic>.from(
                  filteredPayments[index] as Map,
                );
                return _PaymentTile(
                  payment: payment,
                  onUpdate: (status) => _updatePaymentStatus(payment, status),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _updatePaymentStatus(
      Map<String, dynamic> payment, String newStatus) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Payment Status'),
        content: Text('Change payment status to ${newStatus.toUpperCase()}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Update'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await context.read<AdminProvider>().updatePaymentStatus(
            payment['id'],
            newStatus,
          );
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment status updated to $newStatus')),
        );
      }
    }
  }
}

class _PaymentTile extends StatelessWidget {
  final Map<String, dynamic> payment;
  final Function(String) onUpdate;

  const _PaymentTile({
    required this.payment,
    required this.onUpdate,
  });

  String get _status => payment['status']?.toString() ?? 'pending';
  double get _amount => payment['amount'] is int
      ? (payment['amount'] as int).toDouble()
      : (payment['amount'] as double? ?? 0.0);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  NumberFormatters.formatCurrency(_amount),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
                _StatusChip(
                  status: _status,
                  onUpdate: onUpdate,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              payment['description']?.toString() ?? 'Payment',
              style: const TextStyle(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              payment['payment_date'] != null
                  ? DateFormatters.formatDateTime(
                      DateTime.parse(payment['payment_date']),
                    )
                  : 'N/A',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  final Function(String) onUpdate;

  const _StatusChip({
    required this.status,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      child: Chip(
        label: Text(status.toUpperCase()),
        backgroundColor: _getColor().withOpacity(0.1),
        labelStyle: TextStyle(
          color: _getColor(),
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
      onSelected: (newStatus) {
        if (newStatus != status) {
          onUpdate(newStatus);
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(value: 'paid', child: Text('Mark as Paid')),
        const PopupMenuItem(value: 'pending', child: Text('Mark as Pending')),
        const PopupMenuItem(
            value: 'cancelled', child: Text('Mark as Cancelled')),
        const PopupMenuItem(value: 'refunded', child: Text('Mark as Refunded')),
      ],
    );
  }

  Color _getColor() {
    switch (status.toLowerCase()) {
      case 'paid':
        return AppColors.moodHappy;
      case 'pending':
        return AppColors.primary;
      case 'cancelled':
        return AppColors.error;
      case 'refunded':
        return AppColors.onSurfaceVariant;
      default:
        return AppColors.onSurfaceVariant;
    }
  }
}
