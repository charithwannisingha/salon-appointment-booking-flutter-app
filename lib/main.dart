import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart'; // 🌟 අලුතින් එකතු කළ Google Fonts පැකේජ් එක
import 'firebase_options.dart'; 
import 'home_screen.dart';

void main() async {
  // Flutter Engine එක සම්පූර්ණයෙන්ම Initialize වන තෙක් බලා සිටීම
  WidgetsFlutterBinding.ensureInitialized();
  
  // Firebase සහ Firestore සේවාවන් ඇප් එක ඇතුළේ නිවැරදිව සක්‍රීය කිරීම
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Salon Ru',
      debugShowCheckedModeBanner: false,
      // 👑 Premium UI Theme එක මෙතැනින් සැකසේ
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF9F9FB), // ලා අළු (Off-white) පසුබිම
        
        // ප්‍රධාන වර්ණ රටාව (Rose Gold සහ කළු)
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFC5A880), // Premium Rose Gold
          primary: const Color(0xFFC5A880),
          secondary: const Color(0xFF1A1A1A), // Dark Black
        ),
        
        // 🌟 මුළු ඇප් එකටම Google Fonts (Poppins) ලබා දීම
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme).apply(
          bodyColor: const Color(0xFF1A1A1A),
          displayColor: const Color(0xFF1A1A1A),
        ),

        // App Bar එකේ පෙනුම
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: Color(0xFF1A1A1A)),
          centerTitle: true,
          titleTextStyle: GoogleFonts.poppins(
            color: const Color(0xFF1A1A1A),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),

        // Buttons වල පෙනුම ත්‍රිමාණ සහ ලස්සන කිරීම
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1A1A1A), // කළු පැහැති Premium Buttons
            foregroundColor: Colors.white, // සුදු පැහැති අකුරු
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12), // රවුම් වූ දාර
            ),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          ),
        ),
      ),
      // ඇප් එක මුලින්ම ලෝඩ් වෙද්දී කෙලින්ම හෝම් ස්ක්‍රීන් එක පෙන්වීම
      home: const HomeScreen(),
    );
  }
}