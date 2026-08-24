import 'package:flutter/material.dart';

class BottomNavController extends ChangeNotifier {
  int _currentIndex = 0;

  int get currentIndex => _currentIndex;

  void changeTab(int index) {
    if (_currentIndex == index) return;
    _currentIndex = index;
    notifyListeners();
  }

  void goHome() => changeTab(0);
  void goCategory() => changeTab(1);
  void goProfile() => changeTab(2);
  void goCart() => changeTab(3);
}
