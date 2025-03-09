import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'challenge_model.dart';
import 'challengers_list_page.dart';
import 'functions.dart';

class ReceiptPage extends StatelessWidget {
  final Challenge challenge;
  final String content;
  final GlobalKey _receiptKey = GlobalKey();

  ReceiptPage({super.key, required this.challenge,required this.content});

  Future<void> _shareReceiptAsImage() async {
    try {
      RenderRepaintBoundary boundary = _receiptKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      final tempDir = await getTemporaryDirectory();
      final file = await File('${tempDir.path}/receipt.png').create();
      await file.writeAsBytes(pngBytes);

      await Share.shareXFiles([XFile(file.path)], text: 'Here is your Payasa Challenge receipt');
    } catch (e) {
      print("Error capturing or sharing image: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('dd/MM/yy').format(challenge.addedDateTime);

    return PopScope(
      canPop: false,  // Set to false to handle back navigation manually
      onPopInvoked: (didPop) {
        if (!didPop) {
          callRemoveUntil( ChallengersListPage(counter: challenge.counter, content: content,), context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Receipt',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24,
              color: Colors.black87,
            ),
          ),
          backgroundColor: Colors.yellow[700],
          centerTitle: true,
        ),
        body: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.yellow[200]!, Colors.yellow[100]!],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Positioned.fill(
              child: Opacity(
                opacity: 0.1,
                child: Image.asset(
                  "assets/challenge_logo.jpeg",
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Column(
              children: [
                RepaintBoundary(
                  key: _receiptKey,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 50.0, left: 16, right: 16, bottom: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.teal, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.5),
                            spreadRadius: 5,
                            blurRadius: 7,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      width: double.infinity,
                      height: 450,
                      child: Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              gradient: LinearGradient(
                                colors: [Colors.yellow[200]!, Colors.yellow[100]!],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: Opacity(
                              opacity: 0.1,
                              child: Image.asset(
                                "assets/challenge_logo.jpeg",
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const SizedBox(height: 5,),
                                Text(
                                  'SELECTED 7S CHEENIBAZAR BIRIYANI FEST',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.teal[700],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                Text(
                                  'VAZHAKKAD 2025 MARCH',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.teal[600],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 20),
                                _buildReceiptDetail('Name:', challenge.name),
                                _buildReceiptDetail('Phone:', challenge.number),
                                _buildReceiptDetail('Kg:', '${challenge.kg} kg'),
                                _buildReceiptDetail('Place:', challenge.place),
                                _buildReceiptDetail('Biriyani:', challenge.type),
                                _buildReceiptDetail(
                                  'Total Cost:',
                                  '₹${challenge.totalCost}',
                                  isImportant: true,
                                ),
                                _buildReceiptDetail('Registered on:', formattedDate),
                                _buildReceiptDetail('Counter:', "${challenge.counter}"),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    await _shareReceiptAsImage();
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  icon: Icon(Icons.share),
                  label: Text('Share Receipt & Go Back'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.teal,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    textStyle: TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiptDetail(String label, String value, {bool isImportant = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: isImportant ? FontWeight.bold : FontWeight.normal,
              color: isImportant ? Colors.blueAccent : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}