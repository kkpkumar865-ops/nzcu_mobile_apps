import 'dart:io';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:nzcu_user/models/ride_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class InvoiceHelper {
  static Future<File> generateInvoice(RideModel ride) async {
    final fontData = await rootBundle.load("assets/fonts/Poppins-Regular.ttf");
    final boldFontData = await rootBundle.load("assets/fonts/Poppins-Bold.ttf");
    final ttf = pw.Font.ttf(fontData);
    final boldTtf = pw.Font.ttf(boldFontData);

    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(base: ttf, bold: boldTtf),
    );

    final driverName = ride.driverId != null && ride.driverId!['name'] != null
        ? ride.driverId!['name'].toString()
        : "Driver Not Assigned";

    String formattedDate = "Unknown Date";
    if (ride.createdAt != null) {
      try {
        final date = DateTime.parse(ride.createdAt!).toLocal();
        formattedDate = DateFormat("dd/MM/yyyy hh:mm a").format(date);
      } catch (e) {
        // keep default
      }
    }

    final totalFare = ride.totalFare ?? 0.0;
    final isRental = ride.isRental;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // ── Header ──
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      "NZCU INVOICE",
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue900,
                      ),
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          "Date: $formattedDate",
                          style: pw.TextStyle(fontSize: 12),
                        ),
                        pw.Text(
                          "Ride ID: ${ride.id ?? 'N/A'}",
                          style: pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 30),

                // ── Ride Details ──
                pw.Text(
                  "Ride Details",
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Divider(),
                pw.SizedBox(height: 10),
                _buildPdfRow("Driver", driverName),
                _buildPdfRow("Vehicle Number", ride.vehicleNumber ?? "N/A"),
                _buildPdfRow("Order Type", ride.displayOrderType),
                _buildPdfRow("Payment Method", ride.paymentMethod ?? "N/A"),

                // Distance — only for non-rental rides
                if (!isRental)
                  _buildPdfRow(
                    "Distance",
                    "${ride.distance?.toStringAsFixed(2) ?? '0'} km",
                  ),

                // Rental-specific details
                if (isRental) ...[
                  _buildPdfRow(
                    "Booked Duration",
                    "${ride.bookedDurationHours ?? 0} hours",
                  ),
                  _buildPdfRow(
                    "Actual Duration",
                    "${ride.actualDurationMinutes ?? 0} minutes",
                  ),
                  _buildPdfRow(
                    "Distance Covered",
                    "${ride.totalDistanceKm?.toStringAsFixed(2) ?? '0'} km",
                  ),
                ],

                // Scheduled ride — show scheduled time
                if (ride.isScheduled && ride.scheduledStartTime != null)
                  _buildPdfRow(
                    "Scheduled Time",
                    _formatDateTime(ride.scheduledStartTime!),
                  ),

                pw.SizedBox(height: 20),

                // ── Locations ──
                pw.Text(
                  "Locations",
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 5),
                _buildPdfLocationRow(
                  "Pickup",
                  ride.startLocation?['address'] ?? "N/A",
                ),

                // Drop location — only for non-rental rides
                if (!isRental) ...[
                  pw.SizedBox(height: 5),
                  _buildPdfLocationRow(
                    "Drop",
                    ride.endLocation?['address'] ?? "N/A",
                  ),
                ],

                pw.SizedBox(height: 30),

                // ── Fare Breakdown ──
                pw.Text(
                  "Fare Breakdown",
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),
                _buildFareTable(ride, totalFare, isRental),

                pw.Spacer(),
                pw.Center(
                  child: pw.Text(
                    "Thank you for choosing NZCU!",
                    style: pw.TextStyle(
                      fontStyle: pw.FontStyle.italic,
                      color: PdfColors.grey700,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File("${output.path}/invoice_${ride.id}.pdf");
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  /// Builds the fare breakdown table based on ride type.
  static pw.Widget _buildFareTable(
    RideModel ride,
    double totalFare,
    bool isRental,
  ) {
    final rows = <pw.TableRow>[];

    // Header row
    rows.add(
      pw.TableRow(
        decoration: pw.BoxDecoration(color: PdfColors.grey100),
        children: [
          pw.Padding(
            padding: const pw.EdgeInsets.all(8),
            child: pw.Text(
              "Description",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.all(8),
            child: pw.Text(
              "Amount (INR)",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              textAlign: pw.TextAlign.right,
            ),
          ),
        ],
      ),
    );

    final apiTotalFare = totalFare;
    final pendingDue = ride.pendingDue ?? 0.0;
    final promoCodeDiscount = ride.promoCodeDiscount ?? 0.0;
    final waitingCharge = ride.waitingCharge ?? 0.0;

    final displayedTotalFare = apiTotalFare + pendingDue - promoCodeDiscount;
    final adjustedRideCharge = apiTotalFare - waitingCharge;

    if (isRental) {
      // Rental fare breakdown from rentalBillingDetails
      final billing = ride.rentalBillingDetails;
      final basePackageCost =
          (billing?['basePackageCost'] as num?)?.toDouble() ?? 0;
      final extraTimeCost =
          (billing?['extraTimeCost'] as num?)?.toDouble() ?? 0;
      final extraDistanceCost =
          (billing?['extraDistanceCost'] as num?)?.toDouble() ?? 0;

      rows.add(
        _buildPdfTableRow(
          "Base Package Cost",
          basePackageCost.toStringAsFixed(2),
        ),
      );

      if (extraTimeCost > 0) {
        final extraMins = billing?['extraTimeMinutes'] ?? 0;
        rows.add(
          _buildPdfTableRow(
            "Extra Time ($extraMins min)",
            extraTimeCost.toStringAsFixed(2),
          ),
        );
      }

      if (extraDistanceCost > 0) {
        final extraKm =
            (billing?['extraDistanceKm'] as num?)?.toStringAsFixed(2) ?? '0';
        rows.add(
          _buildPdfTableRow(
            "Extra Distance ($extraKm km)",
            extraDistanceCost.toStringAsFixed(2),
          ),
        );
      }
    } else {
      // Normal / Scheduled ride — single ride charge line
      rows.add(
        _buildPdfTableRow(
          "Ride Charge",
          adjustedRideCharge.toStringAsFixed(2),
        ),
      );
    }

    // Waiting charge — show only if > 0
    if (waitingCharge > 0) {
      rows.add(
        _buildPdfTableRow(
          "Waiting Charge (${ride.waitingTimeMinutes?.toStringAsFixed(0) ?? '0'} min)",
          waitingCharge.toStringAsFixed(2),
        ),
      );
    }

    // Promo Code Discount — show only if > 0
    if (promoCodeDiscount > 0) {
      rows.add(
        _buildPdfTableRow(
          "Promo Code Discount",
          "-${promoCodeDiscount.toStringAsFixed(2)}",
        ),
      );
    }

    // Pending Due — show only if > 0
    if (pendingDue > 0) {
      rows.add(
        _buildPdfTableRow(
          "Pending Due",
          pendingDue.toStringAsFixed(2),
        ),
      );
    }

    // Total row
    rows.add(
      pw.TableRow(
        children: [
          pw.Padding(
            padding: const pw.EdgeInsets.all(8),
            child: pw.Text(
              "Total Fare",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.all(8),
            child: pw.Text(
              displayedTotalFare.toStringAsFixed(2),
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              textAlign: pw.TextAlign.right,
            ),
          ),
        ],
      ),
    );

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      children: rows,
    );
  }

  /// Formats an ISO 8601 date-time string for display.
  static String _formatDateTime(String isoString) {
    try {
      final date = DateTime.parse(isoString).toLocal();
      return DateFormat("dd/MM/yyyy hh:mm a").format(date);
    } catch (_) {
      return isoString;
    }
  }

  static pw.Widget _buildPdfRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        children: [
          pw.Flexible(
            flex: 2,
            child: pw.Text(
              "$label:",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Flexible(flex: 3, child: pw.Text(value)),
        ],
      ),
    );
  }

  static pw.Widget _buildPdfLocationRow(String label, String address) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          "$label:",
          style: pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.grey700,
            fontSize: 10,
          ),
        ),
        pw.Text(address, style: const pw.TextStyle(fontSize: 11)),
      ],
    );
  }

  static pw.TableRow _buildPdfTableRow(String label, String amount) {
    return pw.TableRow(
      children: [
        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(label)),
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(amount, textAlign: pw.TextAlign.right),
        ),
      ],
    );
  }
}
