import 'package:flutter/material.dart';

import 'models/analysis_response.dart';

import 'pages/dashboard_page.dart';
import 'pages/uploader_page.dart';
import 'pages/financial_analytics_page.dart';
import 'pages/stock_prediction_page.dart';
import 'pages/ai_advisor_page.dart';

import 'widgets/shared_widgets.dart';

void main() {
  runApp(const YabooKopiApp());
}

// ============================================================
// APP CONFIGURATION
// ============================================================

class YabooKopiApp extends StatelessWidget {
  const YabooKopiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yaboo Kopi - AI Inventory & Cashflow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF26A21)),
        useMaterial3: true,
      ),
      home: const MainNavigationScreen(),
    );
  }
}

// ============================================================
// MAIN NAVIGATION AND SHARED STATE
// ============================================================

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  // Satu sumber data untuk seluruh halaman.
  AnalysisResponse? _analysis;

  void _updateAnalysis(AnalysisResponse result) {
    setState(() {
      _analysis = result;
    });
  }

  Widget _buildSelectedPage() {
    switch (_selectedIndex) {
      case 0:
        return DashboardPage(analysis: _analysis);

      case 1:
        return UploaderPage(
          onAnalysisReady: _updateAnalysis,
          hasAnalysis: _analysis != null,
        );

      case 2:
        return FinancialAnalyticsPage(analysis: _analysis);

      case 3:
        return StockPredictionPage(analysis: _analysis);

      case 4:
        return AIAdvisorPage(analysis: _analysis);

      default:
        return DashboardPage(analysis: _analysis);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 76,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  'assets/images/yaboo_logo.jpeg',
                  width: 42,
                  height: 42,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.coffee, color: primaryColor);
                  },
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Yaboo Kopi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'ANALYTICS PLATFORM',
                    style: TextStyle(
                      fontSize: 9,
                      color: Colors.white,
                      letterSpacing: 0.7,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(
              Icons.notifications_none,
              color: Colors.white,
              size: 24,
            ),
          ),
        ],
      ),
      body: _buildSelectedPage(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFFCEFE5),
        elevation: 3,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.upload_file_outlined),
            selectedIcon: Icon(Icons.upload_file),
            label: 'Upload',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Analitik',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Prediksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.smart_toy_outlined),
            selectedIcon: Icon(Icons.smart_toy),
            label: 'AI Advisor',
          ),
        ],
      ),
    );
  }
}
