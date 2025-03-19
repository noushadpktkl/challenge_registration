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

  double getEachTypeCostByCounter(int counter, String type) {
    return _challengers
        .where((challenger) => challenger.type == type && challenger.counter == counter)
        .fold(0.0, (sum, challenger) => sum + challenger.totalCost);
  }
  double getTotalEachTypeCost(String type) {
    return _challengers
        .where((challenger) => challenger.type == type)
        .fold(0.0, (sum, challenger) => sum + challenger.totalCost);
  }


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