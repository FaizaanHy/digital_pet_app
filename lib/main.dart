import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(home: DigitalPetApp(), debugShowCheckedModeBanner: false));
}

class DigitalPetApp extends StatefulWidget {
  const DigitalPetApp({super.key});

  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;
  int energyLevel = 100;

  bool isGameOver = false;
  bool hasWon = false;

  Timer? hungerTimer;
  Timer? winTimer;

  String selectedActivity = "Run";

  List<String> activities = ["Run", "Sleep", "Play"];
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _startHungerTimer();
  }

  void _startHungerTimer() {
    hungerTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      if (!isGameOver && !hasWon) {
        setState(() {
          hungerLevel += 5;
          if (hungerLevel > 100) hungerLevel = 100;

          energyLevel += 5;
          if (energyLevel > 100) energyLevel = 100;
        });

        _checkLossCondition();
      }
    });
  }

  void _performActivity() {
    if (isGameOver || hasWon) return;

    setState(() {
      switch (selectedActivity) {
        case "Run":
          happinessLevel += 5;
          hungerLevel += 10;
          energyLevel -= 20;
          break;

        case "Sleep":
          energyLevel += 30;
          hungerLevel += 5;
          break;

        case "Play":
          happinessLevel += 10;
          energyLevel -= 15;
          _updateHunger();
          break;
      }

      // Clamp all values
      if (happinessLevel > 100) happinessLevel = 100;
      if (happinessLevel < 0) happinessLevel = 0;

      if (hungerLevel > 100) hungerLevel = 100;
      if (hungerLevel < 0) hungerLevel = 0;

      if (energyLevel > 100) energyLevel = 100;
      if (energyLevel < 0) energyLevel = 0;
    });

    _checkWinCondition();
    _checkLossCondition();
  }

  void _feedPet() {
    if (isGameOver || hasWon) return;

    setState(() {
      hungerLevel -= 10;
      if (hungerLevel < 0) hungerLevel = 0;
      _updateHappiness();
    });

    _checkWinCondition();
    _checkLossCondition();
  }

  void _updateHappiness() {
    if (hungerLevel < 30) {
      happinessLevel -= 20;
    } else {
      happinessLevel += 10;
    }

    if (happinessLevel > 100) happinessLevel = 100;
    if (happinessLevel < 0) happinessLevel = 0;
  }

  void _updateHunger() {
    hungerLevel += 5;

    if (hungerLevel > 100) {
      hungerLevel = 100;
      happinessLevel -= 20;
    }

    if (hungerLevel < 0) hungerLevel = 0;
    if (happinessLevel < 0) happinessLevel = 0;
  }

  // ======================
  // WIN / LOSS LOGIC
  // ======================

  void _checkWinCondition() {
    if (happinessLevel > 80 && winTimer == null) {
      winTimer = Timer(Duration(minutes: 3), () {
        if (happinessLevel > 80 && !isGameOver) {
          setState(() {
            hasWon = true;
          });
        }
      });
    }

    if (happinessLevel <= 80) {
      winTimer?.cancel();
      winTimer = null;
    }
  }

  void _checkLossCondition() {
    if (hungerLevel >= 100 && happinessLevel <= 10) {
      setState(() {
        isGameOver = true;
      });
    }
  }

  // ======================
  // MOOD & COLOR
  // ======================

  String _getMood() {
    if (happinessLevel > 70) return "Happy 😊";
    if (happinessLevel > 30 && happinessLevel < 70) return "Neutral 😐";
    return "Sad 😢";
  }

  Color _getPetColor() {
    if (happinessLevel >= 70) return Colors.green;
    if (happinessLevel > 30 && happinessLevel < 70) return Colors.yellow;
    return Colors.red;
  }

  @override
  void dispose() {
    hungerTimer?.cancel();
    winTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  // ======================
  // UI
  // ======================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Digital Pet')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (isGameOver)
                    Text(
                      "GAME OVER 💀",
                      style: TextStyle(fontSize: 28, color: Colors.red),
                    )
                  else if (hasWon)
                    Text(
                      "YOU WIN 🎉",
                      style: TextStyle(fontSize: 28, color: Colors.green),
                    ),
                  SizedBox(height: 20),
                  ColorFiltered(
                    colorFilter: ColorFilter.mode(
                      _getPetColor(),
                      BlendMode.modulate,
                    ),
                    child: Image.asset('assets/pet_image.png', height: 200),
                  ),
                  SizedBox(height: 20),
                  Text('Name: $petName', style: TextStyle(fontSize: 20.0)),
                  SizedBox(height: 16),
                  Text(
                    'Happiness Level: $happinessLevel',
                    style: TextStyle(fontSize: 20.0),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Mood: ${_getMood()}",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Hunger Level: $hungerLevel',
                    style: TextStyle(fontSize: 20.0),
                  ),
                  SizedBox(height: 20),

                  Text(
                    "Energy Level: $energyLevel",
                    style: TextStyle(fontSize: 18),
                  ),

                  SizedBox(height: 8),

                  LinearProgressIndicator(
                    value: energyLevel / 100,
                    minHeight: 12,
                  ),

                  SizedBox(height: 24),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: "Enter Pet Name",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      if (_nameController.text.isNotEmpty) {
                        setState(() {
                          petName = _nameController.text;
                          _nameController.clear();
                        });
                      }
                    },
                    child: Text("Set Pet Name"),
                  ),
                  SizedBox(height: 20),

                  Text(
                    "Select Activity",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  SizedBox(height: 8),

                  DropdownButton<String>(
                    value: selectedActivity,
                    isExpanded: true,
                    items: activities.map((String activity) {
                      return DropdownMenuItem<String>(
                        value: activity,
                        child: Text(activity),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        selectedActivity = newValue!;
                      });
                    },
                  ),
                  SizedBox(height: 16),

                  ElevatedButton(
                    onPressed: _performActivity,
                    child: Text("Do Activity"),
                  ),

                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _feedPet,
                    child: Text('Feed Your Pet'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
