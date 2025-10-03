import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'challenge_model.dart';

class MainProvider extends ChangeNotifier {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  List<Challenge> _challengers = [];
  List<Challenge> _filterChallengers = [];

  List<Challenge> get challengers => _filterChallengers;

  void filterChallengers(int counter,bool isTotal){
    if(!isTotal){
      _filterChallengers = _challengers.where((item)=>item.counter==counter).toSet().toList();
      notifyListeners();
    }else{
      _filterChallengers = _challengers;
      notifyListeners();
    }
  }

  double getFilterTotalEachTypeCost(String type) {
    return _filterChallengers
        .where((challenger) => challenger.type == type)
        .fold(0.0, (sum, challenger) => sum + challenger.totalCost);
  }

  Map<String, double> getTotalsByType(String type) {
    double totalCost = 0.0;
    double totalKg = 0.0;
    double totalRice = 0.0;
    double totalMasala = 0.0;

    for (var challenger in _filterChallengers.where((c) => c.type == type)) {
      totalCost += challenger.totalCost;
      totalKg += challenger.kg;
      totalRice += challenger.rice;
      totalMasala += challenger.masala;
    }

    return {
      'totalCost': totalCost,
      'totalKg': totalKg,
      'totalRice': totalRice,
      'totalMasala': totalMasala,
    };
  }


  Future<void> fetchChallengers() async {
    final querySnapshot = await db.collection('fest_members')
        .where("status",isEqualTo: "Paid").get();
    _challengers = querySnapshot.docs
        .map((doc) => Challenge.fromMap(doc.data()))
        .toList();
    _filterChallengers = _challengers;
    notifyListeners();
  }
  String challengeAmount = "800";
  String challengeRiceAmount = "350";
  String challengeMasalaAmount = "450";
  int countersCount = 4;
  void fetchChallengeAmount() {
    db
        .collection('AMOUNTS')
        .doc('CHALLENGE_AMOUNT')
        .snapshots()
        .listen((event) {
      if (event.exists) {
        Map<dynamic, dynamic> map = event.data() as Map;
          challengeAmount = map['CHALLENGE_AMOUNT'] ?? '800';
        challengeRiceAmount = map['RICE_AMOUNT'] ?? '350';
        challengeMasalaAmount = map['MASALA_AMOUNT'] ?? '450';
        try{
          countersCount = int.parse(map['COUNTERS'].toString());
        }catch(e){
          countersCount = 4;
        }
        notifyListeners();
      }
    });
  }



  double calculateTotalCostForCounters(int counter) {
    double sum = 0.0;
    for (var challenger in _challengers) {
      if (challenger.counter == counter) {
        sum += challenger.totalCost;
      }
    }
    return sum;
  }

  double calculateTotalCost() {
    return _challengers.fold(0.0, (sum, challenger) => sum + challenger.totalCost);
  }

  double getEachTypeCostByCounter2(int counter, String type) {
    return _challengers
        .where((challenger) => challenger.type == type && challenger.counter == counter)
        .fold(0.0, (sum, challenger) => sum + challenger.totalCost);
  }


  Map<String, double> getEachTypeCostByCounter(int counter) {
    double totalChickenCost = 0.0;
    double totalChickenKg = 0.0;
    double totalChickenMasala = 0.0;
    double totalBeefCost = 0.0;
    double totalBeefKg = 0.0;
    double totalBeefMasala = 0.0;
    double totalRice = 0.0;

    for (var challenger in _challengers.where((c) => c.type == 'Chicken' && c.counter == counter)) {
      totalChickenCost += challenger.totalCost;
      totalChickenKg += challenger.kg;
      totalRice += challenger.rice;
      totalChickenMasala += challenger.masala;
    }
    for (var challenger in _challengers.where((c) => c.type == 'Beef' && c.counter == counter)) {
      totalBeefCost += challenger.totalCost;
      totalBeefKg += challenger.kg;
      totalRice += challenger.rice;
      totalBeefMasala += challenger.masala;
    }

    return {
      'totalChickenCost': totalChickenCost,
      'totalChickenKg': totalChickenKg,
      'totalChickenMasala': totalChickenMasala,
      'totalBeefCost': totalBeefCost,
      'totalBeefKg': totalBeefKg,
      'totalBeefMasala': totalBeefMasala,
      'totalRice': totalRice,
    };
  }
  Map<String, double> getTotalEachTypeCost() {
    double totalChickenCost = 0.0;
    double totalChickenKg = 0.0;
    double totalChickenMasala = 0.0;
    double totalBeefCost = 0.0;
    double totalBeefKg = 0.0;
    double totalBeefMasala = 0.0;
    double totalRice = 0.0;

    for (var challenger in _challengers.where((c) => c.type == 'Chicken' )) {
      totalChickenCost += challenger.totalCost;
      totalChickenKg += challenger.kg;
      totalRice += challenger.rice;
      totalChickenMasala += challenger.masala;
    }
    for (var challenger in _challengers.where((c) => c.type == 'Beef')) {
      totalBeefCost += challenger.totalCost;
      totalBeefKg += challenger.kg;
      totalRice += challenger.rice;
      totalBeefMasala += challenger.masala;
    }

    return {
      'totalChickenCost': totalChickenCost,
      'totalChickenKg': totalChickenKg,
      'totalChickenMasala': totalChickenMasala,
      'totalBeefCost': totalBeefCost,
      'totalBeefKg': totalBeefKg,
      'totalBeefMasala': totalBeefMasala,
      'totalRice': totalRice,
    };
  }



  // double getTotalEachTypeCost(String type) {
  //   return _challengers
  //       .where((challenger) => challenger.type == type)
  //       .fold(0.0, (sum, challenger) => sum + challenger.totalCost);
  // }


  Future<int> getSerialNumber() async {
   var serialDoc = await  db.collection('AMOUNTS').doc("CHALLENGE_AMOUNT").get();
   await  db.collection('AMOUNTS').doc("CHALLENGE_AMOUNT")
       .set({"SERIAL_NUMBER":FieldValue.increment(1)},SetOptions(merge: true));
   Map<dynamic,dynamic> sMap = serialDoc.data() as Map;
   return sMap["SERIAL_NUMBER"];
  }
  Future<void> registerChallenge(Challenge challenge) async {
    await db.collection('fest_members').doc(challenge.id).set(challenge.toMap());
    final newChallenge = challenge.copyWith(id: challenge.id);
    _challengers.add(newChallenge);
    _filterChallengers.add(newChallenge);
    notifyListeners();
  }
  Future<void> deleteChallenge(Challenge challenge) async {
     // await db.collection('challengers').doc(docId).delete();
     await db.collection('fest_members').doc(challenge.id).set({"status":"Deleted"},SetOptions(merge: true));
    _challengers.remove(challenge);
     _filterChallengers.remove(challenge);
    notifyListeners();
  }
  Future<void> deliverChallenge(Challenge challenge) async {
     // await db.collection('challengers').doc(docId).delete();
     await db.collection('fest_members').doc(challenge.id).set({"status":"Delivered"},SetOptions(merge: true));
    _challengers.remove(challenge);
     _filterChallengers.remove(challenge);
    notifyListeners();
  }

  Future<void> changeStatus(String? docId,BuildContext context) async {

    showDialog(
      context: context,
      barrierDismissible: false, // Prevents dialog from being dismissed by tapping outside
      builder: (BuildContext context) {
        return const Dialog(
          backgroundColor: Colors.transparent,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                Text("Please wait...",style: TextStyle(color: Colors.green,fontWeight: FontWeight.bold),)
              ],),
          ),
        );
      },
    );
    await db.collection('fest_members').doc(docId).set({"status":"Delivered"},SetOptions(merge: true));

    fetchChallengers();
    notifyListeners();// Pop the loading dialog

  }



}