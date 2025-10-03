import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_file/open_file.dart';
import 'package:intl/intl.dart';

import 'challenge_model.dart';
import 'challengers_list_page.dart';

class PDFGenerator {
  // This method generates a PDF with 3 receipts per row in A4 format
  static Future<File> generateReceiptsPDF(List<Challenge> challenges, String content) async {
    // Create a PDF document
    final pdf = pw.Document();

    // Load Malayalam font
    final malayalamFontData = await rootBundle.load('assets/fonts/Noto_Sans_Malayalam-Regular.ttf');
    final malayalamTtf = pw.Font.ttf(malayalamFontData);

    // Load default font (for English text)
    final defaultFontData = await rootBundle.load('assets/fonts/Roboto-Regular.ttf');
    final defaultTtf = pw.Font.ttf(defaultFontData);

    // Load assets
    final ByteData logoData = await rootBundle.load('assets/challenge_logo.jpeg');
    final Uint8List logoBytes = logoData.buffer.asUint8List();
    final ByteData headerData = await rootBundle.load('assets/header.jpg');
    final Uint8List headerBytes = headerData.buffer.asUint8List();

    // Number of receipts per row
    const int receiptsPerRow = 3;

    // Calculate number of rows needed
    final int totalRows = (challenges.length / receiptsPerRow).ceil();

    // Define rows per page (adjust as needed for A4)
    const int rowsPerPage = 6; // This can be adjusted based on receipt size

    // Process challenges in groups for pages
    for (var page = 0; page < (totalRows / rowsPerPage).ceil(); page++) {
      final pageRows = <pw.Widget>[];

      // For each row on this page
      for (var row = 0; row < rowsPerPage; row++) {
        final rowIndex = page * rowsPerPage + row;
        if (rowIndex >= totalRows) break;

        final rowItems = <pw.Widget>[];

        // For each receipt in this row
        for (var col = 0; col < receiptsPerRow; col++) {
          final challengeIndex = rowIndex * receiptsPerRow + col;
          if (challengeIndex >= challenges.length) break;

          final challenge = challenges[challengeIndex];
          final formattedDate = DateFormat('dd/MM/yy').format(challenge.addedDateTime);

          rowItems.add(
            pw.Expanded(
              child: pw.Container(
                margin: const pw.EdgeInsets.all(5),
                // padding: const pw.EdgeInsets.all(10),
                height: 100,
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.teal, width: 1),
                  borderRadius: pw.BorderRadius.circular(5),
                  color: PdfColors.amber200,
                  image: pw.DecorationImage(
                    image: pw.MemoryImage(
                      (await rootBundle.load('assets/receiptBg.jpg'))
                          .buffer
                          .asUint8List(),
                    ),
                    fit: pw.BoxFit.fill,
                  ),
                ),
                // decoration: pw.BoxDecoration(
                //   border: pw.Border.all(color: PdfColors.teal, width: 1),
                //   borderRadius: pw.BorderRadius.circular(5),
                //   color: PdfColors.amber200,
                // ),
                child: pw.Stack(
                  children: [
                    // Main Column
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.SizedBox(height: 44),
                        buildPdfField(challenge.name,  defaultTtf),
                        pw.SizedBox(height: 2.8),
                        buildPdfField( challenge.number,  defaultTtf),
                        pw.SizedBox(height: 3),
                        buildPdfField('${challenge.kg} kg',  defaultTtf),
                        pw.SizedBox(height: 2.5),
                        buildPdfField( challenge.place,  defaultTtf),
                        pw.SizedBox(height: 3.1),
                        buildPdfTypeField( challenge.type,challenge.rice.toString(),
                            challenge.masala.toString(), defaultTtf,  malayalamTtf),
                        pw.SizedBox(height: 3.8),
                        buildPdfField( '₹${challenge.totalCost}',  defaultTtf),
                      ],
                    ),

                    pw.Positioned(
                      bottom: 5, // Positions the text at the bottom
                      left: 0,   // Aligns to the left
                      right: 0,  // Ensures full-width centering
                      child: buildPdfField('                                         '
                          '$formattedDate'
                          '               ${challenge.counter}', defaultTtf),
                    ),

                    // // Positioned text at the bottom
                    // pw.Positioned(
                    //   bottom: 20, // Positions the container at the bottom
                    //   right: 10,  // Ensures full-width centering
                    //   child: pw.Container(
                    //     height: 26,
                    //     width: 26,
                    //     decoration: pw.BoxDecoration(
                    //       border: pw.Border.all(color: PdfColors.black, width: 1), // Border color and width
                    //       borderRadius: pw.BorderRadius.circular(22.5), // Circular shape
                    //     ),
                    //     alignment: pw.Alignment.center, // Centers the text
                    //     child: pw.Text(
                    //       '${challenge.serial}32', // Change the number as needed
                    //       style: pw.TextStyle(
                    //         fontSize: 11,
                    //         fontWeight: pw.FontWeight.bold,
                    //       ),
                    //     ),
                    //   ),
                    // ),
                    // Positioned text at the bottom
                    pw.Positioned(
                      bottom: 25, // Positions the container at the bottom
                      right: 15,  // Ensures full-width centering
                      child: pw.Text(
                        '${challenge.serial}', // Change the number as needed
                        style: pw.TextStyle(
                          fontSize: 11,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),


              ),
            ),
          );
        }

        // Add padding if we don't have enough items to fill the row
        while (rowItems.length < receiptsPerRow) {
          rowItems.add(pw.Expanded(child: pw.Container()));
        }

        // Add this row to the page
        pageRows.add(
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: rowItems,
          ),
        );
      }

      // Add a new page with all the rows
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Header(
                  level: 0,
                  child: pw.Text(
                    'CHEENIBAZAR PERUNNACHOR 2K25 - TOKENS',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      font: defaultTtf,
                    ),
                  ),
                ),
                pw.SizedBox(height: 20),
                ...pageRows,
              ],
            );
          },
        ),
      );
    }

    // Save the PDF to a temporary location
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/receipts_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(await pdf.save());

    return file;
  }

  // Helper method to build a field in the PDF
  static pw.Widget buildPdfField( String value,  pw.Font defaultTtf) {
    return  pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(width: 40),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 5,
                fontWeight: pw.FontWeight.bold,
                font: defaultTtf,
              ),
            ),
          ),
        ],
      );
  }
  // Helper method to build a field in the PDF
  static pw.Widget buildPdfTypeField( String value1,String value2,String value3,
      pw.Font defaultTtf,  pw.Font malayalamTtf) {
    return  pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(width: 40),
        pw.Expanded(
          child: pw.Text(
            value1,
            style: pw.TextStyle(
              fontSize: 5,
              fontWeight: pw.FontWeight.bold,
              font: defaultTtf,
            ),
          ),
        ),
        pw.SizedBox(width: 5),
        if(value2!="0.0")
        pw.Text(
          "Rice : ",
          style: pw.TextStyle(
            fontSize: 5,
            fontWeight: pw.FontWeight.bold,
            font: defaultTtf,
          ),
        ),
        if(value2!="0.0")
        pw.Expanded(
          child: pw.Text(
            value2,
            style: pw.TextStyle(
              fontSize: 5,
              fontWeight: pw.FontWeight.bold,
              font: defaultTtf,
            ),
          ),
        ),
        pw.SizedBox(width: 5),
        if(value3!="0.0")
        pw.Text(
          "മസാല : ",
          style: pw.TextStyle(
            fontSize: 5,
            fontWeight: pw.FontWeight.bold,
            font: malayalamTtf,
          ),
        ),
        if(value3!="0.0")
        pw.Expanded(
          child: pw.Text(
            value3,
            style: pw.TextStyle(
              fontSize: 5,
              fontWeight: pw.FontWeight.bold,
              font: defaultTtf,
            ),
          ),
        ),
      ],
    );
  }
}

// Extension to add PDF download functionality to the ChallengersListPage
extension PDFDownloadExtension on ChallengersListPage {
  Future<void> downloadReceiptsPDF(BuildContext context, List<Challenge> challenges, String content) async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 20),
                Text("Generating PDF..."),
              ],
            ),
          );
        },
      );

      // Generate the PDF in temp directory (no special permissions needed)
      final File pdfFile = await PDFGenerator.generateReceiptsPDF(challenges, content);

      // Hide loading dialog
      Navigator.of(context).pop();

      // Show options dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("PDF Generated Successfully"),
            content: const Text("What would you like to do with the PDF?"),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () {
                  OpenFile.open(pdfFile.path);
                  Navigator.of(context).pop();
                },
                style: TextButton.styleFrom(
                  foregroundColor: Colors.blue,
                ),
                child: const Text("Open"),
              ),
              TextButton(
                onPressed: () {
                  Share.shareXFiles(
                      [XFile(pdfFile.path)],
                      subject: 'Chinibazar Perunachoor 2K25 Receipts'
                  );
                  Navigator.of(context).pop();
                },
                style: TextButton.styleFrom(
                  foregroundColor: Colors.green,
                ),
                child: const Text("Share"),
              ),
            ],
          );
        },
      );

    } catch (e) {
      // Hide loading dialog if visible
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      // Show error dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("Error"),
            content: Text("Failed to generate PDF: $e"),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text("OK"),
              ),
            ],
          );
        },
      );
    }
  }
}