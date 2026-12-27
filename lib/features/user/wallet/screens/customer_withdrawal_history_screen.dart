import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:riderzz_app/features/user/wallet/data/models/customer_wallet_withdrawal_model.dart';
import 'package:riderzz_app/features/user/wallet/providers/customer_wallet_provider.dart';

class CustomerWithdrawalHistoryScreen extends StatefulWidget {
  const CustomerWithdrawalHistoryScreen({super.key});

  @override
  State<CustomerWithdrawalHistoryScreen> createState() =>
      _CustomerWithdrawalHistoryScreenState();
}

class _CustomerWithdrawalHistoryScreenState
    extends State<CustomerWithdrawalHistoryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  static const List<String> _statusTabs = [
    'PENDING',
    'PROCESSING',
    'SUCCESS',
    'FAILED',
  ];

  static const List<String> _tabLabels = [
    'Pending',
    'Processing',
    'Success',
    'Failed',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _statusTabs.length, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CustomerWalletProvider>().fetchWithdrawals(force: true);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatDateTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    try {
      final dt = DateTime.parse(raw).toLocal();
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      final day = dt.day.toString().padLeft(2, '0');
      final month = months[dt.month - 1];
      final year = dt.year;
      final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final minute = dt.minute.toString().padLeft(2, '0');
      final period = dt.hour >= 12 ? 'PM' : 'AM';
      return '$day $month $year, $hour12:$minute $period';
    } catch (_) {
      return raw;
    }
  }

  Color _statusBgColor(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return const Color(0xFFFEF3C7);
      case 'PROCESSING':
        return const Color(0xFFE0F2FE);
      case 'SUCCESS':
        return const Color(0xFFDCFCE7);
      case 'FAILED':
        return const Color(0xFFFEE2E2);
      default:
        return const Color(0xFFF1F5F9);
    }
  }

  Color _statusTextColor(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return const Color(0xFFB45309);
      case 'PROCESSING':
        return const Color(0xFF0369A1);
      case 'SUCCESS':
        return const Color(0xFF15803D);
      case 'FAILED':
        return const Color(0xFFB91C1C);
      default:
        return const Color(0xFF475569);
    }
  }

  void _showWithdrawalDetailsSheet(
    BuildContext context,
    CustomerWalletWithdrawalModel item,
  ) {
    final statusUpper = item.rawStatus.toUpperCase();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Withdrawal Details',
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF121214),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _statusBgColor(statusUpper),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        statusUpper,
                        style: GoogleFonts.outfit(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _statusTextColor(statusUpper),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      _detailRow('Amount', '₹${item.amount.toStringAsFixed(2)}', isBold: true),
                      const Divider(height: 20, color: Color(0xFFE2E8F0)),
                      _detailRow(
                        'Bank Name',
                        (item.bankName != null && item.bankName!.isNotEmpty)
                            ? item.bankName!
                            : '—',
                      ),
                      if (item.accountNumberLast4 != null &&
                          item.accountNumberLast4!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _detailRow('Account Number', '•••• ${item.accountNumberLast4}'),
                      ],
                      const SizedBox(height: 10),
                      _detailRow('Requested At', _formatDateTime(item.createdAt)),
                      if (item.processedAt != null && item.processedAt!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _detailRow('Processed At', _formatDateTime(item.processedAt)),
                      ],
                      if (item.payoutReference != null &&
                          item.payoutReference!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _detailRow('Payout Reference', item.payoutReference!),
                      ],
                      if (item.remarks != null && item.remarks!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _detailRow('Remarks', item.remarks!),
                      ],
                      if (item.failureReason != null &&
                          item.failureReason!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _detailRow(
                          'Failure Reason',
                          item.failureReason!,
                          valueColor: const Color(0xFFDC2626),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(sheetCtx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF121214),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      'Close',
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value, {bool isBold = false, Color? valueColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 12.5,
              color: const Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 6,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.outfit(
              fontSize: isBold ? 15 : 13,
              color: valueColor ?? const Color(0xFF0F172A),
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomerWalletProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF121214),
            size: 19,
          ),
        ),
        title: Text(
          'Withdrawal History',
          style: GoogleFonts.outfit(
            color: const Color(0xFF121214),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              isScrollable: false,
              dividerColor: Colors.transparent,
              labelColor: const Color(0xFFE31C2E),
              unselectedLabelColor: const Color(0xFF64748B),
              indicatorColor: const Color(0xFFE31C2E),
              indicatorWeight: 2.5,
              indicatorSize: TabBarIndicatorSize.label,
              labelStyle: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelStyle: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              tabs: _tabLabels.map((label) => Tab(text: label)).toList(),
            ),
          ),
        ),
      ),
      body: provider.isWithdrawalsLoading && provider.withdrawals.isEmpty
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE31C2E)),
              ),
            )
          : provider.withdrawalsError != null && provider.withdrawals.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline_rounded,
                            color: Color(0xFFE31C2E), size: 42),
                        const SizedBox(height: 12),
                        Text(
                          provider.withdrawalsError!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.outfit(
                            fontSize: 13.5,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () =>
                              provider.fetchWithdrawals(force: true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE31C2E),
                            foregroundColor: Colors.white,
                            shape: const StadiumBorder(),
                          ),
                          child: Text('Retry', style: GoogleFonts.outfit()),
                        ),
                      ],
                    ),
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: _statusTabs.map((status) {
                    final filtered = provider.withdrawals
                        .where((w) => w.rawStatus.toUpperCase() == status)
                        .toList();

                    if (filtered.isEmpty) {
                      return RefreshIndicator(
                        color: const Color(0xFFE31C2E),
                        onRefresh: () => provider.fetchWithdrawals(force: true),
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.24,
                            ),
                            Center(
                              child: Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                ),
                                child: const Icon(
                                  Icons.receipt_long_outlined,
                                  size: 30,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Center(
                              child: Text(
                                'No ${status[0]}${status.substring(1).toLowerCase()} Withdrawals',
                                style: GoogleFonts.outfit(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF121214),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      color: const Color(0xFFE31C2E),
                      onRefresh: () => provider.fetchWithdrawals(force: true),
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          final statusUpper = item.rawStatus.toUpperCase();
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '₹${item.amount.toStringAsFixed(2)}',
                                      style: GoogleFonts.outfit(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF121214),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _statusBgColor(statusUpper),
                                        borderRadius: BorderRadius.circular(100),
                                      ),
                                      child: Text(
                                        statusUpper,
                                        style: GoogleFonts.outfit(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: _statusTextColor(statusUpper),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.account_balance_outlined,
                                      size: 15,
                                      color: Color(0xFF64748B),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        (item.bankName != null &&
                                                item.bankName!.isNotEmpty)
                                            ? item.bankName!
                                            : 'Bank Account',
                                        style: GoogleFonts.outfit(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF334155),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Requested at ${_formatDateTime(item.createdAt)}',
                                        style: GoogleFonts.outfit(
                                          fontSize: 12,
                                          color: const Color(0xFF64748B),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    OutlinedButton(
                                      onPressed: () =>
                                          _showWithdrawalDetailsSheet(
                                        context,
                                        item,
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor:
                                            const Color(0xFF121214),
                                        side: const BorderSide(
                                          color: Color(0xFFE2E8F0),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 6,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        shape: const StadiumBorder(),
                                      ),
                                      child: Text(
                                        'View',
                                        style: GoogleFonts.outfit(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  }).toList(),
                ),
    );
  }
}
