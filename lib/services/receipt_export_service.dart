import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import '../core/config/app_config.dart';
import '../data/models/order.dart';
import 'receipt_export_stub.dart'
    if (dart.library.js_interop) 'receipt_export_web.dart' as platform_export;

/// Clean, provider-agnostic data payload for rendering and exporting a RESOLVA receipt.
class ReceiptData {
  final String receiptId;
  final String title;
  final String subtitle;
  final String statusLabel;
  final bool isCredit;
  final bool isSuccess;
  final double amount;
  final DateTime date;
  final String customerName;
  final String customerEmail;
  final List<({String label, String value})> rows;
  final List<String> pins;

  const ReceiptData({
    required this.receiptId,
    required this.title,
    required this.subtitle,
    required this.statusLabel,
    required this.amount,
    required this.date,
    required this.customerName,
    required this.customerEmail,
    required this.rows,
    this.isCredit = false,
    this.isSuccess = true,
    this.pins = const [],
  });

  factory ReceiptData.fromOrder(
    Order order, {
    required String customerName,
    required String customerEmail,
  }) {
    final isExam = order.category.contains('Exam');
    final dateFmt = DateFormat('MMM dd, yyyy • hh:mm a');
    final numFmt = NumberFormat('#,##0', 'en_NG');

    final statusText = switch (order.fulfilmentStatus) {
      OrderFulfilmentStatus.completed => 'COMPLETED',
      OrderFulfilmentStatus.processing => 'IN PROGRESS',
      OrderFulfilmentStatus.pending => 'PENDING',
      OrderFulfilmentStatus.cancelled => 'CANCELLED',
    };

    final rows = <({String label, String value})>[
      (label: 'Order ID', value: order.id),
      (label: 'Date & Time', value: dateFmt.format(order.date)),
      (label: 'Category', value: isExam ? 'Exam E-Pins' : 'Social Media Boosting'),
      (label: 'Service', value: order.productName),
      if (order.platform != null && order.platform!.isNotEmpty)
        (
          label: 'Platform',
          value: order.platform![0].toUpperCase() + order.platform!.substring(1),
        ),
      if (order.targetUrl != null && order.targetUrl!.isNotEmpty)
        (label: 'Target', value: order.targetUrl!),
      (label: 'Quantity', value: numFmt.format(order.quantity)),
      if (!isExam) (label: 'Delivery Style', value: order.deliveryModeLabel),
      if (!isExam && order.startCount != null)
        (label: 'Start Count', value: numFmt.format(order.startCount!)),
      if (!isExam)
        (
          label: 'Delivered',
          value:
              '${numFmt.format(order.effectiveDeliveredCount)} / ${numFmt.format(order.quantity)} (${order.effectivePercentage}%)',
        ),
      if (!isExam)
        (label: 'Remaining', value: numFmt.format(order.effectiveRemains)),
      if (!isExam && order.isBatchDelivery)
        (
          label: 'Batch Progress',
          value: 'Batch ${order.completedBatches} of ${order.totalBatches}',
        ),
      (label: 'Payment Method', value: 'RESOLVA Wallet'),
      (label: 'Status', value: statusText),
    ];

    return ReceiptData(
      receiptId: order.id,
      title: isExam ? 'Exam E-Pin Receipt' : 'Order Receipt',
      subtitle: isExam ? 'Official Result Checker' : 'Social Media Boosting',
      statusLabel: statusText,
      amount: order.amount,
      date: order.date,
      customerName: customerName.isNotEmpty ? customerName : 'Customer',
      customerEmail: customerEmail.isNotEmpty ? customerEmail : order.recipientEmail,
      rows: rows,
      isCredit: false,
      isSuccess: order.fulfilmentStatus != OrderFulfilmentStatus.cancelled,
      pins: order.pins ?? const [],
    );
  }

  factory ReceiptData.fromTransaction(
    Transaction tx, {
    required String customerName,
    required String customerEmail,
  }) {
    final lower = tx.description.toLowerCase();
    final isCredit = lower.contains('top-up') ||
        lower.contains('credit') ||
        lower.contains('refund') ||
        lower.contains('funded');
    final dateFmt = DateFormat('MMM dd, yyyy • hh:mm a');
    final statusText = tx.status.name.toUpperCase();

    return ReceiptData(
      receiptId: tx.reference,
      title: isCredit ? 'Wallet Credit Receipt' : 'Payment Receipt',
      subtitle: isCredit ? 'Wallet Top-Up / Refund' : 'RESOLVA Service Payment',
      statusLabel: statusText,
      amount: tx.amount,
      date: tx.date,
      customerName: customerName.isNotEmpty ? customerName : 'Customer',
      customerEmail: customerEmail,
      isCredit: isCredit,
      isSuccess: tx.status == TransactionStatus.successful,
      rows: [
        (label: 'Reference', value: tx.reference),
        (label: 'Date & Time', value: dateFmt.format(tx.date)),
        (label: 'Description', value: tx.description),
        (label: 'Type', value: isCredit ? 'Credit (+)' : 'Debit (-)'),
        (label: 'Payment Method', value: tx.paymentMethod),
        (label: 'Status', value: statusText),
      ],
    );
  }
}

/// Captures branded RESOLVA receipts as HD PNG images and crisp vector PDFs,
/// and shares or downloads them seamlessly.
class ReceiptExportService {
  ReceiptExportService._();

  /// Captures a Flutter widget wrapped in [RepaintBoundary] to high-res PNG bytes.
  static Future<Uint8List?> capturePng(
    GlobalKey boundaryKey, {
    double pixelRatio = 3.0,
  }) async {
    try {
      final ctx = boundaryKey.currentContext;
      if (ctx == null) return null;
      final boundary =
          ctx.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  /// Shares (or downloads) a PNG receipt image.
  static Future<String> shareOrDownloadPng(
    GlobalKey boundaryKey,
    ReceiptData data, {
    bool forceDownload = false,
  }) async {
    final pngBytes = await capturePng(boundaryKey);
    if (pngBytes == null) return 'failed';
    final safeId = data.receiptId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final fileName = 'RESOLVA-Receipt-$safeId.png';
    if (forceDownload) {
      final ok = await platform_export.downloadFileBytes(
        bytes: pngBytes,
        fileName: fileName,
        mimeType: 'image/png',
      );
      return ok ? 'downloaded' : 'failed';
    }
    return platform_export.shareOrDownloadFileBytes(
      bytes: pngBytes,
      fileName: fileName,
      mimeType: 'image/png',
      title: 'RESOLVA Receipt — ${data.receiptId}',
      text: 'RESOLVA ${data.title} (${data.receiptId})',
    );
  }

  /// Shares (or downloads) a standards-compliant vector PDF receipt.
  static Future<String> shareOrDownloadPdf(
    ReceiptData data, {
    bool forceDownload = false,
  }) async {
    final pdfBytes = buildReceiptPdf(data);
    final safeId = data.receiptId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final fileName = 'RESOLVA-Receipt-$safeId.pdf';
    if (forceDownload) {
      final ok = await platform_export.downloadFileBytes(
        bytes: pdfBytes,
        fileName: fileName,
        mimeType: 'application/pdf',
      );
      return ok ? 'downloaded' : 'failed';
    }
    return platform_export.shareOrDownloadFileBytes(
      bytes: pdfBytes,
      fileName: fileName,
      mimeType: 'application/pdf',
      title: 'RESOLVA Receipt — ${data.receiptId}',
      text: 'RESOLVA ${data.title} (${data.receiptId})',
    );
  }

  /// Pure-Dart ISO 32000 PDF 1.4 generator — zero external dependencies,
  /// crisp vector text & layout at any zoom level.
  static Uint8List buildReceiptPdf(ReceiptData data) {
    final amtFmt = NumberFormat('#,##0.00', 'en_NG');
    final stampFmt = DateFormat('MMM dd, yyyy hh:mm a');

    // Page size: A4 (595 x 842 pt)
    const double pageW = 595;
    const double pageH = 842;
    const double margin = 48;
    const double contentW = pageW - margin * 2;

    final ops = StringBuffer();

    String pdfEscape(String s) {
      final ascii = s
          .replaceAll('₦', 'NGN ')
          .replaceAll('•', '-')
          .replaceAll('—', '-')
          .replaceAll('–', '-')
          .replaceAll('✓', 'OK')
          .replaceAll(RegExp(r'[^\x20-\x7E]'), '');
      return ascii
          .replaceAll('\\', '\\\\')
          .replaceAll('(', '\\(')
          .replaceAll(')', '\\)');
    }

    void fillRect(double x, double yTop, double w, double h, double r, double g, double b) {
      final yBottom = pageH - yTop - h;
      ops.writeln('${r.toStringAsFixed(3)} ${g.toStringAsFixed(3)} ${b.toStringAsFixed(3)} rg');
      ops.writeln('${x.toStringAsFixed(1)} ${yBottom.toStringAsFixed(1)} ${w.toStringAsFixed(1)} ${h.toStringAsFixed(1)} re f');
    }

    void drawLine(double x1, double yTop, double x2, double r, double g, double b, {double width = 0.7}) {
      final y = pageH - yTop;
      ops.writeln('${width.toStringAsFixed(2)} w');
      ops.writeln('${r.toStringAsFixed(3)} ${g.toStringAsFixed(3)} ${b.toStringAsFixed(3)} RG');
      ops.writeln('${x1.toStringAsFixed(1)} ${y.toStringAsFixed(1)} m ${x2.toStringAsFixed(1)} ${y.toStringAsFixed(1)} l S');
    }

    void drawText(
      String text,
      double x,
      double yTop, {
      double size = 10,
      bool bold = false,
      double r = 0.043,
      double g = 0.106,
      double b = 0.239,
    }) {
      final y = pageH - yTop;
      final font = bold ? 'F2' : 'F1';
      ops.writeln('BT');
      ops.writeln('/$font ${size.toStringAsFixed(1)} Tf');
      ops.writeln('${r.toStringAsFixed(3)} ${g.toStringAsFixed(3)} ${b.toStringAsFixed(3)} rg');
      ops.writeln('${x.toStringAsFixed(1)} ${y.toStringAsFixed(1)} Td');
      ops.writeln('(${pdfEscape(text)}) Tj');
      ops.writeln('ET');
    }

    void drawRightText(
      String text,
      double rightX,
      double yTop, {
      double size = 10,
      bool bold = false,
      double r = 0.043,
      double g = 0.106,
      double b = 0.239,
    }) {
      final escaped = pdfEscape(text);
      // Approximate Helvetica glyph width (~0.52 * fontSize per char)
      final estWidth = escaped.length * size * (bold ? 0.54 : 0.50);
      final x = (rightX - estWidth).clamp(margin + 130, rightX - 10);
      drawText(text, x, yTop, size: size, bold: bold, r: r, g: g, b: b);
    }

    // 1. Navy Brand Header Banner
    fillRect(0, 0, pageW, 118, 0.043, 0.106, 0.239);
    // Emerald accent stripe
    fillRect(0, 118, pageW, 5, 0.063, 0.725, 0.506);

    drawText('RESOLVA', margin, 52, size: 26, bold: true, r: 1, g: 1, b: 1);
    drawText(
      'Digital Services Platform  |  ${AppConfig.domain}',
      margin,
      74,
      size: 10,
      r: 0.78,
      g: 0.87,
      b: 0.99,
    );
    drawRightText(
      data.title.toUpperCase(),
      pageW - margin,
      54,
      size: 13,
      bold: true,
      r: 1,
      g: 1,
      b: 1,
    );
    drawRightText(
      data.subtitle,
      pageW - margin,
      74,
      size: 10,
      r: 0.78,
      g: 0.87,
      b: 0.99,
    );

    // 2. Amount Highlight Box
    double y = 148;
    fillRect(margin, y, contentW, 84, 0.945, 0.969, 0.996);
    drawLine(margin, y, pageW - margin, 0.82, 0.88, 0.96, width: 1.0);
    drawLine(margin, y + 84, pageW - margin, 0.82, 0.88, 0.96, width: 1.0);

    drawText(
      data.isCredit ? 'AMOUNT CREDITED' : 'TOTAL AMOUNT PAID',
      margin + 20,
      y + 26,
      size: 9.5,
      bold: true,
      r: 0.39,
      g: 0.45,
      b: 0.55,
    );
    final sign = data.isCredit ? '+' : '';
    drawText(
      '${sign}NGN ${amtFmt.format(data.amount)}',
      margin + 20,
      y + 60,
      size: 24,
      bold: true,
      r: data.isCredit ? 0.02 : 0.043,
      g: data.isCredit ? 0.55 : 0.106,
      b: data.isCredit ? 0.35 : 0.239,
    );

    // Status pill on right of amount box
    final pillR = data.isSuccess ? 0.063 : 0.86;
    final pillG = data.isSuccess ? 0.62 : 0.18;
    final pillB = data.isSuccess ? 0.42 : 0.18;
    fillRect(pageW - margin - 122, y + 26, 104, 28, pillR, pillG, pillB);
    drawText(
      data.statusLabel,
      pageW - margin - 110,
      y + 44,
      size: 9.5,
      bold: true,
      r: 1,
      g: 1,
      b: 1,
    );

    // 3. Customer Strip
    y += 108;
    drawText(
      'ISSUED TO',
      margin,
      y,
      size: 9,
      bold: true,
      r: 0.39,
      g: 0.45,
      b: 0.55,
    );
    y += 16;
    drawText(data.customerName, margin, y, size: 12, bold: true);
    drawRightText(
      data.customerEmail,
      pageW - margin,
      y,
      size: 10,
      r: 0.30,
      g: 0.36,
      b: 0.45,
    );
    y += 14;
    drawLine(margin, y, pageW - margin, 0.88, 0.91, 0.94, width: 1.0);

    // 4. Itemized Details Table
    y += 24;
    drawText(
      'TRANSACTION DETAILS',
      margin,
      y,
      size: 9.5,
      bold: true,
      r: 0.145,
      g: 0.388,
      b: 0.922,
    );
    y += 12;

    for (int i = 0; i < data.rows.length; i++) {
      final row = data.rows[i];
      if (y > pageH - 130) break;

      if (i % 2 == 0) {
        fillRect(margin, y, contentW, 26, 0.976, 0.984, 0.992);
      }

      // Truncate overly long URLs cleanly so they fit nicely on one line
      String val = row.value;
      if (val.length > 54) {
        val = '${val.substring(0, 51)}...';
      }

      drawText(
        row.label,
        margin + 12,
        y + 17,
        size: 9.5,
        r: 0.39,
        g: 0.45,
        b: 0.55,
      );
      drawRightText(
        val,
        pageW - margin - 12,
        y + 17,
        size: 9.5,
        bold: true,
      );

      y += 26;
      drawLine(margin, y, pageW - margin, 0.92, 0.94, 0.96, width: 0.5);
    }

    // 5. Issued Exam E-PINs (if any)
    if (data.pins.isNotEmpty && y < pageH - 120) {
      y += 20;
      drawText(
        'ISSUED RESULT CHECKER PIN(S)',
        margin,
        y,
        size: 9.5,
        bold: true,
        r: 0.145,
        g: 0.388,
        b: 0.922,
      );
      y += 10;
      for (final pin in data.pins.take(6)) {
        if (y > pageH - 95) break;
        fillRect(margin, y, contentW, 24, 0.937, 0.965, 1.0);
        drawText(pin, margin + 12, y + 16, size: 10, bold: true);
        y += 28;
      }
    }

    // 6. Footer
    const double footerY = pageH - 64;
    drawLine(margin, footerY - 12, pageW - margin, 0.85, 0.88, 0.92, width: 0.8);
    drawText(
      'This is an official electronic receipt generated by RESOLVA.',
      margin,
      footerY + 4,
      size: 8.5,
      r: 0.45,
      g: 0.52,
      b: 0.61,
    );
    drawText(
      'Support: ${AppConfig.supportEmail}  |  Website: ${AppConfig.siteUrl}',
      margin,
      footerY + 18,
      size: 8.5,
      r: 0.45,
      g: 0.52,
      b: 0.61,
    );
    drawRightText(
      'Generated: ${stampFmt.format(DateTime.now())}',
      pageW - margin,
      footerY + 18,
      size: 8.5,
      r: 0.45,
      g: 0.52,
      b: 0.61,
    );

    // Assemble valid PDF 1.4 document with byte-accurate xref table
    final streamBytes = latin1.encode(ops.toString());
    final objects = <String>[
      '1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n',
      '2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n',
      '3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] '
          '/Resources << /Font << /F1 4 0 R /F2 5 0 R >> >> '
          '/Contents 6 0 R >>\nendobj\n',
      '4 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n',
      '5 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >>\nendobj\n',
      '6 0 obj\n<< /Length ${streamBytes.length} >>\nstream\n${ops.toString()}endstream\nendobj\n',
    ];

    final out = BytesBuilder();
    void writeStr(String s) => out.add(latin1.encode(s));

    writeStr('%PDF-1.4\n%\xE2\xE3\xCF\xD3\n');
    final offsets = <int>[0];
    for (final obj in objects) {
      offsets.add(out.length);
      writeStr(obj);
    }

    final xrefOffset = out.length;
    writeStr('xref\n0 ${objects.length + 1}\n');
    writeStr('0000000000 65535 f \n');
    for (int i = 1; i < offsets.length; i++) {
      writeStr('${offsets[i].toString().padLeft(10, '0')} 00000 n \n');
    }
    writeStr(
      'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
      'startxref\n$xrefOffset\n%%EOF\n',
    );

    return out.toBytes();
  }
}
