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
  int age = 0;

  @override
  void initState() {
    super.initState();
    initGame();
  }

  Future<void> initGame() async {
    await loadData(); // wait for data first
    decreaseStatsOverTime(); // then start timer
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

  void resetGame() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    setState(() {
      hunger = 2;
      happiness = 2;
      energy = 2;
      isDead = false;
    });
  }

  void decreaseStatsOverTime() {
    Future.delayed(const Duration(seconds: 5), () {
      if (!isDead) {
        setState(() {
          hunger = (hunger - 1).clamp(0, 4);
          happiness = (happiness - 1).clamp(0, 4);
          energy = (energy - 1).clamp(0, 4);
          age = age + 1;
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

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('hunger', hunger);
    await prefs.setInt('happiness', happiness);
    await prefs.setInt('energy', energy);
    await prefs.setBool('isDead', isDead);
    await prefs.setInt('lastTime', DateTime.now().millisecondsSinceEpoch);
    await prefs.setInt('age', age);
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    int? lastTime = prefs.getInt('lastTime');

    setState(() {
      hunger = prefs.getInt('hunger') ?? 2;
      happiness = prefs.getInt('happiness') ?? 2;
      energy = prefs.getInt('energy') ?? 2;
      isDead = prefs.getBool('isDead') ?? false;
      age = prefs.getInt('age') ?? 0;
    });

    if (lastTime != null && !isDead) {
      int now = DateTime.now().millisecondsSinceEpoch;
      int diffSeconds = ((now - lastTime) / 1000).floor();

      int decay = diffSeconds ~/ 5; // every 5 sec = 1 drop

      if (decay > 0) {
        setState(() {
          hunger = (hunger - decay).clamp(0, 4);
          happiness = (happiness - decay).clamp(0, 4);
          energy = (energy - decay).clamp(0, 4);

          checkDeath();
        });

        await saveData();
      }
    }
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
          Text("Age: $age"),

          const SizedBox(height: 20),

          Center(child: Image.asset(currentImage, height: 150)),

          const SizedBox(height: 30),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: isDead ? null : feedPet,
                child: const Text("🍎"),
              ),
              ElevatedButton(
                onPressed: isDead ? null : playWithPet,
                child: const Text("🎮"),
              ),
              ElevatedButton(
                onPressed: isDead ? null : sleepPet,
                child: const Text("😴"),
              ),
            ],
          ),

          const SizedBox(height: 20),

          ElevatedButton(onPressed: resetGame, child: const Text("Reset 🔄")),
        ],
      ),
    );
  }
}
