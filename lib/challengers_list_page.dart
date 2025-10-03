import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Add this import for date formatting
import 'package:payasa_challenge/functions.dart';
import 'package:payasa_challenge/main_provider.dart';
import 'package:payasa_challenge/pdf_generator.dart';
import 'package:payasa_challenge/receipt_page.dart';
import 'package:provider/provider.dart';
import 'challenge_model.dart';
import 'challenge_register_page.dart';
import 'counter_selection_page.dart';
import 'export_to_excel.dart';

class ChallengersListPage extends StatelessWidget {
  final int counter;
  final String content;
  const ChallengersListPage({super.key,required this.counter,required this.content});

  @override
  Widget build(BuildContext context) {
    final challengeProvider = Provider.of<MainProvider>(context);
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    final totalAmount = challengeProvider.challengers.fold(
      0.0,
          (sum, item) => sum + item.totalCost,
    );

    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
      backgroundColor: Colors.yellow[700],
        centerTitle: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                content,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: Colors.black87,
                ),
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: Text(
                '₹${totalAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: Colors.black87,
                ),
              ),
            ),
            Row(
              children: [
                // Add PDF download button
                IconButton(
                  icon: const Icon(Icons.picture_as_pdf, color: Colors.black),
                  onPressed: () => downloadReceiptsPDF(
                      context,
                      challengeProvider.challengers,
                      content
                  ),
                ),
                // Original refresh button
                InkWell(
                  onTap: () => challengeProvider.fetchChallengers(),
                  child: const Icon(Icons.refresh, color: Colors.black),
                ),
              ],
            ),
          ],
        ),
        automaticallyImplyLeading: false,
      ),
        body: Stack(
          children: [
            Container(
              padding: const EdgeInsets.only(top: 10),
              alignment: Alignment.topCenter,
              height: height,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.yellow[200]!, Colors.yellow[100]!],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: width*0.46,
                    height: 100,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(topLeft: Radius.circular(5),bottomLeft: Radius.circular(5),),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.blue.withOpacity(0.7), Colors.blue],
                      ),
                    ),
                    child: Consumer<MainProvider>(
                      builder: (context4,val,child) {
                        Map<String, double> totals = val.getTotalsByType('Chicken');
                        // double cost = val.getFilterTotalEachTypeCost('Chicken');
                        // String count = (cost/double.parse(val.challengeAmount)).toString();
                        String count = totals['totalKg'].toString();
                        String riceCount = totals['totalRice'].toString();
                        String masalaCount = totals['totalMasala'].toString();
                        double? cost = totals['totalCost'];
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Chicken',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  count,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Rice',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  riceCount,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Masala',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  masalaCount,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '\u20B9$cost',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      }
                    ),
                  ),
                  Container(
                    width: width*0.46,
                    height: 100,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(topRight: Radius.circular(5),bottomRight: Radius.circular(5),),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.green.withOpacity(0.7), Colors.green],
                      ),
                    ),
                    child: Consumer<MainProvider>(
                      builder: (context4,val,child) {
                        // double cost = val.getFilterTotalEachTypeCost('Beef');
                        // String count = (cost/double.parse(val.challengeAmount)).toString();
                        Map<String, double> totals = val.getTotalsByType('Beef');
                        String count = totals['totalKg'].toString();
                        String riceCount = totals['totalRice'].toString();
                        String masalaCount = totals['totalMasala'].toString();
                        double? cost = totals['totalCost'];
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Beef',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  count,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Rice',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  riceCount,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Masala',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  masalaCount,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '\u20B9$cost',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      }
                    ),
                  ),
                ],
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
            Container(
              padding: const EdgeInsets.only(top: 110),
              // color: Colors.green,
              child:  challengeProvider.challengers.isEmpty
                  ? const Center(
                child: Text(
                  'No challengers yet',
                  style: TextStyle(fontSize: 20, color: Colors.black54),
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.only(bottom: 60),
                itemCount: challengeProvider.challengers.length,
                itemBuilder: (ctx, index) {
                  final challenge = challengeProvider.challengers[index];
                  // Format the date to "dd/MM/yy"
                  final formattedDate = DateFormat('dd/MM/yy hh:mm a').format(challenge.addedDateTime);
                  return InkWell(
                    onTap: (){
                      callNext(ReceiptPage(challenge: challenge, content: content), context);
                    },
                    onLongPress: (){
                      _changeStatus(context,challenge.number,challenge.name,challengeProvider,challenge);
                    },
                    child: Card(
                      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10,vertical: 10),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            color: Colors.white
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(

                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      challenge.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      challenge.place,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 18,
                                        color: Colors.indigoAccent,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      formattedDate,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),

                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${challenge.kg} Kg',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.blueAccent,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      '₹${challenge.totalCost}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.green,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      '${challenge.type} Biriyani',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.purple,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),

                                  ],
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [

                                Text(
                                  'Rice : ${challenge.rice}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.purple,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Masala : ${challenge.masala}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.purple,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            )




          ],
        ),
        floatingActionButton: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const SizedBox(),
            FloatingActionButton.extended(
              backgroundColor: Colors.yellow[700],
              icon: const Icon(Icons.add, color: Colors.black),
              label: const Text(
                'GO BACK',
                style: TextStyle(color: Colors.black),
              ),
              onPressed: () {
                callRemoveUntil(const CounterSelectionPage(), context);
              },
            ),
            const SizedBox(),
            if(content != "TOTAL SUMMARY")
            FloatingActionButton.extended(
              backgroundColor: Colors.yellow[700],
              icon: const Icon(Icons.add, color: Colors.black),
              label: const Text(
                'ADD FEST',
                style: TextStyle(color: Colors.black),
              ),
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (ctx) => RegisterChallengePage(counter: counter, content: content,),
                ));
              },
            ),
            const SizedBox(),
            FloatingActionButton.extended(
              backgroundColor: Colors.yellow[700],
              icon: const Icon(Icons.add, color: Colors.black),
              label: const Text(
                'EXCEL',
                style: TextStyle(color: Colors.black),
              ),
              onPressed: () {
                exportChallengeToExcel(challengeProvider.challengers, context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _changeStatus(BuildContext context, String number, String userName,
      MainProvider provider,Challenge challenge) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Row(
            children: [
              Icon(Icons.info, color: Colors.blueAccent, size: 28),
              SizedBox(width: 8),
              Text(
                'CHANGE STATUS',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Text(
                'MEMBER : $userName',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text(
                    'NUMBER : ',
                    style: TextStyle(fontSize: 16, color: Colors.black87),
                  ),
                  Text(
                    number,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'change challenger status',
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            ],
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'DELETE',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                provider.deleteChallenge(challenge);
                Navigator.of(context).pop();

              },
            ),
            TextButton(
              style: TextButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'DELIVERED',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              onPressed: () {

                provider.deliverChallenge(challenge);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }


}
