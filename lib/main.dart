// lib/main.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';

void main() {
  runApp(BankingApp());
}

// Theme Notifier to manage dark/light mode
class ThemeNotifier extends ChangeNotifier {
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }
}

/* ---------- Models ---------- */
class Account {
  final String type;
  final String accountNumber;
  final double balance;
  Account({
    required this.type,
    required this.accountNumber,
    required this.balance,
  });
  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      type: json['type'] ?? '',
      accountNumber: json['account_number'] ?? '',
      balance: (json['balance'] ?? 0).toDouble(),
    );
  }
}

class TransactionItem {
  final DateTime date;
  final String description;
  final double amount;
  TransactionItem({
    required this.date,
    required this.description,
    required this.amount,
  });
  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    final dateStr = json['date'] ?? '';
    DateTime parsed;
    try {
      parsed = DateTime.parse(dateStr);
    } catch (_) {
      parsed = DateTime.now();
    }
    return TransactionItem(
      date: parsed,
      description: json['description'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
    );
  }
}

/* ---------- App ---------- */
class BankingApp extends StatefulWidget {
  @override
  State<BankingApp> createState() => _BankingAppState();
}

class _BankingAppState extends State<BankingApp> {
  final ThemeNotifier _themeNotifier = ThemeNotifier();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _themeNotifier,
      builder: (context, _) {
        return MaterialApp(
          title: 'TD Bank Canada',
          themeMode: _themeNotifier.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          // Light Theme
          theme: ThemeData(
            brightness: Brightness.light,
            primaryColor: Color(0xFF00A758),
            scaffoldBackgroundColor: Colors.grey[50],
            appBarTheme: AppBarTheme(
              backgroundColor: Color(0xFF00A758),
              elevation: 0,
              centerTitle: true,
              iconTheme: IconThemeData(color: Colors.white),
            ),
            cardTheme: CardThemeData(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              color: Colors.white,
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF00A758),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 3,
              ),
            ),
          ),
          // Dark Theme
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primaryColor: Color(0xFF00A758),
            scaffoldBackgroundColor: Color(0xFF121212),
            appBarTheme: AppBarTheme(
              backgroundColor: Color(0xFF1E1E1E),
              elevation: 0,
              centerTitle: true,
              iconTheme: IconThemeData(color: Colors.white),
            ),
            cardTheme: CardThemeData(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              color: Color(0xFF1E1E1E),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF00A758),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 3,
              ),
            ),
          ),
          home: WelcomeScreen(themeNotifier: _themeNotifier),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}

/* ---------- Data Loader ---------- */
class DataRepository {
  // load accounts.json
  static Future<List<Account>> loadAccounts() async {
    final s = await rootBundle.loadString('assets/data/accounts.json');
    final Map<String, dynamic> json = jsonDecode(s);
    final List<dynamic> arr = json['accounts'] ?? [];
    return arr.map((e) => Account.fromJson(e)).toList();
  }

  // load transactions.json, returns map keyed by account type e.g., "Chequing"
  static Future<Map<String, List<TransactionItem>>> loadTransactionsByType() async {
    final s = await rootBundle.loadString('assets/data/transactions.json');
    final Map<String, dynamic> json = jsonDecode(s);
    final Map<String, dynamic> txRoot = json['transactions'] ?? {};
    final Map<String, List<TransactionItem>> map = {};
    txRoot.forEach((key, value) {
      final List<dynamic> list = (value as List<dynamic>);
      map[key] = list.map((e) => TransactionItem.fromJson(e)).toList();
    });
    return map;
  }
}

/* ---------- Screens ---------- */

class WelcomeScreen extends StatefulWidget {
  final ThemeNotifier themeNotifier;
  
  WelcomeScreen({required this.themeNotifier});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _gradientController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  String _today() => DateFormat.yMMMMd().format(DateTime.now());
  String _time() => DateFormat.jm().format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );
    _gradientController = AnimationController(
      duration: Duration(seconds: 6),
      vsync: this,
    )..repeat(reverse: true);
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _gradientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      body: AnimatedBuilder(
        animation: _gradientController,
        builder: (context, child) {
          final t = _gradientController.value;
          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-1.0 + (2.0 * t), -1.0 + (2.0 * t)),
                end: Alignment(1.0 - (2.0 * t), 1.0 - (2.0 * t)),
                colors: isDark 
                  ? [
                      Color.lerp(Color(0xFF001a0e), Color(0xFF004225), t)!,
                      Color.lerp(Color(0xFF003d1f), Color(0xFF006B3F), t)!,
                      Color.lerp(Color(0xFF005a38), Color(0xFF008C52), t)!,
                      Color.lerp(Color(0xFF007a45), Color(0xFF00A758), t)!,
                      Color.lerp(Color(0xFF00A758), Color(0xFF00B460), t)!,
                    ]
                  : [
                      Color.lerp(Color(0xFF00A758), Color(0xFF2ECC71), t)!,
                      Color.lerp(Color(0xFF00B460), Color(0xFF27AE60), t)!,
                      Color.lerp(Color(0xFF3DDC84), Color(0xFF5DD39E), t)!,
                      Color.lerp(Color(0xFF5DD39E), Color(0xFF7FDBAA), t)!,
                      Color.lerp(Color(0xFF7FDBAA), Color(0xFFA8E6CF), t)!,
                    ],
                stops: [0.0, 0.25, 0.5, 0.75, 1.0],
              ),
            ),
            child: child,
          );
        },
        child: SafeArea(
          child: Stack(
            children: [
              // Animated Background Circles & Bubbles
              AnimatedBuilder(
                animation: _gradientController,
                builder: (context, child) {
                  return Stack(
                    children: [
                      Positioned(
                        top: -100 + (50 * _gradientController.value),
                        right: -100 + (30 * _gradientController.value),
                        child: Container(
                          width: 300,
                          height: 300,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.1),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -150 + (40 * _gradientController.value),
                        left: -100 - (20 * _gradientController.value),
                        child: Container(
                          width: 400,
                          height: 400,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.08),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 100 + (80 * _gradientController.value),
                        left: 50,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.06),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 200 - (60 * _gradientController.value),
                        right: 30,
                        child: Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.05),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 300 - (30 * _gradientController.value),
                        right: 120,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.07),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              // Main Content
              FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(height: 40),
                          // Animated Bank Logo
                          TweenAnimationBuilder(
                            duration: Duration(milliseconds: 1000),
                            tween: Tween<double>(begin: 0, end: 1),
                            builder: (context, double value, child) {
                              return Transform.scale(
                                scale: value,
                                child: Container(
                                  padding: EdgeInsets.all(28),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [Colors.white, Colors.white.withOpacity(0.9)],
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: 30,
                                        spreadRadius: 5,
                                        offset: Offset(0, 15),
                                      ),
                                    ],
                                  ),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(horizontal: 35, vertical: 25),
                                    decoration: BoxDecoration(
                                      color: Color(0xFF00A758),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'TD',
                                          style: TextStyle(
                                            fontSize: 52,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                            letterSpacing: -1,
                                            fontFamily: 'Arial',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: 30),
                          // Animated Greeting
                          TweenAnimationBuilder(
                            duration: Duration(milliseconds: 1200),
                            tween: Tween<double>(begin: 0, end: 1),
                            curve: Curves.elasticOut,
                            builder: (context, double value, child) {
                              return Transform.scale(
                                scale: value,
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.white.withOpacity(0.3),
                                        Colors.white.withOpacity(0.15),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.4),
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.white.withOpacity(0.2),
                                        blurRadius: 20,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _getGreetingIcon(),
                                        color: Colors.white,
                                        size: 28,
                                      ),
                                      SizedBox(width: 12),
                                      Text(
                                        _getGreeting(),
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: 16),
                          // Animated User Name
                          TweenAnimationBuilder(
                            duration: Duration(milliseconds: 1400),
                            tween: Tween<double>(begin: 0, end: 1),
                            builder: (context, double value, child) {
                              return Opacity(
                                opacity: value,
                                child: Text(
                                  'Ashanpreet Kaur 👋',
                                  style: TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: 24),
                          // Welcome Text - Professional Banking Style
                          Text(
                            'Welcome to',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white.withOpacity(0.95),
                              letterSpacing: 0.5,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          SizedBox(height: 12),
                          Text(
                            'TD Bank Canada',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Mobile Banking',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white.withOpacity(0.9),
                              fontWeight: FontWeight.w400,
                              letterSpacing: 0.5,
                            ),
                          ),
                          SizedBox(height: 30),
                          // Date and Time Card
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 15,
                                  offset: Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.calendar_today, color: Colors.white, size: 18),
                                SizedBox(width: 10),
                                Text(
                                  _today(),
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 16),
                                Container(
                                  width: 1,
                                  height: 20,
                                  color: Colors.white.withOpacity(0.5),
                                ),
                                SizedBox(width: 16),
                                Icon(Icons.access_time, color: Colors.white, size: 18),
                                SizedBox(width: 10),
                                Text(
                                  _time(),
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 60),
                          // Attractive View Accounts Button
                          Container(
                            width: double.infinity,
                            margin: EdgeInsets.symmetric(horizontal: 20),
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  PageRouteBuilder(
                                    pageBuilder: (context, animation, secondaryAnimation) =>
                                        AccountListScreen(themeNotifier: widget.themeNotifier),
                                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                      return FadeTransition(opacity: animation, child: child);
                                    },
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Color(0xFF00A758),
                                shadowColor: Colors.black.withOpacity(0.3),
                                elevation: 8,
                                padding: EdgeInsets.symmetric(vertical: 18),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.login, size: 24),
                                  SizedBox(width: 12),
                                  Text(
                                    'View My Accounts',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 30),
                          // Feature Cards
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildFeatureCard(Icons.security, 'Secure', isDark, () => _showSecureFeatures(context)),
                              SizedBox(width: 16),
                              _buildFeatureCard(Icons.speed, 'Fast', isDark, () => _showFastFeatures(context)),
                              SizedBox(width: 16),
                              _buildFeatureCard(Icons.support_agent, '24/7', isDark, () => _show247Features(context)),
                            ],
                          ),
                          SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Top Action Buttons with Glass Effect
              Positioned(
                top: 16,
                right: 16,
                child: Row(
                  children: [
                    _buildGlassButton(
                      icon: isDark ? Icons.light_mode : Icons.dark_mode,
                      onPressed: () => widget.themeNotifier.toggleTheme(),
                      tooltip: isDark ? 'Light Mode' : 'Dark Mode',
                    ),
                    SizedBox(width: 8),
                    _buildGlassButton(
                      icon: Icons.settings,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => SettingsScreen(themeNotifier: widget.themeNotifier)),
                        );
                      },
                      tooltip: 'Settings',
                    ),
                  ],
                ),
              ),
              // Profile Button
              Positioned(
                top: 16,
                left: 16,
                child: _buildGlassButton(
                  icon: Icons.person,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ProfileScreen()),
                    );
                  },
                  tooltip: 'Profile',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else if (hour < 21) {
      return 'Good Evening';
    } else {
      return 'Good Night';
    }
  }

  IconData _getGreetingIcon() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return Icons.wb_sunny;
    } else if (hour < 17) {
      return Icons.wb_sunny_outlined;
    } else if (hour < 21) {
      return Icons.nights_stay;
    } else {
      return Icons.nightlight;
    }
  }

  Widget _buildFeatureCard(IconData icon, String label, bool isDark, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSecureFeatures(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF00A758), Color(0xFF00B460)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.security, size: 48, color: Colors.white),
              ),
              SizedBox(height: 20),
              Text(
                '🔒 Bank-Grade Security',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 20),
              _buildSecureFeature('🛡️', '256-bit Encryption', 'Military-grade encryption protects all your data'),
              _buildSecureFeature('👆', 'Biometric Login', 'Fingerprint & Face ID authentication'),
              _buildSecureFeature('🔐', 'Two-Factor Auth', 'Extra layer of security with 2FA'),
              _buildSecureFeature('🔔', 'Real-time Alerts', 'Instant notifications for all transactions'),
              _buildSecureFeature('🚫', 'Fraud Protection', '24/7 monitoring for suspicious activity'),
              _buildSecureFeature('💳', 'Secure Payments', 'PCI-DSS compliant payment processing'),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Color(0xFF00A758),
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('Got It!', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFastFeatures(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade600, Colors.blue.shade400],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.speed, size: 48, color: Colors.white),
              ),
              SizedBox(height: 20),
              Text(
                '⚡ Lightning Fast',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 20),
              _buildSecureFeature('🚀', 'Instant Transfers', 'Send money in seconds, not days'),
              _buildSecureFeature('💨', 'Quick Payments', 'Pay bills with just a few taps'),
              _buildSecureFeature('📱', 'Smart Interface', 'Intuitive design for effortless banking'),
              _buildSecureFeature('🔄', 'Real-time Updates', 'See transactions instantly'),
              _buildSecureFeature('💳', 'Fast Card Access', 'Add cards to wallet in seconds'),
              _buildSecureFeature('📊', 'Quick Insights', 'Instant spending analytics'),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.blue.shade600,
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('Awesome!', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _show247Features(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.orange.shade600, Colors.orange.shade400],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.support_agent, size: 48, color: Colors.white),
              ),
              SizedBox(height: 20),
              Text(
                '🌟 Always Available',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 20),
              _buildSecureFeature('📞', 'Live Support', 'Talk to experts anytime, anywhere'),
              _buildSecureFeature('💬', 'Chat Support', 'Instant help through in-app chat'),
              _buildSecureFeature('📧', 'Email Support', 'Detailed responses within 2 hours'),
              _buildSecureFeature('🌍', 'Global Access', 'Bank from anywhere in the world'),
              _buildSecureFeature('🔓', 'No Downtime', 'Services available 365 days'),
              _buildSecureFeature('🆘', 'Emergency Help', 'Freeze cards instantly if needed'),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.orange.shade600,
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('Great!', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSecureFeature(String emoji, String title, String description) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: TextStyle(fontSize: 24)),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassButton({required IconData icon, required VoidCallback onPressed, required String tooltip}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white),
        onPressed: onPressed,
        tooltip: tooltip,
      ),
    );
  }
}

class AccountListScreen extends StatefulWidget {
  final ThemeNotifier themeNotifier;
  
  AccountListScreen({required this.themeNotifier});
  
  @override
  State<AccountListScreen> createState() => _AccountListScreenState();
}

class _AccountListScreenState extends State<AccountListScreen> {
  late Future<List<Account>> _accountsFuture;
  late Future<Map<String, List<TransactionItem>>> _txFuture;

  @override
  void initState() {
    super.initState();
    _accountsFuture = DataRepository.loadAccounts();
    _txFuture = DataRepository.loadTransactionsByType();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return FutureBuilder<List<Account>>(
      future: _accountsFuture,
      builder: (context, snapAcc) {
        if (!snapAcc.hasData) {
          return Scaffold(
            appBar: AppBar(
              title: Text('My Accounts', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFF00A758)),
                  SizedBox(height: 20),
                  Text('Loading your accounts...', style: TextStyle(fontSize: 16)),
                ],
              ),
            ),
          );
        }
        final accounts = snapAcc.data!;
        return Scaffold(
          backgroundColor: isDark ? Color(0xFF121212) : Color(0xFFF5F5F7),
          appBar: AppBar(
            title: Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'TD',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Text('My Accounts', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
              ],
            ),
            elevation: 0,
            actions: [
              IconButton(
                icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                onPressed: () => widget.themeNotifier.toggleTheme(),
                tooltip: isDark ? 'Light Mode' : 'Dark Mode',
              ),
              IconButton(
                icon: Stack(
                  children: [
                    Icon(Icons.notifications_outlined),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: BoxConstraints(minWidth: 8, minHeight: 8),
                      ),
                    ),
                  ],
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('No new notifications'),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                },
                tooltip: 'Notifications',
              ),
              IconButton(
                icon: Icon(Icons.more_vert),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => SettingsScreen(themeNotifier: widget.themeNotifier)),
                  );
                },
                tooltip: 'More',
              ),
            ],
          ),
          body: Column(
            children: [
              // Premium Header Card
              Container(
                margin: EdgeInsets.all(20),
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark 
                      ? [Color(0xFF004225), Color(0xFF006B3F), Color(0xFF008C52)]
                      : [Color(0xFF00A758), Color(0xFF00B460), Color(0xFF5DD39E)],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: (isDark ? Color(0xFF004225) : Color(0xFF00A758)).withOpacity(0.5),
                      blurRadius: 25,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Balance',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              '\$${_calculateTotalBalance(accounts).toStringAsFixed(2)}',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 42,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(Icons.account_balance_wallet, color: Colors.white, size: 32),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Row(
                      children: [
                        _buildQuickStat('Accounts', accounts.length.toString(), Icons.credit_card),
                        SizedBox(width: 20),
                        _buildQuickStat('Active', accounts.length.toString(), Icons.check_circle),
                      ],
                    ),
                  ],
                ),
              ),
              // Accounts Section Header
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'My Accounts',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.swap_vert, size: 18),
                      label: Text('Sort'),
                      style: TextButton.styleFrom(
                        foregroundColor: Color(0xFF00A758),
                      ),
                    ),
                  ],
                ),
              ),
              // Accounts List with Beautiful Cards
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  itemCount: accounts.length,
                  itemBuilder: (context, i) {
                    final acc = accounts[i];
                    final icon = _getAccountIcon(acc.type);
                    final color = _getAccountColor(acc.type);
                    final isPositive = acc.balance >= 0;
                    
                    return TweenAnimationBuilder(
                      duration: Duration(milliseconds: 300 + (i * 100)),
                      tween: Tween<double>(begin: 0, end: 1),
                      builder: (context, double value, child) {
                        return Transform.scale(
                          scale: value,
                          child: Opacity(
                            opacity: value,
                            child: Container(
                              margin: EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: isDark
                                    ? [Color(0xFF1E1E1E), Color(0xFF2C2C2C)]
                                    : [Colors.white, color.withOpacity(0.03)],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: color.withOpacity(0.2),
                                    blurRadius: 15,
                                    offset: Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () async {
                                    final txMap = await _txFuture;
                                    final txs = txMap[acc.type] ?? [];
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => TransactionsScreen(account: acc, transactions: txs),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(20),
                                  child: Padding(
                                    padding: EdgeInsets.all(20),
                                    child: Row(
                                      children: [
                                        // Account Icon with Gradient
                                        Container(
                                          padding: EdgeInsets.all(14),
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [color, color.withOpacity(0.7)],
                                            ),
                                            borderRadius: BorderRadius.circular(16),
                                            boxShadow: [
                                              BoxShadow(
                                                color: color.withOpacity(0.3),
                                                blurRadius: 8,
                                                offset: Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: Icon(icon, color: Colors.white, size: 30),
                                        ),
                                        SizedBox(width: 16),
                                        // Account Info
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                acc.type,
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: isDark ? Colors.white : Colors.black87,
                                                ),
                                              ),
                                              SizedBox(height: 6),
                                              Row(
                                                children: [
                                                  Icon(Icons.credit_card, size: 14, color: Colors.grey[600]),
                                                  SizedBox(width: 6),
                                                  Text(
                                                    acc.accountNumber,
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: Colors.grey[600],
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        // Balance and Arrow
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              '\$${acc.balance.toStringAsFixed(2)}',
                                              style: TextStyle(
                                                fontSize: 22,
                                                fontWeight: FontWeight.bold,
                                                color: acc.balance >= 0 ? Colors.green[600] : Colors.red[600],
                                              ),
                                            ),
                                            SizedBox(height: 6),
                                            Container(
                                              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: color.withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    'Tap to View',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: color,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                  SizedBox(width: 4),
                                                  Icon(Icons.arrow_forward_ios, size: 10, color: color),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickStat(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  double _calculateTotalBalance(List<Account> accounts) {
    return accounts.fold(0.0, (sum, acc) => sum + acc.balance);
  }

  IconData _getAccountIcon(String type) {
    if (type.contains('Chequ') || type.contains('Check')) return Icons.account_balance_wallet;
    if (type.contains('Saving')) return Icons.savings;
    if (type.contains('Credit')) return Icons.credit_card;
    return Icons.account_balance;
  }

  Color _getAccountColor(String type) {
    if (type.contains('Chequ') || type.contains('Check')) return Color(0xFF00A758);
    if (type.contains('Saving')) return Color(0xFF00B460);
    if (type.contains('Credit')) return Colors.orange[700]!;
    return Color(0xFF00A758);
  }
}

class TransactionsScreen extends StatelessWidget {
  final Account account;
  final List<TransactionItem> transactions;
  TransactionsScreen({required this.account, required this.transactions});

  String _fmtDate(DateTime d) => DateFormat.yMMMd().format(d);
  String _fmtTime(DateTime d) => DateFormat.jm().format(d);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = _getAccountColor(account.type);
    final sortedTransactions = List<TransactionItem>.from(transactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    
    return Scaffold(
      backgroundColor: isDark ? Color(0xFF121212) : Color(0xFFF5F5F7),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(account.type, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            Text(
              '${transactions.length} Transactions',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Search feature coming soon!'),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.more_vert),
            onPressed: () {
              _showOptionsBottomSheet(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Premium Account Balance Card
          Container(
            width: double.infinity,
            margin: EdgeInsets.fromLTRB(20, 10, 20, 20),
            padding: EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color, color.withOpacity(0.8), color.withOpacity(0.6)],
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.4),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Available Balance',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          '\$${account.balance.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(_getAccountIcon(account.type), color: Colors.white, size: 36),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Divider(color: Colors.white.withOpacity(0.3), thickness: 1),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.credit_card, color: Colors.white.withOpacity(0.9), size: 18),
                        SizedBox(width: 8),
                        Text(
                          account.accountNumber,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'ACTIVE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Transactions Header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.receipt_long, color: color, size: 20),
                    ),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Transaction History',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        Text(
                          '${transactions.length} transactions',
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Transactions List
          Expanded(
            child: transactions.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: EdgeInsets.all(30),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.receipt_long, size: 60, color: Colors.grey[400]),
                        ),
                        SizedBox(height: 20),
                        Text(
                          'No Transactions Yet',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white70 : Colors.grey[700],
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Your transactions will appear here',
                          style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    itemCount: transactions.length,
                    itemBuilder: (context, i) {
                      final t = transactions[i];
                      final amt = t.amount;
                      final isCredit = amt > 0;
                      
                      return TweenAnimationBuilder(
                        duration: Duration(milliseconds: 300 + (i * 50)),
                        tween: Tween<double>(begin: 0, end: 1),
                        builder: (context, double value, child) {
                          return Transform.translate(
                            offset: Offset(0, 20 * (1 - value)),
                            child: Opacity(
                              opacity: value,
                              child: Container(
                                margin: EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: isDark ? Color(0xFF1E1E1E) : Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(
                                      color: (isCredit ? Colors.green : Colors.red).withOpacity(0.08),
                                      blurRadius: 12,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ListTile(
                                  contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                                  leading: Container(
                                    padding: EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: isCredit 
                                          ? [Colors.green[400]!, Colors.green[600]!]
                                          : [Colors.red[400]!, Colors.red[600]!],
                                      ),
                                      borderRadius: BorderRadius.circular(14),
                                      boxShadow: [
                                        BoxShadow(
                                          color: (isCredit ? Colors.green : Colors.red).withOpacity(0.3),
                                          blurRadius: 8,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                  ),
                                  title: Text(
                                    t.description,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: EdgeInsets.only(top: 6),
                                    child: Row(
                                      children: [
                                        Icon(Icons.calendar_today, size: 12, color: Colors.grey[600]),
                                        SizedBox(width: 4),
                                        Text(
                                          _fmtDate(t.date),
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        (isCredit ? '+' : '-') + ' \$${amt.abs().toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                          color: isCredit ? Colors.green[600] : Colors.red[600],
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Container(
                                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: (isCredit ? Colors.green : Colors.red).withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          isCredit ? 'Credit' : 'Debit',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: isCredit ? Colors.green[700] : Colors.red[700],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  onTap: () => _showTransactionDetails(context, t, account, isCredit),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showOptionsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.file_download, color: Color(0xFF00A758)),
              title: Text('Download Statement'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Statement downloaded!')),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.share, color: Color(0xFF00A758)),
              title: Text('Share'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Share feature coming soon!')),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.print, color: Color(0xFF00A758)),
              title: Text('Print'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Print feature coming soon!')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  IconData _getAccountIcon(String type) {
    if (type.contains('Chequ') || type.contains('Check')) return Icons.account_balance_wallet;
    if (type.contains('Saving')) return Icons.savings;
    if (type.contains('Credit')) return Icons.credit_card;
    return Icons.account_balance;
  }

  Color _getAccountColor(String type) {
    if (type.contains('Chequ') || type.contains('Check')) return Color(0xFF00A758);
    if (type.contains('Saving')) return Color(0xFF00B460);
    if (type.contains('Credit')) return Colors.orange[700]!;
    return Color(0xFF00A758);
  }

  void _showTransactionDetails(BuildContext context, TransactionItem transaction, Account account, bool isCredit) {
    final color = _getAccountColor(account.type);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Generate realistic transaction details
    final transactionId = 'TXN${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
    final referenceNumber = 'REF${(transaction.date.hashCode.abs() % 1000000).toString().padLeft(6, '0')}';
    final transactionTime = '${(transaction.date.hour + 8) % 24}:${(transaction.date.minute + 15) % 60}';
    final category = _getTransactionCategory(transaction.description);
    final paymentMethod = isCredit ? 'Direct Deposit' : 'Debit Card';
    final status = 'Completed';
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: isDark ? Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.all(24),
                  children: [
                    // Transaction Status Icon
                    Center(
                      child: Container(
                        padding: EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isCredit 
                              ? [Colors.green[400]!, Colors.green[600]!]
                              : [Colors.red[400]!, Colors.red[600]!],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: (isCredit ? Colors.green : Colors.red).withOpacity(0.4),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Icon(
                          isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                          color: Colors.white,
                          size: 48,
                        ),
                      ),
                    ),
                    SizedBox(height: 24),
                    
                    // Amount
                    Center(
                      child: Column(
                        children: [
                          Text(
                            isCredit ? 'Money Received' : 'Payment Sent',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            '${isCredit ? '+' : '-'}\$${transaction.amount.abs().toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: isCredit ? Colors.green[600] : Colors.red[600],
                            ),
                          ),
                          SizedBox(height: 8),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.green, width: 1.5),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_circle, color: Colors.green, size: 16),
                                SizedBox(width: 6),
                                Text(
                                  status.toUpperCase(),
                                  style: TextStyle(
                                    color: Colors.green[700],
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 32),
                    
                    // Transaction Details Card
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? Color(0xFF2A2A2A) : Colors.grey[50],
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TRANSACTION DETAILS',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF00A758),
                              letterSpacing: 1,
                            ),
                          ),
                          SizedBox(height: 20),
                          _buildDetailRow(Icons.description, 'Description', transaction.description, isDark),
                          _buildDetailRow(Icons.category, 'Category', category, isDark),
                          _buildDetailRow(Icons.calendar_today, 'Date', _fmtDate(transaction.date), isDark),
                          _buildDetailRow(Icons.access_time, 'Time', transactionTime, isDark),
                          _buildDetailRow(Icons.payment, 'Payment Method', paymentMethod, isDark),
                          _buildDetailRow(Icons.account_balance, 'Account', '${account.type} ${account.accountNumber}', isDark),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),
                    
                    // Transaction ID Card
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? Color(0xFF2A2A2A) : Colors.grey[50],
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TRANSACTION IDENTIFIERS',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF00A758),
                              letterSpacing: 1,
                            ),
                          ),
                          SizedBox(height: 20),
                          _buildDetailRow(Icons.tag, 'Transaction ID', transactionId, isDark),
                          _buildDetailRow(Icons.qr_code, 'Reference Number', referenceNumber, isDark),
                        ],
                      ),
                    ),
                    SizedBox(height: 32),
                    
                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Receipt downloaded!')),
                              );
                            },
                            icon: Icon(Icons.download),
                            label: Text('Download'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Color(0xFF00A758),
                              side: BorderSide(color: Color(0xFF00A758)),
                              padding: EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Receipt shared!')),
                              );
                            },
                            icon: Icon(Icons.share),
                            label: Text('Share'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF00A758),
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Center(
                      child: TextButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Report submitted to customer support'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                        },
                        icon: Icon(Icons.report_problem, size: 18),
                        label: Text('Report an Issue'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, bool isDark) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Color(0xFF00A758).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: Color(0xFF00A758)),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getTransactionCategory(String description) {
    if (description.toLowerCase().contains('grocery') || description.toLowerCase().contains('store')) {
      return 'Groceries & Food';
    } else if (description.toLowerCase().contains('gas') || description.toLowerCase().contains('fuel')) {
      return 'Transportation';
    } else if (description.toLowerCase().contains('restaurant') || description.toLowerCase().contains('cafe')) {
      return 'Dining & Restaurants';
    } else if (description.toLowerCase().contains('salary') || description.toLowerCase().contains('payroll')) {
      return 'Income';
    } else if (description.toLowerCase().contains('transfer')) {
      return 'Money Transfer';
    } else if (description.toLowerCase().contains('electric') || description.toLowerCase().contains('utility')) {
      return 'Utilities & Bills';
    } else if (description.toLowerCase().contains('online') || description.toLowerCase().contains('purchase')) {
      return 'Online Shopping';
    } else if (description.toLowerCase().contains('subscription')) {
      return 'Subscriptions';
    } else {
      return 'General';
    }
  }
}

/* ---------- Settings Screen ---------- */
class SettingsScreen extends StatelessWidget {
  final ThemeNotifier themeNotifier;
  
  SettingsScreen({required this.themeNotifier});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Color(0xFF00A758).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.palette, color: Color(0xFF00A758)),
                  ),
                  title: Text('Appearance', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ),
                Divider(),
                SwitchListTile(
                  secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
                  title: Text('Dark Mode'),
                  subtitle: Text(isDark ? 'Dark theme enabled' : 'Light theme enabled'),
                  value: isDark,
                  onChanged: (value) {
                    themeNotifier.toggleTheme();
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.account_circle, color: Colors.blue.shade700),
                  ),
                  title: Text('Account', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.person_outline),
                  title: Text('Profile Settings'),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProfileScreen()));
                  },
                ),
                ListTile(
                  leading: Icon(Icons.security),
                  title: Text('Security & Privacy'),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => SecurityPrivacyScreen()));
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          
          // Bank Details Card
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Color(0xFF00A758).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.account_balance, color: Color(0xFF00A758)),
                  ),
                  title: Text('Bank Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.business, color: Color(0xFF00A758)),
                  title: Text('Bank Name'),
                  subtitle: Text('TD Bank Canada'),
                ),
                ListTile(
                  leading: Icon(Icons.location_on, color: Color(0xFF00A758)),
                  title: Text('Branch Location'),
                  subtitle: Text('Toronto Downtown, ON M5H 1H1'),
                ),
                ListTile(
                  leading: Icon(Icons.numbers, color: Color(0xFF00A758)),
                  title: Text('Transit Number'),
                  subtitle: Text('10402'),
                ),
                ListTile(
                  leading: Icon(Icons.qr_code_2, color: Color(0xFF00A758)),
                  title: Text('Institution Number'),
                  subtitle: Text('004'),
                ),
                ListTile(
                  leading: Icon(Icons.access_time, color: Color(0xFF00A758)),
                  title: Text('Account Opened'),
                  subtitle: Text('January 15, 2023'),
                ),
                ListTile(
                  leading: Icon(Icons.schedule, color: Color(0xFF00A758)),
                  title: Text('Banking Hours'),
                  subtitle: Text('Mon-Fri: 9:00 AM - 5:00 PM\nSat: 10:00 AM - 2:00 PM'),
                  isThreeLine: true,
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          
          // Digital Wallet Card
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.wallet, color: Colors.black87),
                  ),
                  title: Text('Digital Wallets', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ),
                Divider(),
                ListTile(
                  leading: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black, Colors.grey.shade800],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.apple, color: Colors.white, size: 24),
                  ),
                  title: Text('Apple Wallet', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('Add your TD cards to Apple Wallet'),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    _showAppleWalletDialog(context);
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.g_mobiledata, color: Colors.blue.shade700, size: 24),
                  ),
                  title: Text('Google Pay', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('Link your cards to Google Pay'),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Google Pay setup coming soon!')),
                    );
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.contactless, color: Colors.orange.shade700, size: 24),
                  ),
                  title: Text('Samsung Pay', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('Connect to Samsung Pay'),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Samsung Pay setup coming soon!')),
                    );
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Logged out successfully')));
            },
            icon: Icon(Icons.logout),
            label: Text('Logout'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade400,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  void _showAppleWalletDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black, Colors.grey.shade800],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.apple, color: Colors.white, size: 48),
              ),
              SizedBox(height: 20),
              Text(
                'Add to Apple Wallet',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Choose which cards you want to add to Apple Wallet for contactless payments',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 24),
              // Card Options
              _buildWalletCard('TD Chequing Card', '****1234', Colors.green),
              SizedBox(height: 12),
              _buildWalletCard('TD Credit Card', '****5678', Colors.orange),
              SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel'),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                Icon(Icons.check_circle, color: Colors.white),
                                SizedBox(width: 12),
                                Text('Cards added to Apple Wallet!'),
                              ],
                            ),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                      child: Text('Add Cards'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWalletCard(String cardName, String cardNumber, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.7)],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.credit_card, color: Colors.white, size: 28),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cardName,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  cardNumber,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.check_circle, color: Colors.white, size: 24),
        ],
      ),
    );
  }
}

/* ---------- Profile Screen ---------- */
class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Edit profile feature coming soon!')));
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF00A758), Color(0xFF5DD39E)]),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 70, color: Color(0xFF00A758)),
                  ),
                  SizedBox(height: 16),
                  Text('Ashanpreet Kaur', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                  SizedBox(height: 4),
                  Text('dhillonashan@gmail.com', style: TextStyle(fontSize: 16, color: Colors.white70)),
                ],
              ),
            ),
            SizedBox(height: 20),
            Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  Card(
                    child: ListTile(
                      leading: Icon(Icons.phone, color: Color(0xFF00A758)),
                      title: Text('Phone Number'),
                      subtitle: Text('+1 (555) 123-4567'),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      leading: Icon(Icons.location_on, color: Color(0xFF00A758)),
                      title: Text('Address'),
                      subtitle: Text('123 Main Street, New York, NY'),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      leading: Icon(Icons.badge, color: Color(0xFF00A758)),
                      title: Text('Customer ID'),
                      subtitle: Text('TD-2025-001234'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ---------- Security & Privacy Screen ---------- */
class SecurityPrivacyScreen extends StatefulWidget {
  @override
  _SecurityPrivacyScreenState createState() => _SecurityPrivacyScreenState();
}

class _SecurityPrivacyScreenState extends State<SecurityPrivacyScreen> {
  bool _biometricEnabled = true;
  bool _twoFactorEnabled = true;
  bool _notificationsEnabled = true;
  bool _dataEncryption = true;
  bool _autoLock = true;
  bool _transactionAlerts = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Security & Privacy', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          // Security Header
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF00A758), Color(0xFF00B460)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.security, color: Colors.white, size: 32),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Account is Secure',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'All security features enabled',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24),

          // Authentication Section
          _buildSectionHeader('Authentication', Icons.fingerprint),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(Icons.fingerprint, color: Color(0xFF00A758)),
                  title: Text('Biometric Login', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('Use fingerprint or face ID to login'),
                  value: _biometricEnabled,
                  activeColor: Color(0xFF00A758),
                  onChanged: (value) {
                    setState(() => _biometricEnabled = value);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(_biometricEnabled ? 'Biometric login enabled' : 'Biometric login disabled')),
                    );
                  },
                ),
                Divider(height: 1),
                SwitchListTile(
                  secondary: Icon(Icons.password, color: Color(0xFF00A758)),
                  title: Text('Two-Factor Authentication', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('Extra security with 2FA codes'),
                  value: _twoFactorEnabled,
                  activeColor: Color(0xFF00A758),
                  onChanged: (value) {
                    setState(() => _twoFactorEnabled = value);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(_twoFactorEnabled ? '2FA enabled' : '2FA disabled')),
                    );
                  },
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.lock_reset, color: Color(0xFF00A758)),
                  title: Text('Change PIN', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('Update your security PIN'),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    _showChangePinDialog(context);
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 24),

          // Privacy Section
          _buildSectionHeader('Privacy', Icons.privacy_tip),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(Icons.shield, color: Color(0xFF00A758)),
                  title: Text('Data Encryption', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('Encrypt all your banking data'),
                  value: _dataEncryption,
                  activeColor: Color(0xFF00A758),
                  onChanged: (value) {
                    setState(() => _dataEncryption = value);
                  },
                ),
                Divider(height: 1),
                SwitchListTile(
                  secondary: Icon(Icons.lock_clock, color: Color(0xFF00A758)),
                  title: Text('Auto-Lock', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('Lock app after 2 minutes of inactivity'),
                  value: _autoLock,
                  activeColor: Color(0xFF00A758),
                  onChanged: (value) {
                    setState(() => _autoLock = value);
                  },
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.history, color: Color(0xFF00A758)),
                  title: Text('Login History', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('View your recent login activity'),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    _showLoginHistory(context);
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 24),

          // Notifications & Alerts
          _buildSectionHeader('Notifications & Alerts', Icons.notifications_active),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(Icons.notifications, color: Color(0xFF00A758)),
                  title: Text('Push Notifications', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('Receive security alerts'),
                  value: _notificationsEnabled,
                  activeColor: Color(0xFF00A758),
                  onChanged: (value) {
                    setState(() => _notificationsEnabled = value);
                  },
                ),
                Divider(height: 1),
                SwitchListTile(
                  secondary: Icon(Icons.payment, color: Color(0xFF00A758)),
                  title: Text('Transaction Alerts', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('Get notified of all transactions'),
                  value: _transactionAlerts,
                  activeColor: Color(0xFF00A758),
                  onChanged: (value) {
                    setState(() => _transactionAlerts = value);
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 24),

          // Account Security Actions
          _buildSectionHeader('Account Security', Icons.admin_panel_settings),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.block, color: Colors.orange.shade700),
                  title: Text('Blocked Accounts', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('Manage blocked contacts'),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('No blocked accounts')),
                    );
                  },
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.devices, color: Color(0xFF00A758)),
                  title: Text('Trusted Devices', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('Manage devices that can access your account'),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    _showTrustedDevices(context);
                  },
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.report_problem, color: Colors.red.shade700),
                  title: Text('Report Suspicious Activity', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('Alert us about security concerns'),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    _showReportDialog(context);
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12, left: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Color(0xFF00A758)),
          SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00A758),
            ),
          ),
        ],
      ),
    );
  }

  void _showChangePinDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.lock_reset, color: Color(0xFF00A758)),
            SizedBox(width: 12),
            Text('Change PIN'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Current PIN',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock_outline),
              ),
              keyboardType: TextInputType.number,
              maxLength: 4,
            ),
            SizedBox(height: 16),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'New PIN',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
              keyboardType: TextInputType.number,
              maxLength: 4,
            ),
            SizedBox(height: 16),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Confirm New PIN',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
              keyboardType: TextInputType.number,
              maxLength: 4,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('PIN changed successfully!')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF00A758)),
            child: Text('Update PIN'),
          ),
        ],
      ),
    );
  }

  void _showLoginHistory(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.history, color: Color(0xFF00A758)),
                SizedBox(width: 12),
                Text(
                  'Login History',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: 20),
            _buildLoginHistoryItem('Windows PC', 'Nov 11, 2025 - 10:30 AM', Icons.computer, true),
            _buildLoginHistoryItem('iPhone 14', 'Nov 10, 2025 - 6:45 PM', Icons.phone_iphone, false),
            _buildLoginHistoryItem('Windows PC', 'Nov 9, 2025 - 2:15 PM', Icons.computer, false),
            _buildLoginHistoryItem('Android', 'Nov 8, 2025 - 11:20 AM', Icons.phone_android, false),
            SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Close', style: TextStyle(color: Color(0xFF00A758))),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginHistoryItem(String device, String time, IconData icon, bool current) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: current ? Color(0xFF00A758).withOpacity(0.1) : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: current ? Color(0xFF00A758) : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: current ? Color(0xFF00A758) : Colors.grey),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(device, style: TextStyle(fontWeight: FontWeight.w600)),
                Text(time, style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          if (current)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Color(0xFF00A758),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('Current', style: TextStyle(color: Colors.white, fontSize: 11)),
            ),
        ],
      ),
    );
  }

  void _showTrustedDevices(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.devices, color: Color(0xFF00A758)),
            SizedBox(width: 12),
            Text('Trusted Devices'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.computer, color: Color(0xFF00A758)),
              title: Text('Windows PC'),
              subtitle: Text('Last used today'),
              trailing: Icon(Icons.check_circle, color: Colors.green),
            ),
            ListTile(
              leading: Icon(Icons.phone_iphone, color: Color(0xFF00A758)),
              title: Text('iPhone 14'),
              subtitle: Text('Last used yesterday'),
              trailing: Icon(Icons.check_circle, color: Colors.green),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: TextStyle(color: Color(0xFF00A758))),
          ),
        ],
      ),
    );
  }

  void _showReportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.report_problem, color: Colors.red.shade700),
            SizedBox(width: 12),
            Text('Report Issue'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Describe the suspicious activity or security concern:'),
            SizedBox(height: 16),
            TextField(
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Enter details here...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Report submitted. Our team will review it shortly.'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: Text('Submit Report'),
          ),
        ],
      ),
    );
  }
}
