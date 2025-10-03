import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:payasa_challenge/main_provider.dart';
import 'package:payasa_challenge/receipt_page.dart';
import 'challenge_model.dart';

class RegisterChallengePage extends StatefulWidget {
  final int counter;
  final String content;
  const RegisterChallengePage({super.key,required this.counter,required this.content});

  @override
  _RegisterChallengePageState createState() => _RegisterChallengePageState();
}

class _RegisterChallengePageState extends State<RegisterChallengePage> {

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _numberController = TextEditingController();
  final _placeController = TextEditingController();
  final _typeController = TextEditingController();
  final _kgController = TextEditingController();
  final _riceController = TextEditingController();
  final _masalaController = TextEditingController();
  double _totalCost = 800;
  bool _isLoading = false;

  void _calculateTotalCost(String amount,String riceAmount,String masalaAmount,) {
    setState(() {
      final kg = double.tryParse(_kgController.text) ?? 1;
      final rice = double.tryParse(_riceController.text) ?? 0;
      final masala = double.tryParse(_masalaController.text) ?? 0;
      double biriyaniTotal = kg * double.parse(amount);
      double riceTotal = rice * double.parse(riceAmount);
      double masalaTotal = masala * double.parse(masalaAmount);
      _totalCost = biriyaniTotal+riceTotal+masalaTotal;
    });
  }
  void setTypeToController(String type){
    setState(() {
      _typeController.text = type;
    });
  }

  Future<void> _registerChallenge() async {
    if (_formKey.currentState!.validate() && !_isLoading) {
      setState(() {
        _isLoading = true;
      });

      try {
        final challengeProvider = Provider.of<MainProvider>(context, listen: false);
        int serial = await  challengeProvider.getSerialNumber();
        String id = DateTime.now().millisecondsSinceEpoch.toString();

        final challenge = Challenge(
          id: id,
          name: _nameController.text.toUpperCase(),
          number: _numberController.text,
          kg: double.tryParse(_kgController.text) ?? 0.0,
          rice: double.tryParse(_riceController.text) ?? 0.0,
          masala: double.tryParse(_masalaController.text) ?? 0.0,
          totalCost: _totalCost,
          addedDateTime: DateTime.now(), status: 'Paid',
          place: _placeController.text, type: _typeController.text,
          counter: widget.counter, serial: serial,
        );
        await challengeProvider.registerChallenge(challenge);

        // Navigate to receipt page
        Navigator.of(context).push(MaterialPageRoute(
          builder: (ctx) => ReceiptPage(challenge: challenge, content: widget.content,),
        ));

        // Clear form
        _nameController.clear();
        _numberController.clear();
        _kgController.clear();
        _riceController.clear();
        _masalaController.clear();
        _typeController.clear();
        _placeController.clear();
        setState(() {
          _totalCost = 240;
          _isLoading = false;
        });
      } catch (e) {
        // Handle any errors here
        print('Error registering challenge: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to register challenge. Please try again.')),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final challengeProvider = Provider.of<MainProvider>(context, listen: false);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Register Challenge',
          style: TextStyle(color: Colors.black87),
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
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (value) {
                        if (value!.isEmpty) return 'Please enter the name';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _placeController,
                      decoration: const InputDecoration(
                        labelText: 'Place',
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (value) {
                        if (value!.isEmpty) return 'Please enter the place name';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      controller: _numberController,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (value) {
                        if (value!.isEmpty) return 'Please enter the phone number';
                        return null;
                      },
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _kgController,
                      decoration: const InputDecoration(
                        labelText: 'KG',
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      keyboardType: TextInputType.number,
                      // inputFormatters: [
                      //   FilteringTextInputFormatter.digitsOnly,
                      //   LengthLimitingTextInputFormatter(2),
                      // ],
                      onChanged: (value) => _calculateTotalCost(challengeProvider.challengeAmount,
                          challengeProvider.challengeRiceAmount, challengeProvider.challengeMasalaAmount),
                      validator: (value) {
                        if (value!.isEmpty || double.parse(value) <= 0) {
                          return 'Please enter a valid number of kg';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _riceController,
                      decoration: const InputDecoration(
                        labelText: 'RICE',
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      keyboardType: TextInputType.number,
                      // inputFormatters: [
                      //   FilteringTextInputFormatter.digitsOnly,
                      //   LengthLimitingTextInputFormatter(2),
                      // ],
                      onChanged: (value) => _calculateTotalCost(challengeProvider.challengeAmount,
                          challengeProvider.challengeRiceAmount, challengeProvider.challengeMasalaAmount),

                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _masalaController,
                      decoration: const InputDecoration(
                        labelText: 'MASALA',
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      keyboardType: TextInputType.number,
                      // inputFormatters: [
                      //   FilteringTextInputFormatter.digitsOnly,
                      //   LengthLimitingTextInputFormatter(2),
                      // ],
                      onChanged: (value) => _calculateTotalCost(
                          challengeProvider.challengeAmount,
                        challengeProvider.challengeRiceAmount,
                        challengeProvider.challengeMasalaAmount),

                    ),
                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        InkWell(
                          onTap: (){
                            setTypeToController('Chicken');
                          },
                          child: Container(
                            width: 120,
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Colors.blue.withOpacity(0.7), Colors.blue],
                              ),
                            ),
                            child: const Center(
                              child: Text(
                                'Chicken',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: (){
                            setTypeToController('Beef');
                          },
                          child: Container(
                            width: 120,
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Colors.green.withOpacity(0.7), Colors.green],
                              ),
                            ),
                            child: const Center(
                              child: Text(
                                'Beef',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      readOnly: true,
                      controller: _typeController,
                      decoration: const InputDecoration(
                        labelText: 'Type',
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (value) {
                        if (value!.isEmpty) return 'Please select the type';
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Total Cost: ₹$_totalCost',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: _isLoading
                          ? const CircularProgressIndicator()
                          : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.yellow[700],
                          padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                          textStyle: const TextStyle(fontSize: 18, color: Colors.black87),
                        ),
                        onPressed: _registerChallenge,
                        child: const Text('Register Challenge', style: TextStyle(color: Colors.black87)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}