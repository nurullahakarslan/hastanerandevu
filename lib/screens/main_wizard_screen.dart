import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/appointment_provider.dart';
import 'steps/step1.dart';
import 'steps/step2.dart';
import 'steps/step3.dart';
import 'steps/step4.dart';
import 'steps/step5.dart';
import 'steps/step6.dart';

class MainWizardScreen extends StatefulWidget {
  const MainWizardScreen({super.key});

  @override
  _MainWizardScreenState createState() => _MainWizardScreenState();
}

class _MainWizardScreenState extends State<MainWizardScreen> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  void _nextStep() {
    if (_currentIndex < 5) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentIndex++);
    }
  }

  void _previousStep() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentIndex--);
    }
  }

  void _goToStep(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppointmentProvider>();
    if (provider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('MediBook Randevu'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Enhanced Stepper Tracker
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                )
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(6, (index) {
                bool isActive = _currentIndex >= index;
                bool isPast = _currentIndex > index;
                
                return Expanded(
                  child: Row(
                    children: [
                      // Step Circle
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isActive ? const Color(0xFF1E88E5) : Colors.grey.shade200,
                          boxShadow: isActive ? [
                             BoxShadow(color: const Color(0xFF1E88E5).withOpacity(0.4), blurRadius: 8, offset: const Offset(0,4))
                          ] : [],
                        ),
                        child: Center(
                          child: isPast 
                            ? const Icon(Icons.check, color: Colors.white, size: 18)
                            : Text(
                                '${index + 1}',
                                style: TextStyle(
                                  color: isActive ? Colors.white : Colors.grey.shade600,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                        ),
                      ),
                      // Line Connector
                      if (index != 5)
                        Expanded(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            height: 4,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: isPast ? const Color(0xFF1E88E5) : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(), // Disable swipe
              children: [
                Step1Screen(onNext: _nextStep),
                Step2Screen(onNext: _nextStep, onBack: _previousStep),
                Step3Screen(onNext: _nextStep, onBack: _previousStep),
                Step4Screen(onNext: _nextStep, onBack: _previousStep),
                Step5Screen(onNext: _nextStep, onBack: _previousStep),
                Step6Screen(onBack: _previousStep, onEdit: _goToStep),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
