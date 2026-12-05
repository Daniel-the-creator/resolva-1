import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../controllers/dashboard_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/order.dart';
import 'receipt_dialog.dart';

/// Opens a real-time Live Order Tracker modal for any Social Media Boosting order.
/// Automatically polls live follower/delivery counts every 10 seconds, animates
/// live growth (1, 2, 3...), visualizes batch progress (10s, 20s, 30s, 50s, or
/// all at once), and opens the shareable PNG/PDF receipt.
Future<void> showLiveOrderTrackerDialog(
  BuildContext context, {
  required String orderId,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => _LiveOrderTrackerDialog(orderId: orderId),
  );
}

class _LiveOrderTrackerDialog extends StatefulWidget {
  final String orderId;

  const _LiveOrderTrackerDialog({required this.orderId});

  @override
  State<_LiveOrderTrackerDialog> createState() =>
      _LiveOrderTrackerDialogState();
}

class _LiveOrderTrackerDialogState extends State<_LiveOrderTrackerDialog> {
  late final DashboardController _dashCtrl;
  Timer? _autoTimer;
  bool _autoRefresh = true;
  bool _isSyncing = false;
  String _actionMessage = '';

  static final _numFmt = NumberFormat('#,##0', 'en_NG');
  static final _timeFmt = DateFormat('hh:mm:ss a');

  @override
  void initState() {
    super.initState();
    _dashCtrl = Get.find<DashboardController>();
    // Trigger an immediate live sync on open
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncNow(silent: true));
    _startTimer();
  }

  void _startTimer() {
    _autoTimer?.cancel();
    _autoTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!_autoRefresh || !mounted) return;
      final ord = _currentOrder;
      if (ord == null ||
          ord.fulfilmentStatus == OrderFulfilmentStatus.completed ||
          ord.fulfilmentStatus == OrderFulfilmentStatus.cancelled) {
        _autoTimer?.cancel();
        return;
      }
      _syncNow(silent: true);
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    super.dispose();
  }

  Order? get _currentOrder =>
      _dashCtrl.orders.firstWhereOrNull((o) => o.id == widget.orderId);

  Future<void> _syncNow({bool silent = false}) async {
    final ord = _currentOrder;
    if (ord == null || _isSyncing) return;
    if (mounted) {
      setState(() {
        _isSyncing = true;
        if (!silent) _actionMessage = '';
      });
    }
    try {
      await _dashCtrl.refreshSocialOrderReceipt(ord, notifyOnChange: true);
      if (mounted && !silent) {
        setState(() => _actionMessage = 'Live count updated.');
      }
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Obx(() {
          final order = _currentOrder;
          if (order == null) {
            return Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Order not found.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                ],
              ),
            );
          }

          final delivered = order.effectiveDeliveredCount;
          final remains = order.effectiveRemains;
          final pct = order.effectivePercentage;
          final isCompleted =
              order.fulfilmentStatus == OrderFulfilmentStatus.completed;
          final isCancelled =
              order.fulfilmentStatus == OrderFulfilmentStatus.cancelled;
          final isActive = !isCompleted && !isCancelled;

          final statusColor = isCompleted
              ? AppColors.emeraldGreen
              : (isCancelled ? AppColors.error : AppColors.royalBlue);
          final statusText = isCompleted
              ? 'Completed'
              : (isCancelled
                  ? 'Cancelled'
                  : (order.fulfilmentStatus == OrderFulfilmentStatus.pending
                      ? 'Starting'
                      : 'Delivering Live'));

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isCompleted
                            ? Icons.verified_rounded
                            : Icons.track_changes_rounded,
                        color: statusColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Live Order Tracker',
                            style: GoogleFonts.montserrat(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryNavy,
                            ),
                          ),
                          Text(
                            '${order.id} • ${order.productName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.montserrat(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Live status & Auto-refresh bar
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: statusColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            statusText,
                            style: GoogleFonts.montserrat(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: statusColor,
                            ),
                          ),
                          if (order.lastSyncedAt != null) ...[
                            const SizedBox(width: 8),
                            Text(
                              '• Synced ${_timeFmt.format(order.lastSyncedAt!)}',
                              style: GoogleFonts.montserrat(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (isActive)
                        InkWell(
                          onTap: () {
                            setState(() => _autoRefresh = !_autoRefresh);
                            if (_autoRefresh) _startTimer();
                          },
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _autoRefresh
                                      ? Icons.sync_rounded
                                      : Icons.sync_disabled_rounded,
                                  size: 13,
                                  color: _autoRefresh
                                      ? AppColors.emeraldGreen
                                      : AppColors.textMuted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _autoRefresh ? 'Auto: ON' : 'Auto: OFF',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: _autoRefresh
                                        ? AppColors.emeraldGreen
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Hero Live Growth Counter + Progress Bar
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primaryNavy, AppColors.royalBlue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'LIVE DELIVERED COUNT',
                        style: GoogleFonts.montserrat(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white.withValues(alpha: 0.78),
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TweenAnimationBuilder<int>(
                        tween: IntTween(begin: 0, end: delivered),
                        duration: const Duration(milliseconds: 650),
                        builder: (context, value, _) {
                          return Text(
                            '${_numFmt.format(value)} / ${_numFmt.format(order.quantity)}',
                            style: GoogleFonts.montserrat(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              color: AppColors.white,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: (pct / 100.0).clamp(0.0, 1.0),
                          minHeight: 10,
                          backgroundColor:
                              AppColors.white.withValues(alpha: 0.2),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isCompleted
                                ? AppColors.emeraldGreen
                                : AppColors.accentGold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            order.deliveryModeLabel,
                            style: GoogleFonts.montserrat(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white.withValues(alpha: 0.85),
                            ),
                          ),
                          Text(
                            '$pct% Complete',
                            style: GoogleFonts.montserrat(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.emeraldGreen,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 4 Live Metric Cards
                Row(
                  children: [
                    Expanded(
                      child: _statBox(
                        'Start Count',
                        _numFmt.format(order.startCount ?? 0),
                        AppColors.primaryNavy,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _statBox(
                        'Delivered',
                        _numFmt.format(delivered),
                        AppColors.emeraldGreen,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _statBox(
                        'Remaining',
                        _numFmt.format(remains),
                        AppColors.royalBlue,
                      ),
                    ),
                  ],
                ),

                // Batch-by-Batch Progress Breakdown
                if (order.isBatchDelivery && order.batchSize != null) ...[
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Batch Delivery Breakdown',
                        style: GoogleFonts.montserrat(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryNavy,
                        ),
                      ),
                      Text(
                        '${order.completedBatches} of ${order.totalBatches} completed',
                        style: GoogleFonts.montserrat(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.emeraldGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildBatchGrid(order, delivered),
                ],

                // Progress Timeline
                const SizedBox(height: 18),
                Text(
                  'Delivery Stages',
                  style: GoogleFonts.montserrat(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryNavy,
                  ),
                ),
                const SizedBox(height: 10),
                _stageRow(
                  'Order Started & Wallet Debited',
                  'Paid ₦${_numFmt.format(order.amount)} from wallet only after order started.',
                  done: true,
                ),
                _stageRow(
                  'Delivering to Target',
                  order.targetUrl ?? 'Processing target',
                  done: delivered > 0 || isCompleted,
                  active: isActive && delivered == 0,
                ),
                _stageRow(
                  'Order Completed & Email Sent',
                  isCompleted
                      ? 'All ${_numFmt.format(order.quantity)} units delivered.'
                      : 'Email alert sent automatically at milestones & completion.',
                  done: isCompleted,
                  isLast: true,
                ),

                if (_actionMessage.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    _actionMessage,
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.emeraldGreen,
                    ),
                  ),
                ],

                const SizedBox(height: 18),

                // Bottom Action Buttons
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _isSyncing ? null : () => _syncNow(),
                      icon: _isSyncing
                          ? const SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : const Icon(Icons.refresh_rounded, size: 17),
                      label: Text(_isSyncing ? 'Refreshing...' : 'Refresh Now'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.royalBlue,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        showResolvaOrderReceipt(
                          context,
                          order,
                          onTrackLive: () => showLiveOrderTrackerDialog(
                            context,
                            orderId: order.id,
                          ),
                        );
                      },
                      icon: const Icon(Icons.receipt_long_rounded, size: 16),
                      label: const Text('Receipt (Image / PDF)'),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    if (order.canRefill)
                      OutlinedButton.icon(
                        onPressed: () async {
                          final msg =
                              await _dashCtrl.requestSocialOrderRefill(order);
                          if (!mounted) return;
                          setState(() => _actionMessage = msg);
                        },
                        icon: const Icon(Icons.autorenew_rounded, size: 16),
                        label: const Text('Refill'),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    if (order.canCancel && isActive)
                      OutlinedButton.icon(
                        onPressed: () async {
                          final res =
                              await _dashCtrl.cancelSocialOrder(order);
                          if (!mounted) return;
                          setState(() => _actionMessage = res.message);
                        },
                        icon: const Icon(Icons.cancel_outlined, size: 16),
                        label: const Text('Cancel & Refund'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _statBox(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.montserrat(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.montserrat(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBatchGrid(Order order, int totalDelivered) {
    final batchSize = order.batchSize!;
    final totalBatches = order.totalBatches;
    final visibleBatches = totalBatches > 12 ? 12 : totalBatches;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(visibleBatches, (idx) {
            final batchStart = idx * batchSize;
            final batchTarget =
                ((idx + 1) * batchSize).clamp(0, order.quantity) - batchStart;
            final batchDelivered =
                (totalDelivered - batchStart).clamp(0, batchTarget);
            final done = batchDelivered >= batchTarget;
            final running = !done && batchDelivered > 0;
            final color = done
                ? AppColors.emeraldGreen
                : (running ? AppColors.royalBlue : AppColors.textMuted);

            return Container(
              width: 112,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: done || running ? 0.09 : 0.04),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: color.withValues(alpha: done || running ? 0.35 : 0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Batch ${idx + 1}',
                        style: GoogleFonts.montserrat(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryNavy,
                        ),
                      ),
                      Icon(
                        done
                            ? Icons.check_circle_rounded
                            : (running
                                ? Icons.bolt_rounded
                                : Icons.schedule_rounded),
                        size: 13,
                        color: color,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$batchDelivered / $batchTarget',
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: batchTarget > 0
                          ? (batchDelivered / batchTarget).clamp(0.0, 1.0)
                          : 0,
                      minHeight: 4,
                      backgroundColor: AppColors.border,
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
        if (totalBatches > 12) ...[
          const SizedBox(height: 6),
          Text(
            '+ ${totalBatches - 12} more batches (${_numFmt.format(batchSize)} per batch)',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ],
    );
  }

  Widget _stageRow(
    String title,
    String subtitle, {
    bool done = false,
    bool active = false,
    bool isLast = false,
  }) {
    final color = done
        ? AppColors.emeraldGreen
        : (active ? AppColors.royalBlue : AppColors.textMuted);
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            done
                ? Icons.check_circle_rounded
                : (active
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded),
            size: 18,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.montserrat(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryNavy,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.montserrat(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
