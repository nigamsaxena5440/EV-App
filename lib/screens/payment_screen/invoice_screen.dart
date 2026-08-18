import 'dart:io';

import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../../models/charging_models.dart';
import '../../services/charging_api_service.dart';
import '../main_navigation_screen.dart';


class InvoiceScreen extends StatefulWidget {
  final ChargingSession session;
  final ChargingApiService api;

  const InvoiceScreen({
    super.key,
    required this.session,
    required this.api,
  });

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  bool isGenerating = false;

  String _dateTime() {
    final date = widget.session.stoppedAtUtc ??
        widget.session.startedAtUtc ??
        DateTime.now();

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  String _duration() {
    final start = widget.session.startedAtUtc;
    final end = widget.session.stoppedAtUtc;

    if (start == null || end == null) {
      return '--';
    }

    final d = end.difference(start);

    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    }

    return '${minutes}m ${seconds}s';
  }

  Future<File> _generatePdf() async {
    final pdf = pw.Document();

    final session = widget.session;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'EV CHARGING INVOICE',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 20),

              pw.Text(
                session.stationName,
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),

              pw.SizedBox(height: 5),
              pw.Text('${session.connectorType} || ${session.powerKw}kW'),
              pw.SizedBox(height: 20),

              pw.Table(
                border: pw.TableBorder.all(
                  color: PdfColors.grey300,
                ),
                children: [
                  _pdfRow('Session ID', session.sessionId),

                  _pdfRow(
                    'Energy',
                    '${session.energyKwh.toStringAsFixed(2)} kWh',
                  ),

                  _pdfRow(
                    'Rate',
                    'Rs ${session.pricePerKwh.toStringAsFixed(2)}/kWh',
                  ),

                  _pdfRow(
                    'Power',
                    '${session.powerKw.toStringAsFixed(1)} kW',
                  ),

                  _pdfRow(
                    'Voltage',
                    '${session.voltage.toStringAsFixed(0)} V',
                  ),

                  _pdfRow(
                    'Current',
                    '${session.current.toStringAsFixed(0)} A',
                  ),

                  _pdfRow(
                    'Payment Status',
                    session.paymentStatus,
                  ),

                  _pdfRow(
                    'Payment Method',
                    session.paymentMethod.isEmpty
                        ? '--'
                        : session.paymentMethod,
                  ),

                  _pdfRow(
                    'Payment ID',
                    session.paymentId.isEmpty
                        ? '--'
                        : session.paymentId,
                  ),
                ],
              ),

              pw.SizedBox(height: 30),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Total Amount',
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),

                        pw.SizedBox(height: 5),

                        pw.Text(
                          'Rs ${session.amount.toStringAsFixed(2)}',
                          style: pw.TextStyle(
                            fontSize: 26,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),

                        pw.SizedBox(height: 15),

                        pw.Text('Payment Status: ${session.paymentStatus}'),

                      ]
                  ),
                  pw.SizedBox(height: 15),

                  pw.Text(_dateTime()),
                ]
              ),

              pw.Spacer(),

              pw.Center(
                child: pw.Text(
                  'Thank you for using our EV charging network.',
                  style: const pw.TextStyle(
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    final directory = await getTemporaryDirectory();

    final file = File(
      '${directory.path}/Invoice_${session.sessionId}.pdf',
    );

    final bytes = await pdf.save();

    await file.writeAsBytes(
      bytes,
      flush: true,
    );

    return file;
  }

  pw.TableRow _pdfRow(
      String title,
      String value,
      ) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(10),
          child: pw.Text(
            title,
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(10),
          child: pw.Text(value),
        ),
      ],
    );
  }

  Future<void> _saveInvoice() async {
    if (isGenerating) return;

    setState(() {
      isGenerating = true;
    });

    try {
      final file = await _generatePdf();

      final result = await OpenFilex.open(
        file.path,
        type: 'application/pdf',
      );

      debugPrint(
        'Open PDF result: ${result.type} - ${result.message}',
      );

      if (!mounted) return;

      if (result.type != ResultType.done) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'PDF created at:\n${file.path}',
            ),
          ),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('SAVE PDF ERROR: $e');
      debugPrint('$stackTrace');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'PDF error: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isGenerating = false;
        });
      }
    }
  }

  Future<void> _shareInvoice() async {
    if (isGenerating) return;

    setState(() {
      isGenerating = true;
    });

    try {
      final file = await _generatePdf();

      await Share.shareXFiles(
        [
          XFile(file.path),
        ],
        subject: 'EV Charging Invoice',
        text:
        'EV Charging Invoice - ${widget.session.sessionId}',
      );
    } catch (e, stackTrace) {
      debugPrint('SHARE PDF ERROR: $e');
      debugPrint('$stackTrace');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Share error: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isGenerating = false;
        });
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final session = widget.session;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        title: const Text(
          'Invoice',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        iconTheme: const IconThemeData(
          color: Colors.black,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _header(),

          const SizedBox(height: 16),

          _stationCard(),

          const SizedBox(height: 16),

          _detailsCard(session),

          const SizedBox(height: 16),

          _totalCard(session),

          const SizedBox(height: 18),

          _paymentCard(),

          const SizedBox(height: 24),

          if (isGenerating)
            const Center(
              child: CircularProgressIndicator(),
            )
          else ...[
            SizedBox(
              height: 54,
              child: FilledButton.icon(
                onPressed: isGenerating ? null : _saveInvoice,
                icon: const Icon(
                  Icons.picture_as_pdf_rounded,
                ),
                label: const Text(
                  'Save / Open Invoice PDF',
                ),
              ),
            ),

            const SizedBox(height: 12),

            const SizedBox(height: 12),

            SizedBox(
              height: 54,
              child: OutlinedButton.icon(
                onPressed: isGenerating ? null : _shareInvoice,
                icon: const Icon(
                  Icons.share_rounded,
                ),
                label: const Text(
                  'Share Invoice',
                ),
              ),
            ),
          ],

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton.icon(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MainNavigationScreen(
                      api: widget.api,
                      initialIndex: 2,
                    ),
                  ),
                      (route) => false,
                );
              },
              icon: const Icon(
                Icons.check_circle_outline_rounded,
              ),
              label: const Text(
                'Done',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _header() {
    return Column(
      children: [
        Container(
          height: 78,
          width: 78,
          decoration: const BoxDecoration(
            color: Color(0xFFE3F5EC),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.receipt_long_rounded,
            size: 42,
            color: Color(0xFF0B6B57),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Charging Invoice',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Session completed successfully',
          style: TextStyle(
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _stationCard() {
    return _card(
      child: Row(
        children: [
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF5F1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.ev_station_rounded,
              color: Color(0xFF0B6B57),
            ),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  'City Center EV Hub',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'CCS2 • 60 kW • Test Location',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailsCard(
      ChargingSession session,
      ) {
    return _card(
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const Text(
            'Session Details',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          _rowWidget(
            'Session ID',
            session.sessionId,
          ),
          _rowWidget(
            'Energy',
            '${session.energyKwh.toStringAsFixed(2)} kWh',
          ),
          _rowWidget(
            'Rate',
            '₹${session.pricePerKwh.toStringAsFixed(2)}/kWh',
          ),
          _rowWidget(
            'Power',
            '${session.powerKw.toStringAsFixed(1)} kW',
          ),
          _rowWidget(
            'Voltage',
            '${session.voltage.toStringAsFixed(0)} V',
          ),
          _rowWidget(
            'Current',
            '${session.current.toStringAsFixed(0)} A',
          ),
        ],
      ),
    );
  }

  Widget _totalCard(
      ChargingSession session,
      ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0B6B57),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              const Text(
                'Total Amount',
                style: TextStyle(
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                session.paymentStatus == 'PAID'
                    ? 'Payment completed'
                    : 'Payment pending',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Text(
            '₹${session.amount.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentCard() {
    final isPaid =
        widget.session.paymentStatus.toUpperCase() == 'PAID';

    return _card(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: isPaid
                      ? const Color(0xFFE3F5EC)
                      : const Color(0xFFFFF3E0),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPaid
                      ? Icons.check_rounded
                      : Icons.pending_rounded,
                  color: isPaid
                      ? const Color(0xFF0B6B57)
                      : Colors.orange,
                ),
              ),

              const SizedBox(width: 12),

              const Expanded(
                child: Text(
                  'Payment Status',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              Text(
                widget.session.paymentStatus.isEmpty
                    ? 'UNPAID'
                    : widget.session.paymentStatus,
                style: TextStyle(
                  color: isPaid
                      ? const Color(0xFF0B6B57)
                      : Colors.orange,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          if (widget.session.paymentMethod.isNotEmpty) ...[
            const SizedBox(height: 14),
            _rowWidget(
              'Payment Method',
              widget.session.paymentMethod,
            ),
          ],

          if (widget.session.paymentId.isNotEmpty) ...[
            const SizedBox(height: 2),
            _rowWidget(
              'Payment ID',
              widget.session.paymentId,
            ),
          ],
        ],
      ),
    );
  }

  Widget _rowWidget(
      String title,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            blurRadius: 10,
            offset: const Offset(0, 3),
            color: Colors.black.withOpacity(0.05),
          ),
        ],
      ),
      child: child,
    );
  }
}