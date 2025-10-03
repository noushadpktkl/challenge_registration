import 'package:flutter/material.dart';
import 'package:payasa_challenge/main_provider.dart';
import 'package:provider/provider.dart';
import 'challengers_list_page.dart';

class CounterSelectionPage extends StatelessWidget {
  const CounterSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Theme.of(context).primaryColor,
          title: const Text(
            "SELECTED 7'S BIRIYANI FEST",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 20,
            ),
          ),
          centerTitle: true,
          elevation: 2,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(15),
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.info_outline, color: Colors.white),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("About Event"),
                    content: const Text("Information about the 7's Biriyani Fest challenge."),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Close"),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        body: SafeArea( // Wrap with SafeArea to prevent system UI overlap
          child: Consumer<MainProvider>(
            builder: (context, val, child) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView( // Add scrolling capability
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: constraints.maxHeight),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min, // Important for preventing overflow
                          children: [
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.0),
                              child: Text(
                                "Select Counter",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            // Counter cards (5 counters in a 3x2 grid)
                            SizedBox(
                              height: constraints.maxHeight * 0.6, // Fixed height for counter grid
                              child: Consumer<MainProvider>(
                                builder: (context, provider, _) {
                                  List<Widget> counterCards = List.generate(
                                    provider.countersCount,
                                        (index) {
                                      final colors = [
                                        Colors.blue.shade700,
                                        Colors.green.shade700,
                                        Colors.orange.shade700,
                                        Colors.purple.shade700,
                                        Colors.teal.shade700,
                                        Colors.indigo.shade700,
                                        Colors.pink.shade700,
                                      ];

                                      return _buildCounterCard(
                                          context,
                                          index + 1,
                                          colors[index % colors.length],
                                          provider
                                      );
                                    },
                                  );

                                  return GridView.count(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 12,
                                    childAspectRatio: 1.3,
                                    physics: const NeverScrollableScrollPhysics(), // Disable grid scrolling
                                    children: counterCards,
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Total card (full width)
                            SizedBox(
                              height: constraints.maxHeight * 0.3, // Fixed height for total card
                              child: _buildTotalCard(context, val),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCounterCard(BuildContext context, int counterNumber, Color color, MainProvider mainPro) {
    Map<String, double> totals = mainPro.getEachTypeCostByCounter(counterNumber);
    double? chickenTotal = totals['totalChickenCost'];
    double? chickenCount = totals['totalChickenKg'];
    double? chickenMasalaCount = totals['totalChickenMasala'];
    double chickenBiriyaniTotal = chickenCount! * double.parse(mainPro.challengeAmount);
    double chickenMasalaTotal = chickenMasalaCount! * double.parse(mainPro.challengeMasalaAmount);

    double? beefTotal = totals['totalBeefCost'];
    double? beefCount = totals['totalBeefKg'];
    double? beefMasalaCount = totals['totalBeefMasala'];
    double beefBiriyaniTotal = beefCount! * double.parse(mainPro.challengeAmount);
    double beefMasalaTotal = beefMasalaCount! * double.parse(mainPro.challengeMasalaAmount);

    double? riceCount = totals['totalRice'];
    double? riceAmount = riceCount! * double.parse(mainPro.challengeRiceAmount);


    return _buildCard(
      context, counterNumber, "Counter $counterNumber", color, chickenCount.toString(),
      chickenMasalaCount.toString(), chickenMasalaTotal, chickenBiriyaniTotal, beefCount.toString(),
      beefMasalaCount.toString(), beefMasalaTotal, beefBiriyaniTotal, riceCount.toString(),
      riceAmount, chickenTotal!+beefTotal!, mainPro, isTotal: false,
    );
  }

  Widget _buildTotalCard(BuildContext context,MainProvider mainPro) {
    Map<String, double> totals = mainPro.getTotalEachTypeCost();
    double? chickenTotal = totals['totalChickenCost'];
    double? chickenCount = totals['totalChickenKg'];
    double? chickenMasalaCount = totals['totalChickenMasala'];
    double chickenBiriyaniTotal = chickenCount! * double.parse(mainPro.challengeAmount);
    double chickenMasalaTotal = chickenMasalaCount! * double.parse(mainPro.challengeMasalaAmount);

    double? beefTotal = totals['totalBeefCost'];
    double? beefCount = totals['totalBeefKg'];
    double? beefMasalaCount = totals['totalBeefMasala'];
    double beefBiriyaniTotal = beefCount! * double.parse(mainPro.challengeAmount);
    double beefMasalaTotal = beefMasalaCount! * double.parse(mainPro.challengeMasalaAmount);

    double? riceCount = totals['totalRice'];
    double? riceAmount = riceCount! * double.parse(mainPro.challengeRiceAmount);


    return _buildCard(
      context, mainPro.countersCount + 1, "TOTAL SUMMARY", Colors.red.shade800,
      chickenCount.toString(), chickenMasalaCount.toString(), chickenMasalaTotal,
      chickenBiriyaniTotal, beefCount.toString(), beefMasalaCount.toString(), beefMasalaTotal,
      beefBiriyaniTotal, riceCount.toString(), riceAmount, chickenTotal!+beefTotal!, mainPro,
      isTotal: true,
    );
  }

  Widget _buildCard(
      BuildContext context,
      int counterNumber,
      String title,
      Color color,
      String chickenCount,
      String chickenMasalaCount,
      double chickenMasalaTotal,
      double chickenTotal,
      String beefCount,
      String beefMasalaCount,
      double beefMasalaTotal,
      double beefTotal,
      String riceCount,
      double riceCost,
      double totalCost,
      MainProvider mainPro, {
        bool isTotal = false,
      }) {
    return GestureDetector(
      onTap: () {
        mainPro.filterChallengers(counterNumber,isTotal);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ChallengersListPage(
              counter: counterNumber,
              content: title,
            ),
          ),
        );
      },
      child: Card(
        elevation: isTotal ? 8 : 4,  // Higher elevation for total
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: isTotal ? const BorderSide(color: Colors.amber, width: 2) : BorderSide.none, // Gold border for total
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isTotal
                  ? [Colors.red.shade800, Colors.deepPurple.shade900] // Special gradient for total
                  : [color.withOpacity(0.8), color],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(isTotal ? 16.0 : 10.0),
            child: isTotal ? _buildTotalCardContent(title, chickenCount, chickenMasalaCount, beefCount,
                beefMasalaCount,riceCount, totalCost)
                : _buildCounterCardContent(title, chickenCount,chickenMasalaCount,
                chickenMasalaTotal, chickenTotal, beefCount,beefMasalaCount,beefMasalaTotal,
                beefTotal, riceCount, riceCost, totalCost),
          ),
        ),
      ),
    );
  }



  Widget _buildCounterCardContent(
      String title,
      String chickenCount,
      String chickenMasalaCount,
      double chickenMasalaTotal,
      double chickenTotal,
      String beefCount,
      String beefMasalaCount,
      double beefMasalaTotal,
      double beefTotal,
      String riceCount,
      double riceCost,
      double totalCost,
      ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildCompactInfoRow(Icons.restaurant, "Chicken", chickenCount, chickenTotal),
                    _buildCompactInfoRow(Icons.dining_outlined, "Masala", chickenMasalaCount, chickenMasalaTotal),
                    _buildCompactInfoRow(Icons.lunch_dining, "Beef", beefCount, beefTotal),
                    _buildCompactInfoRow(Icons.dining_outlined, "Masala", beefMasalaCount, beefMasalaTotal),
                    _buildCompactInfoRow(Icons.rice_bowl_outlined, "Rice", riceCount, riceCost),
                    const Divider(color: Colors.white30, thickness: 0.5, height: 2),
                    _buildCompactTotalInfoRow(Icons.calculate, "Total", totalCost, isBold: true),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

// Modify the previous helper methods to reduce font sizes slightly
  Widget _buildCompactInfoRow(IconData icon, String label, String count,
      double amount, {bool isBold = false}) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 12), // Reduced from 14
        const SizedBox(width: 2),
        Expanded(
          child: Text(
            "$label:",
            style: TextStyle(
              color: Colors.white,
              fontSize: 11, // Reduced from 12
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        Text(
          "$count (\u20B9${amount.toStringAsFixed(0)})",
          style: TextStyle(
            color: Colors.white,
            fontSize: 11, // Reduced from 12/13
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildCompactTotalInfoRow(IconData icon, String label,
      double amount, {bool isBold = false}) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 12), // Reduced from 14
        const SizedBox(width: 2),
        Expanded(
          child: Text(
            "$label:",
            style: TextStyle(
              color: Colors.white,
              fontSize: 11, // Reduced from 12
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        Text(
          "\u20B9${amount.toStringAsFixed(0)}",
          style: TextStyle(
            color: Colors.white,
            fontSize: 11, // Reduced from 12/13
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildTotalCardContent(
      String title,
      String chickenCount,
      String chickenMasalaCount,
      String beefCount,
      String beefMasalaCount,
      String riceCount,
      double totalCost,
      ) {
    return Row(
      children: [
        // Left side with title and total
        Expanded(
          flex: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Row(
                children: [
                  Icon(Icons.summarize, color: Colors.amber, size: 20),
                  SizedBox(width: 8),
                  Text(
                    "GRAND TOTAL:",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const SizedBox(width: 28), // Alignment with icon above
                  Text(
                    "\u20B9${totalCost.toString()}",
                    style: const TextStyle(
                      color: Colors.amber,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Right side with details
        Expanded(
          flex: 3,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailedTotalRow(Icons.restaurant, "Chicken", chickenCount, chickenMasalaCount),
              const SizedBox(height: 8),
              _buildDetailedTotalRow(Icons.lunch_dining, "Beef", beefCount, beefMasalaCount),
              const SizedBox(height: 8),
              _buildDetailedRiceTotalRow(Icons.rice_bowl_outlined, "Rice", riceCount),
            ],
          ),
        ),
      ],
    );
  }


  Widget _buildDetailedTotalRow(IconData icon, String label, String count, String masalaCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white70, size: 14),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Biriyani - $count",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "Masala - $masalaCount",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailedRiceTotalRow(IconData icon, String label, String count) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white70, size: 14),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 18.0),
          child: Text(
            count,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}