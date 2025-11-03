import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:myapp/login_screen.dart';
import 'package:myapp/pause_service_screen.dart';
import 'package:myapp/reason_for_pause_screen.dart';
import 'package:myapp/service_history_screen.dart';
import 'package:myapp/services/service_history_service.dart';
import 'package:myapp/models/service_history_entry.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => ServiceHistoryService()),
      ],
      child: const MyApp(),
    ),
  );
}

class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
    notifyListeners();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Student Dashboard',
          theme: ThemeData(
            primarySwatch: Colors.blue,
            scaffoldBackgroundColor: const Color(0xFFF0F0F0),
            textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme),
          ),
          darkTheme: ThemeData.dark(),
          themeMode: themeProvider.themeMode,
          home: const LoginScreen(),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  int _selectedIndex = 0;
  
  final Map<String, bool> _mealStatus = {
    'Breakfast': true,
    'Lunch': true,
    'Dinner': true,
  };

  String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }

  void _updateMeals() {
    final historyService = Provider.of<ServiceHistoryService>(context, listen: false);
    
    // Check if any meal is paused (set to false)
    final pausedMeals = _mealStatus.entries
        .where((entry) => !entry.value)
        .map((entry) => entry.key)
        .toList();

    if (pausedMeals.isNotEmpty) {
      // Navigate to reason page if any meal is paused
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ReasonForPauseScreen(
            selectedDate: DateTime.now(),
            pausedMeals: pausedMeals,
          ),
        ),
      );
    } else {
      // Log all meals as needed (food needed)
      final allMeals = ['Breakfast', 'Lunch', 'Dinner'];
      final entries = allMeals.map((meal) {
        return ServiceHistoryEntry(
          mealType: meal,
          foodNeeded: true,
          reason: null,
          date: DateTime.now(),
        );
      }).toList();
      
      historyService.addMultipleEntries(entries);
      
      // Show success message if all meals are active
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Meal requirements updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _onItemTapped(int index) {
    if (index == 1) {
      // Navigate to Pause Service screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const PauseServiceScreen(),
        ),
      ).then((_) {
        // Reset selection to Home when returning
        setState(() {
          _selectedIndex = 0;
        });
      });
    } else if (index == 2) {
      // Navigate to Service History screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const ServiceHistoryScreen(),
        ),
      ).then((_) {
        // Reset selection to Home when returning
        setState(() {
          _selectedIndex = 0;
        });
      });
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Student Dashboard',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Today's Meals",
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${_getMonthName(DateTime.now().month)} ${DateTime.now().day}',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: Colors.blue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            MealCard(
              icon: Icons.wb_sunny_outlined,
              meal: 'Breakfast',
              value: _mealStatus['Breakfast']!,
              onChanged: (value) {
                setState(() {
                  _mealStatus['Breakfast'] = value;
                });
              },
            ),
            const SizedBox(height: 12),
            MealCard(
              icon: Icons.lunch_dining_outlined,
              meal: 'Lunch',
              value: _mealStatus['Lunch']!,
              onChanged: (value) {
                setState(() {
                  _mealStatus['Lunch'] = value;
                });
              },
            ),
            const SizedBox(height: 12),
            MealCard(
              icon: Icons.nightlight_outlined,
              meal: 'Dinner',
              value: _mealStatus['Dinner']!,
              onChanged: (value) {
                setState(() {
                  _mealStatus['Dinner'] = value;
                });
              },
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _updateMeals,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Update',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                icon: Icons.home_outlined,
                label: 'Home',
                index: 0,
              ),
              _buildNavItem(
                icon: Icons.pause_circle_outline,
                label: 'Pause Service',
                index: 1,
              ),
              _buildNavItem(
                icon: Icons.history,
                label: 'History',
                index: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isSelected = _selectedIndex == index;
    return InkWell(
      onTap: () => _onItemTapped(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.blue : Colors.grey,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: isSelected ? Colors.blue : Colors.grey,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MealCard extends StatelessWidget {
  final IconData icon;
  final String meal;
  final bool value;
  final ValueChanged<bool> onChanged;

  const MealCard({
    super.key,
    required this.icon,
    required this.meal,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final statusText = value ? 'Food Needed' : 'Paused';
    final statusColor = value ? Colors.green : Colors.grey;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.yellow.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.amber, size: 28),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                meal,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                statusText,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: statusColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const Spacer(),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: Colors.green,
          ),
        ],
      ),
    );
  }
}
