import 'package:flutter/material.dart';
import 'package:flutter_application_1/views/feed_stock_view.dart';
import 'dashboard_view.dart';
import 'young_batches_view.dart';
import 'vaccines_view.dart';
import 'workers_tasks_view.dart'; // استيراد شاشة العمال الحية الجديدة

class MainNavigationView extends StatefulWidget {
  const MainNavigationView({super.key});

  @override
  State<MainNavigationView> createState() => _MainNavigationViewState();
}

class _MainNavigationViewState extends State<MainNavigationView> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardView(),        
    const YouthLoftView(),     
    const VaccinesView(),         
    const FeedStockView(),        
    const WorkersTasksView(),     // تم ربطها هنا بنجاح لتعرض من الفايربيز مباشرة
  ];

  String _getAppBarTitle() {
    switch (_selectedIndex) {
      case 0: return 'عنبر العيون الأساسي';
      case 1: return 'عنبر الشبابات والإحلال';
      case 2: return 'بروتوكولات التحصين والأمن الحيوي';
      case 3: return 'إدارة المخازن وحصص الأعلاف';
      case 4: return 'سجل تكليفات ومهام العمال';
      default: return 'نظام إدارة المزرعة';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1F26),
      appBar: AppBar(
        title: Text(_getAppBarTitle(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
        centerTitle: true,
        backgroundColor: const Color(0xFF1A1F26),
        elevation: 0,
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFF222831), width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: const Color(0xFF1A1F26),
          selectedItemColor: const Color(0xFFD4AF37), 
          unselectedItemColor: Colors.grey[500],
          selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          elevation: 8,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: 'عنبر العيون'),
            BottomNavigationBarItem(icon: Icon(Icons.group_work_rounded), label: 'عنبر الشبابات'),
            BottomNavigationBarItem(icon: Icon(Icons.health_and_safety_rounded), label: 'التحصينات'),
            BottomNavigationBarItem(icon: Icon(Icons.warehouse_rounded), label: 'المخازن والأعلاف'),
            BottomNavigationBarItem(icon: Icon(Icons.assignment_ind_rounded), label: 'مهام العمال'),
          ],
        ),
      ),
    );
  }
}