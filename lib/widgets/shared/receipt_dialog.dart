import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../controllers/dashboard_controller.dart';
import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/order.dart';
import '../../services/receipt_export_service.dart';

/// Opens a branded RESOLVA receipt dialog for any [Order], with one-tap
/// Share/Download as Image (PNG) and PDF.
Future<void> showResolvaOrderReceipt(
  BuildContext context,
  Order order, {
  VoidCallback? onTrackLive,
}) {
  final dash = Get.isRegistered<DashboardController>()
      ? Get.find<DashboardController>()
      : null;
  final data = ReceiptData.fromOrder(
    order,
    customerName: dash?.fullName.value ?? 'Customer',
    customerEmail: dash?.email.value ?? order.recipientEmail,
  );
  return showResolvaReceiptDialog(
    context,
    data: data,
    onTrackLive: onTrackLive,
  );
}

/// Opens a branded RESOLVA receipt dialog for any wallet [Transaction], with
/// one-tap Share/Download as Image (PNG) and PDF.
Future<void> showResolvaTransactionReceipt(
  BuildContext context,
  Transaction tx,
) {
  final dash = Get.isRegistered<DashboardController>()
      ? Get.find<DashboardController>()
      : null;
  final data = ReceiptData.fromTransaction(
    tx,
    customerName: dash?.fullName.value ?? 'Customer',
    customerEmail: dash?.email.value ?? '',
  );
  return showResolvaReceiptDialog(context, data: data);
}

/// Core branded receipt modal with HD PNG capture and vector PDF export.
Future<void> showResolvaReceiptDialog(
  BuildContext context, {
  required ReceiptData data,
  VoidCallback? onTrackLive,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => _ResolvaReceiptDialog(
      data: data,
      onTrackLive: onTrackLive,
    ),
  );
}

class _ResolvaReceiptDialog extends StatefulWidget {
  final ReceiptData data;
  final VoidCallback? onTrackLive;

  const _ResolvaReceiptDialog({
    required this.data,
    this.onTrackLive,
  });

  @override
  State<_ResolvaReceiptDialog> createState() => _ResolvaReceiptDialogState();
}

class _ResolvaReceiptDialogState extends State<_ResolvaReceiptDialog> {
  final GlobalKey _receiptBoundaryKey = GlobalKey();
  bool _exportingPng = false;
  bool _exportingPdf = false;
  String _feedback = '';

  static final _currencyFmt = NumberFormat('#,##0.##', 'en_NG');

  Future<void> _handlePngExport({bool forceDownload = false}) async {
    if (_exportingPng) return;
    setState(() {
      _exportingPng = true;
      _feedback = '';
    });
    // Ensure a fresh paint frame before capture
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final result = await ReceiptExportService.shareOrDownloadPng(
      _receiptBoundaryKey,
      widget.data,
      forceDownload: forceDownload,
    );
    if (!mounted) return;
    setState(() {
      _exportingPng = false;
      _feedback = switch (result) {
        'shared' => 'Receipt image shared.',
        'downloaded' => 'Receipt saved as PNG image.',
        'cancelled' => '',
        _ => 'Could not export image on this device.',
      };
    });
  }

  Future<void> _handlePdfExport({bool forceDownload = false}) async {
    if (_exportingPdf) return;
    setState(() {
      _exportingPdf = true;
      _feedback = '';
    });
    final result = await ReceiptExportService.shareOrDownloadPdf(
      widget.data,
      forceDownload: forceDownload,
    );
    if (!mounted) return;
    setState(() {
      _exportingPdf = false;
      _feedback = switch (result) {
        'shared' => 'Receipt PDF shared.',
        'downloaded' => 'Receipt saved as PDF.',
        'cancelled' => '',
        _ => 'Could not export PDF on this device.',
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final statusColor =
        data.isSuccess ? AppColors.emeraldGreen : AppColors.error;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Top modal bar (outside RepaintBoundary so Close X is not in exported image)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 12, 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.receipt_long_rounded,
                              size: 18,
                              color: AppColors.royalBlue,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Official Receipt',
                              style: GoogleFonts.montserrat(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryNavy,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded, size: 20),
                          tooltip: 'Close',
                        ),
                      ],
                    ),
                  ),

                  // ───── CAPTUREABLE BRANDED RECEIPT CARD ─────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: RepaintBoundary(
                      key: _receiptBoundaryKey,
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Navy Brand Header
                            Container(
                              padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                              decoration: const BoxDecoration(
                                gradient: AppColors.heroGradient,
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(17),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'RESOLVA',
                                        style: GoogleFonts.montserrat(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.white,
                                          letterSpacing: 1.6,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        data.subtitle,
                                        style: GoogleFonts.montserrat(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.white
                                              .withValues(alpha: 0.8),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusColor,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      data.statusLabel,
                                      style: GoogleFonts.montserrat(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.white,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Amount Summary Band
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 16,
                              ),
                              color: AppColors.background,
                              child: Column(
                                children: [
                                  Text(
                                    data.isCredit
                                        ? 'AMOUNT CREDITED'
                                        : 'TOTAL PAID',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textMuted,
                                      letterSpacing: 0.9,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${data.isCredit ? "+" : ""}₦${_currencyFmt.format(data.amount)}',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                      color: data.isCredit
                                          ? AppColors.emeraldGreen
                                          : AppColors.primaryNavy,
                                    ),
                                  ),
                                  if (data.customerName.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      data.customerEmail.isNotEmpty
                                          ? '${data.customerName} • ${data.customerEmail}'
                                          : data.customerName,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.montserrat(
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),

                            // Itemized Rows
                            Padding(
                              padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
                              child: Column(
                                children: [
                                  ...data.rows.map(
                                    (r) => Padding(
                                      padding: const EdgeInsets.only(bottom: 9),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            width: 118,
                                            child: Text(
                                              r.label,
                                              style: GoogleFonts.montserrat(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textMuted,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              r.value,
                                              textAlign: TextAlign.end,
                                              style: GoogleFonts.montserrat(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.primaryNavy,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (data.pins.isNotEmpty) ...[
                                    const Divider(height: 18),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'RESULT CHECKER PIN(S)',
                                        style: GoogleFonts.montserrat(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.royalBlue,
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    ...data.pins.map(
                                      (pin) => Container(
                                        width: double.infinity,
                                        margin: const EdgeInsets.only(bottom: 6),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.royalBlue
                                              .withValues(alpha: 0.06),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                            color: AppColors.royalBlue
                                                .withValues(alpha: 0.22),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: SelectableText(
                                                pin,
                                                style: GoogleFonts.montserrat(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.primaryNavy,
                                                ),
                                              ),
                                            ),
                                            InkWell(
                                              onTap: () {
                                                Clipboard.setData(
                                                  ClipboardData(text: pin),
                                                );
                                                setState(() {
                                                  _feedback = 'PIN copied.';
                                                });
                                              },
                                              child: const Padding(
                                                padding: EdgeInsets.all(4),
                                                child: Icon(
                                                  Icons.copy_rounded,
                                                  size: 15,
                                                  color: AppColors.royalBlue,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),

                            // Official Footer Stamp
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: const BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.vertical(
                                  bottom: Radius.circular(17),
                                ),
                              ),
                              child: Text(
                                'Verified electronic receipt • ${AppConfig.domain} • ${AppConfig.supportEmail}',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.montserrat(
                                  fontSize: 10,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Feedback banner
                  if (_feedback.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.emeraldGreen.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 15,
                              color: AppColors.emeraldGreen,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _feedback,
                              style: GoogleFonts.montserrat(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.emeraldGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // ───── SHARE / DOWNLOAD ACTIONS ─────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _exportingPng
                                    ? null
                                    : () => _handlePngExport(),
                                icon: _exportingPng
                                    ? const SizedBox(
                                        width: 15,
                                        height: 15,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.white,
                                        ),
                                      )
                                    : const Icon(Icons.image_rounded, size: 17),
                                label: const Text('Share Image'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.royalBlue,
                                  foregroundColor: AppColors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 13),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  textStyle: GoogleFonts.montserrat(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _exportingPdf
                                    ? null
                                    : () => _handlePdfExport(),
                                icon: _exportingPdf
                                    ? const SizedBox(
                                        width: 15,
                                        height: 15,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.white,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.picture_as_pdf_rounded,
                                        size: 17,
                                      ),
                                label: const Text('Share PDF'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryNavy,
                                  foregroundColor: AppColors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 13),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  textStyle: GoogleFonts.montserrat(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Clipboard.setData(
                                    ClipboardData(text: data.receiptId),
                                  );
                                  setState(() {
                                    _feedback = 'Reference ID copied.';
                                  });
                                },
                                icon: const Icon(Icons.copy_rounded, size: 15),
                                label: const Text('Copy ID'),
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 11),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  textStyle: GoogleFonts.montserrat(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            if (widget.onTrackLive != null) ...[
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    widget.onTrackLive!();
                                  },
                                  icon: const Icon(
                                    Icons.track_changes_rounded,
                                    size: 16,
                                    color: AppColors.emeraldGreen,
                                  ),
                                  label: const Text('Track Live'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.emeraldGreen,
                                    side: const BorderSide(
                                      color: AppColors.emeraldGreen,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 11,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    textStyle: GoogleFonts.montserrat(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
