import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models.dart';
import '../utils/formatters.dart';

Future<void> printTicket(Booking booking) async {
  final document = pw.Document();
  final primary = PdfColor.fromHex('#0284C7');
  final lightBlue = PdfColor.fromHex('#E0F2FE');
  final green = PdfColor.fromHex('#16A34A');

  document.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (context) {
        return pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColor.fromHex('#E5E7EB')),
            borderRadius: pw.BorderRadius.circular(16),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Container(
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  color: primary,
                  borderRadius: const pw.BorderRadius.only(
                    topLeft: pw.Radius.circular(16),
                    topRight: pw.Radius.circular(16),
                  ),
                ),
                child: pw.Column(
                  children: [
                    pw.Text(
                      'SkyTravel E-Ticket',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Tunjukkan e-ticket ini saat check-in',
                      style: const pw.TextStyle(color: PdfColors.white, fontSize: 11),
                    ),
                  ],
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(24),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Kode Booking',
                      style: pw.TextStyle(
                        color: PdfColor.fromHex('#6B7280'),
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      booking.bookingCode,
                      style: pw.TextStyle(
                        color: primary,
                        fontSize: 34,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    pw.SizedBox(height: 18),
                    pw.Container(
                      padding: const pw.EdgeInsets.all(16),
                      decoration: pw.BoxDecoration(
                        color: lightBlue,
                        borderRadius: pw.BorderRadius.circular(12),
                      ),
                      child: pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          _airportBlock(
                            code: booking.flight.departureAirport.code,
                            city: booking.flight.departureAirport.city,
                            time: AppFormatters.time(booking.flight.departureTime),
                            date: AppFormatters.shortDate(booking.flight.departureTime),
                          ),
                          pw.Column(
                            children: [
                              pw.Text(
                                AppFormatters.duration(booking.flight.durationMinutes),
                                style: const pw.TextStyle(fontSize: 11),
                              ),
                              pw.SizedBox(height: 8),
                              pw.Text('---  Flight  ---', style: pw.TextStyle(color: primary)),
                              pw.SizedBox(height: 8),
                              pw.Text('Langsung', style: const pw.TextStyle(fontSize: 10)),
                            ],
                          ),
                          _airportBlock(
                            code: booking.flight.arrivalAirport.code,
                            city: booking.flight.arrivalAirport.city,
                            time: AppFormatters.time(booking.flight.arrivalTime),
                            date: AppFormatters.shortDate(booking.flight.arrivalTime),
                            alignRight: true,
                          ),
                        ],
                      ),
                    ),
                    pw.SizedBox(height: 18),
                    pw.Text(
                      '${booking.flight.airline.name} • ${booking.flight.flightNumber} • ${booking.flight.seatClass.label}',
                      style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
                    ),
                    pw.SizedBox(height: 20),
                    pw.Text(
                      'Data Penumpang',
                      style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
                    ),
                    pw.SizedBox(height: 8),
                    pw.Table(
                      border: pw.TableBorder.all(color: PdfColor.fromHex('#E5E7EB')),
                      columnWidths: const {
                        0: pw.FixedColumnWidth(32),
                        1: pw.FlexColumnWidth(2),
                        2: pw.FlexColumnWidth(1),
                      },
                      children: [
                        pw.TableRow(
                          decoration: pw.BoxDecoration(color: PdfColor.fromHex('#F9FAFB')),
                          children: [
                            _cell('No', bold: true),
                            _cell('Nama', bold: true),
                            _cell('Kursi', bold: true),
                          ],
                        ),
                        for (var i = 0; i < booking.passengers.length; i++)
                          pw.TableRow(
                            children: [
                              _cell('${i + 1}'),
                              _cell(booking.passengers[i].fullName),
                              _cell(booking.passengers[i].seatNumber ?? '-'),
                            ],
                          ),
                      ],
                    ),
                    pw.SizedBox(height: 24),
                    pw.Divider(color: PdfColor.fromHex('#E5E7EB')),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text('Total Pembayaran', style: const pw.TextStyle(fontSize: 11)),
                            pw.Text(
                              AppFormatters.rupiah(booking.totalPrice),
                              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                            ),
                          ],
                        ),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(color: green, width: 2),
                            borderRadius: pw.BorderRadius.circular(999),
                          ),
                          child: pw.Text(
                            'LUNAS',
                            style: pw.TextStyle(color: green, fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ),
  );

  await Printing.layoutPdf(
    name: 'e-ticket-${booking.bookingCode}.pdf',
    onLayout: (_) => document.save(),
  );
}

pw.Widget _airportBlock({
  required String code,
  required String city,
  required String time,
  required String date,
  bool alignRight = false,
}) {
  return pw.Column(
    crossAxisAlignment:
        alignRight ? pw.CrossAxisAlignment.end : pw.CrossAxisAlignment.start,
    children: [
      pw.Text(time, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
      pw.Text(code, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
      pw.Text(city, style: const pw.TextStyle(fontSize: 10)),
      pw.Text(date, style: const pw.TextStyle(fontSize: 10)),
    ],
  );
}

pw.Widget _cell(String value, {bool bold = false}) {
  return pw.Padding(
    padding: const pw.EdgeInsets.all(8),
    child: pw.Text(
      value,
      style: pw.TextStyle(
        fontSize: 10,
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
      ),
    ),
  );
}
