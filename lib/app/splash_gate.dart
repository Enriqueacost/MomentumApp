import 'dart:async';

import 'package:flutter/material.dart';

import '../features/main_shell.dart';
import 'theme.dart';

class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  Timer? _timer;
  bool _showApp = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 1), () {
      if (mounted) setState(() => _showApp = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 360),
      child: _showApp ? const MainShell() : const _MomentumSplash(),
    );
  }
}

class _MomentumSplash extends StatelessWidget {
  const _MomentumSplash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: Colors.white,
              child: Icon(Icons.bolt, color: Colors.black, size: 36),
            ),
            SizedBox(height: 20),
            Text(
              'Momentum',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
            ),
            SizedBox(height: 8),
            Text(
              'Build your rhythm',
              style: TextStyle(color: MomentumTheme.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
