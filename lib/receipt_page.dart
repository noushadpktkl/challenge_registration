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

      await Share.shareXFiles([XFile(file.path)], text: 'Here is your cheenibazar perunnachor receipt');
    } catch (e) {
      print("Error capturing or sharing image: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('dd/MM/yy').format(challenge.addedDateTime);
    var width = MediaQuery.of(context).size.width;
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
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.teal, width: 2),
                            borderRadius: BorderRadius.circular(5),
                            color: const Color(0xFFFFD800), // Bright yellow background
                          ),

                          child: Column(
                            children: [
                                          SizedBox(
                                            width: double.infinity,
                                            height: 60,
                                            child: Image.asset(
                                              "assets/header.jpg",
                                              fit: BoxFit.cover,
                                            ),
                                          ),

                              const SizedBox(height: 20),

                              buildFormField('പേര്‌', challenge.name,width),
                              buildFormField('ഫോൺ', challenge.number,width),
                              buildFormField('സ്ഥലം', challenge.place,width),
                              buildFormField('ബിരിയാണി', challenge.type,width),
                              buildFormField('കിലോ', '${challenge.kg} kg',width),
                              buildFormField('റൈസ്', '${challenge.rice}',width),
                              buildFormField('മസാല', '${challenge.masala}',width),
                              // buildFormField('Total cost', '₹${challenge.totalCost}',width),

                              // Bottom row with Total cost and serial
                              Row(
                                children: [
                                  const SizedBox(width: 15),
                                  Text(
                                    'Total cost          :    ₹${challenge.totalCost}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    'Serial  :  ${challenge.serial}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                ],
                              ),


                              // Bottom row with registration and counter
                               Row(
                                children: [
                                  const SizedBox(width: 15),
                                  Text(
                                    'Registered on   :    $formattedDate',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                   const Spacer(),
                                   Text(
                                     'Counter  :  ${challenge.counter}',
                                     style: const TextStyle(
                                       fontSize: 16,
                                       fontWeight: FontWeight.bold,
                                       color: Colors.black,
                                     ),
                                   ),
                                  const SizedBox(width: 15),
                                ],
                              ),
                            ],
                          ),
                        ),

                      ],
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    await _shareReceiptAsImage();
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  icon: const Icon(Icons.share),
                  label: const Text('Share Receipt & Go Back'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.teal,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  Widget buildFormField(String label, String value, double width) {

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 85,
            child: Text(
              label,
              style:  const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
          const Text(
            '    :',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              height: value.isEmpty ? 1 : null,
              color: value.isEmpty ? Colors.black54 : Colors.transparent,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ],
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