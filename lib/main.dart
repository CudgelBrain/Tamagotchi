import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: HomeScreen());
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int hunger = 2;
  int happiness = 2;
  int energy = 2;
  String currentImage = 'normal.png';
  bool isDead = false;

  @override
  void initState() {
    super.initState();
    loadData();
    decreaseStatsOverTime();
  }

  void decreaseStatsOverTime() {
    Future.delayed(const Duration(seconds: 5), () {
      if (!isDead) {
        setState(() {
          hunger = (hunger - 1).clamp(0, 4);
          happiness = (happiness - 1).clamp(0, 4);
          energy = (energy - 1).clamp(0, 4);
          checkDeath();
          saveData();
        });

        if (!isDead) {
          decreaseStatsOverTime();
        }
      }
    });
  }

  void checkDeath() {
    if (hunger == 0 || happiness == 0 || energy == 0) {
      isDead = true;
    }
  }

  void feedPet() {
    setState(() {
      hunger = (hunger + 1).clamp(0, 4);
      happiness = (happiness + 1).clamp(0, 4);
      checkDeath();
      saveData();
    });
  }

  void playWithPet() {
    setState(() {
      happiness = (happiness + 1).clamp(0, 4);
      energy = (energy - 1).clamp(0, 4);
      checkDeath();
      saveData();
    });
  }

  void sleepPet() {
    setState(() {
      energy = (energy + 2).clamp(0, 4);
      hunger = (hunger - 1).clamp(0, 4);
      checkDeath();
      saveData();
    });
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('hunger', hunger);
    await prefs.setInt('happiness', happiness);
    await prefs.setInt('energy', energy);
    await prefs.setBool('isDead', isDead);
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      hunger = prefs.getInt('hunger') ?? 2;
      happiness = prefs.getInt('happiness') ?? 2;
      energy = prefs.getInt('energy') ?? 2;
      isDead = prefs.getBool('isDead') ?? false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Face logic
    if (isDead) {
      currentImage = 'gravestone.png';
    } else if (hunger == 0 || happiness == 0) {
      currentImage = 'crying.png';
    } else if (hunger == 1 || happiness == 1 || energy == 1) {
      currentImage = 'shocked.png';
    } else if (energy >= 4) {
      currentImage = 'sleeping.png';
    } else {
      currentImage = 'normal.png';
    }

    return Scaffold(
      appBar: AppBar(title: const Text("My Tamagotchi 🐣")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("Hunger: $hunger"),
          Text("Happiness: $happiness"),
          Text("Energy: $energy"),
          const SizedBox(height: 20),
          Image.asset(currentImage, height: 150),
          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: isDead ? null : feedPet,
            child: const Text("Feed 🍎"),
          ),

          ElevatedButton(
            onPressed: isDead ? null : playWithPet,
            child: const Text("Play 🎮"),
          ),

          ElevatedButton(
            onPressed: isDead ? null : sleepPet,
            child: const Text("Sleep 😴"),
          ),
        ],
      ),
    );
  }
}
