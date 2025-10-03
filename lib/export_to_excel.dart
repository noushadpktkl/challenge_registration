import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/material.dart';

import 'challenge_model.dart';

Future<void> exportChallengeToExcel(List<Challenge> challenges, BuildContext context) async {
  try {
    // Create a new Excel document
    final excel = Excel.createExcel();
    final Sheet sheet = excel['Challenges'];

    // // Define column headers with style
    // final headerStyle = CellStyle(
    //   backgroundColorHex: '#5B9BD5',
    //   fontColorHex: '#FFFFFF',
    //   bold: true,
    //   horizontalAlign: HorizontalAlign.Center,
    //   verticalAlign: VerticalAlign.Center,
    //   borders: Border(
    //     bottom: BorderSide(borderStyle: BorderStyle.thin),
    //     top: BorderSide(borderStyle: BorderStyle.thin),
    //     left: BorderSide(borderStyle: BorderStyle.thin),
    //     right: BorderSide(borderStyle: BorderStyle.thin),
    //   ),
    // );
    //
    // // Data cell style with borders
    // final dataCellStyle = CellStyle(
    //   horizontalAlign: HorizontalAlign.Left,
    //   borders: Border(
    //     bottom: BorderSide(borderStyle: BorderStyle.thin),
    //     top: BorderSide(borderStyle: BorderStyle.thin),
    //     left: BorderSide(borderStyle: BorderStyle.thin),
    //     right: BorderSide(borderStyle: BorderStyle.thin),
    //   ),
    // );
    //
    // // Number cell style (right-aligned)
    // final numberCellStyle = CellStyle(
    //   horizontalAlign: HorizontalAlign.Right,
    //   borders: Border(
    //     bottom: BorderSide(borderStyle: BorderStyle.thin),
    //     top: BorderSide(borderStyle: BorderStyle.thin),
    //     left: BorderSide(borderStyle: BorderStyle.thin),
    //     right: BorderSide(borderStyle: BorderStyle.thin),
    //   ),
    // );

    // Add headers
    final headers = ['NAME', 'PHONE', 'PLACE', 'TYPE', 'KG', 'RICE', 'MASALA'];
    for (int i = 0; i < headers.length; i++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0)).value = headers[i];
      // sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0)).cellStyle = headerStyle;
    }

    // Add data
    for (int i = 0; i < challenges.length; i++) {
      final challenge = challenges[i];

      // Text cells (left-aligned)
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: i + 1))
        ..value = challenge.name;
        // ..cellStyle = dataCellStyle;

      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: i + 1))
        ..value = challenge.number;
        // ..cellStyle = dataCellStyle;

      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: i + 1))
        ..value = challenge.place;
        // ..cellStyle = dataCellStyle;

      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: i + 1))
        ..value = challenge.type;
        // ..cellStyle = dataCellStyle;

      // Numeric cells (right-aligned)
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: i + 1))
        ..value = challenge.kg;
        // ..cellStyle = numberCellStyle;

      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: i + 1))
        ..value = challenge.rice;
        // ..cellStyle = numberCellStyle;

      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: i + 1))
        ..value = challenge.masala;
        // ..cellStyle = numberCellStyle;
    }

    // Set column widths
    sheet.setColWidth(0, 25);
    sheet.setColWidth(1, 15);
    sheet.setColWidth(2, 20);
    sheet.setColWidth(3, 15);
    sheet.setColWidth(4, 10);
    sheet.setColWidth(5, 10);
    sheet.setColWidth(6, 10);

    // Save the Excel file
    final fileBytes = excel.save();

    if (fileBytes != null) {
      // Get directory for saving file (use temporary directory instead)
      final directory = await getTemporaryDirectory();
      final filePath = '${directory.path}/challenges_export_${DateTime.now().millisecondsSinceEpoch}.xlsx';

      // Write to file
      final file = File(filePath);
      await file.writeAsBytes(fileBytes);

      // Share file (no storage permission needed for this approach)
      await Share.shareXFiles([XFile(filePath)], text: 'Challenges Export');

      // Show success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Export successful!'))
        );
      }
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: ${e.toString()}'))
      );
    }
  }
}

// UI Implementation for export button
class ExportButton extends StatelessWidget {
  final List<Challenge> challenges;

  const ExportButton({Key? key, required this.challenges}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () => exportChallengeToExcel(challenges, context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.download),
          SizedBox(width: 8),
          Text('Export to Excel'),
        ],
      ),
    );
  }
}