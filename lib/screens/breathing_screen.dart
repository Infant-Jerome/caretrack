import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';

class BreathingScreen extends StatefulWidget {
  const BreathingScreen({super.key});

  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen> {
  bool _isRunning = false;
  bool _isInhaling = true;
  int _remainingSeconds = 300; // Default 5 minutes - adjustable
  int _totalSeconds = 300;
  Timer? _timer;
  
  // User's selected duration in minutes
  int _selectedMinutes = 5;

  @override
  void initState() {
    super.initState();
    _loadDuration();
  }

  Future<void> _loadDuration() async {
    try {
      final box = await Hive.openBox('settings');
      final saved = box.get('breathingDuration', defaultValue: 5);
      setState(() {
        _selectedMinutes = saved;
        _totalSeconds = saved * 60;
        _remainingSeconds = _totalSeconds;
      });
    } catch (e) {
      // Use defaults
    }
  }

  Future<void> _saveDuration(int minutes) async {
    try {
      final box = await Hive.openBox('settings');
      await box.put('breathingDuration', minutes);
    } catch (e) {
      // Ignore
    }
  }

  void _selectDuration() async {
    final result = await showDialog<int>(
      context: context,
      builder: (context) => _DurationPickerDialog(initialMinutes: _selectedMinutes),
    );
    
    if (result != null) {
      setState(() {
        _selectedMinutes = result;
        _totalSeconds = result * 60;
        _remainingSeconds = _totalSeconds;
      });
      _saveDuration(result);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    setState(() {
      _isRunning = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
          // Switch between inhale/exhale every 5 seconds
          if (_remainingSeconds % 10 < 5) {
            _isInhaling = true;
          } else {
            _isInhaling = false;
          }
        });
      } else {
        _stopTimer();
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _totalSeconds;
    });
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Text(
                    'Breathing',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Timer - tappable for duration
                    GestureDetector(
                      onTap: _isRunning ? null : _selectDuration,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 260,
                            height: 260,
                            child: CustomPaint(
                              painter: _BreathingProgressPainter(
                                progress: _isRunning ? (_totalSeconds - _remainingSeconds) / _totalSeconds : 0,
                                isInhaling: _isInhaling,
                              ),
                            ),
                          ),
                          Column(
                            children: [
                              Text(
                                _isInhaling ? 'INHALE...' : 'EXHALE...',
                                style: const TextStyle(
                                  color: AppTheme.primaryColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 4,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _formatTime(_remainingSeconds),
                                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _isRunning ? 'Remaining' : 'Tap to change duration',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Message
                    Text(
                      'Take a deep breath and relax.',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Focus on your breathing rhythm to reduce stress.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Start button
                    CustomButton(
                      text: _isRunning ? 'Stop Session' : 'Start Breathing',
                      onPressed: _isRunning ? _stopTimer : _startTimer,
                      icon: Icon(_isRunning ? Icons.stop : Icons.play_arrow),
                    ),

                    const SizedBox(height: 32),

                    // Stats - empty state (no static data)
                    Row(
                      children: [
                        Expanded(child: _buildStatCard(Icons.waves, '--', 'BREATHS', Colors.blue.shade50)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildStatCard(Icons.favorite, '--', 'AVG HR', Colors.pink.shade50)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildStatCard(Icons.timer, '$_selectedMinutes min', 'DURATION', Colors.green.shade50)),
                      ],
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildStatCard(IconData icon, String value, String label, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.primaryColor),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).bottomNavigationBarTheme.backgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            context.go('/home');
          } else if (index == 1) {
            // Already here
          } else if (index == 2) {
            context.go('/settings');
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.air),
            label: 'Breath',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class _DurationPickerDialog extends StatefulWidget {
  final int initialMinutes;

  const _DurationPickerDialog({required this.initialMinutes});

  @override
  State<_DurationPickerDialog> createState() => _DurationPickerDialogState();
}

class _DurationPickerDialogState extends State<_DurationPickerDialog> {
  late int _selectedMinutes;

  @override
  void initState() {
    super.initState();
    _selectedMinutes = widget.initialMinutes;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select Duration'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Slider(
            value: _selectedMinutes.toDouble(),
            min: 1,
            max: 30,
            divisions: 29,
            label: '$_selectedMinutes min',
            onChanged: (value) {
              setState(() {
                _selectedMinutes = value.round();
              });
            },
          ),
          Text(
            '$_selectedMinutes minutes',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _selectedMinutes),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _BreathingProgressPainter extends CustomPainter {
  final double progress;
  final bool isInhaling;

  _BreathingProgressPainter({required this.progress, required this.isInhaling});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;

    // Background circle
    final backgroundPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.1)
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = isInhaling ? AppTheme.primaryColor : Colors.purple
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _BreathingProgressPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isInhaling != isInhaling;
  }
}
