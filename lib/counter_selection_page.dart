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
                // Show info dialog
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
        body: Consumer<MainProvider>(
          builder: (context, val, child) {
            return Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  Expanded(
                    flex: 5,
                    child: Consumer<MainProvider>(
                      builder: (context, provider, _) {
                        // Generate counter cards dynamically based on countersCount
                        List<Widget> counterCards = List.generate(
                          provider.countersCount,
                              (index) {
                            // Assign colors in a repeatable pattern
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
                                index + 1, // Counter numbers start from 1
                                colors[index % colors.length], // Cycle through colors
                                provider
                            );
                          },
                        );

                        return GridView.count(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.3,
                          children: counterCards,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Total card (full width)
                  Expanded(
                    flex: 2,
                    child: _buildTotalCard(context, val),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCounterCard(BuildContext context, int counterNumber, Color color, MainProvider mainPro) {
    double chickenTotal = mainPro.getEachTypeCostByCounter(counterNumber, "Chicken");
    String chickenCount = (chickenTotal / double.parse(mainPro.challengeAmount)).toStringAsFixed(0);

    double beefTotal = mainPro.getEachTypeCostByCounter(counterNumber, "Beef");
    String beefCount = (beefTotal / double.parse(mainPro.challengeAmount)).toStringAsFixed(0);

    double totalCost = chickenTotal + beefTotal;
    String totalCount = (totalCost / double.parse(mainPro.challengeAmount)).toStringAsFixed(0);

    return _buildCard(
      context,
      counterNumber,
      "Counter $counterNumber",
      color,
      chickenCount,
      chickenTotal,
      beefCount,
      beefTotal,
      totalCount,
      totalCost,
      mainPro,
      isTotal: false,
    );
  }

  Widget _buildTotalCard(BuildContext context, MainProvider mainPro) {
    double chickenTotal = mainPro.getTotalEachTypeCost("Chicken");
    String chickenCount = (chickenTotal / double.parse(mainPro.challengeAmount)).toStringAsFixed(0);

    double beefTotal = mainPro.getTotalEachTypeCost("Beef");
    String beefCount = (beefTotal / double.parse(mainPro.challengeAmount)).toStringAsFixed(0);

    double totalCost = chickenTotal + beefTotal;
    String totalCount = (totalCost / double.parse(mainPro.challengeAmount)).toStringAsFixed(0);

    return _buildCard(
      context,
      mainPro.countersCount + 1, // Dynamic total card identifier
      "TOTAL SUMMARY",
      Colors.red.shade800,
      chickenCount,
      chickenTotal,
      beefCount,
      beefTotal,
      totalCount,
      totalCost,
      mainPro,
      isTotal: true,
    );
  }

  Widget _buildCard(
      BuildContext context,
      int counterNumber,
      String title,
      Color color,
      String chickenCount,
      double chickenTotal,
      String beefCount,
      double beefTotal,
      String totalCount,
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
            child: isTotal ? _buildTotalCardContent(title, chickenCount, chickenTotal, beefCount, beefTotal, totalCount, totalCost)
                : _buildCounterCardContent(title, chickenCount, chickenTotal, beefCount, beefTotal, totalCount, totalCost),
          ),
        ),
      ),
    );
  }

  Widget _buildCounterCardContent(
      String title,
      String chickenCount,
      double chickenTotal,
      String beefCount,
      double beefTotal,
      String totalCount,
      double totalCost,
      ) {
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
        ),
        const SizedBox(height: 6),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildCompactInfoRow(Icons.restaurant, "Chicken", chickenCount, chickenTotal),
              _buildCompactInfoRow(Icons.lunch_dining, "Beef", beefCount, beefTotal),
              const Divider(color: Colors.white30, thickness: 0.5, height: 2),
              _buildCompactInfoRow(Icons.calculate, "Total", totalCount, totalCost, isBold: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTotalCardContent(
      String title,
      String chickenCount,
      double chickenTotal,
      String beefCount,
      double beefTotal,
      String totalCount,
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
                    "$totalCount portions",
                    style: const TextStyle(
                      color: Colors.amber,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const SizedBox(width: 28), // Alignment with icon above
                  Text(
                    "\u20B9${totalCost.toStringAsFixed(0)}",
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
              _buildDetailedTotalRow(Icons.restaurant, "Chicken", chickenCount, chickenTotal),
              const SizedBox(height: 8),
              _buildDetailedTotalRow(Icons.lunch_dining, "Beef", beefCount, beefTotal),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCompactInfoRow(IconData icon, String label, String count, double amount, {bool isBold = false}) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 14),
        const SizedBox(width: 2),
        Expanded(
          child: Text(
            "$label:",
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        Text(
          "$count (\u20B9${amount.toStringAsFixed(0)})",
          style: TextStyle(
            color: Colors.white,
            fontSize: isBold ? 13 : 12,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailedTotalRow(IconData icon, String label, String count, double amount) {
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
                "$count portions",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "\u20B9${amount.toStringAsFixed(0)}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}