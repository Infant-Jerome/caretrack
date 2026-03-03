import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';
import '../data/models/health_record.dart';
import '../data/repositories/health_record_repository.dart';

class RecordHealthScreen extends StatefulWidget {
  const RecordHealthScreen({super.key});

  @override
  State<RecordHealthScreen> createState() => _RecordHealthScreenState();
}

class _RecordHealthScreenState extends State<RecordHealthScreen> {
  final _sugarPreController = TextEditingController();
  final _sugarPostController = TextEditingController();
  final _bpSystolicController = TextEditingController();
  final _bpDiastolicController = TextEditingController();
  final _notesController = TextEditingController();
  final HealthRecordRepository _repository = HealthRecordRepository();

  @override
  void dispose() {
    _sugarPreController.dispose();
    _sugarPostController.dispose();
    _bpSystolicController.dispose();
    _bpDiastolicController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveRecord() async {
    final record = HealthRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      bloodSugarPre: _sugarPreController.text.isNotEmpty 
          ? double.tryParse(_sugarPreController.text) 
          : null,
      bloodSugarPost: _sugarPostController.text.isNotEmpty 
          ? double.tryParse(_sugarPostController.text) 
          : null,
      bloodPressureSystolic: _bpSystolicController.text.isNotEmpty 
          ? int.tryParse(_bpSystolicController.text) 
          : null,
      bloodPressureDiastolic: _bpDiastolicController.text.isNotEmpty 
          ? int.tryParse(_bpDiastolicController.text) 
          : null,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    await _repository.add(record);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Health record saved successfully')),
      );
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE, MMM d • h:mm a').format(now);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/home'),
        ),
        title: const Text('Record Health Data'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logging status
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.calendar_today,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Logging for',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        'Today, $dateStr',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Blood Sugar Section
            _buildSectionHeader(Icons.water_drop, 'Blood Sugar'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildInputCard('Pre-meal', 'mg/dL', _sugarPreController)),
                const SizedBox(width: 12),
                Expanded(child: _buildInputCard('Post-meal', 'mg/dL', _sugarPostController)),
              ],
            ),

            const SizedBox(height: 24),

            // Blood Pressure Section
            _buildSectionHeader(Icons.favorite, 'Blood Pressure'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildInputCard('Systolic', 'mmHg', _bpSystolicController)),
                const SizedBox(width: 12),
                Expanded(child: _buildInputCard('Diastolic', 'mmHg', _bpDiastolicController)),
              ],
            ),

            const SizedBox(height: 24),

            // Daily Notes
            _buildSectionHeader(Icons.note, 'Daily Notes'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
              ),
              child: TextField(
                controller: _notesController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'How are you feeling today? Any specific meals or activities?',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Save button
            CustomButton(
              text: 'Save Health Record',
              onPressed: _saveRecord,
              icon: const Icon(Icons.save),
            ),

            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppTheme.primaryColor, size: 18),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildInputCard(String label, String unit, TextEditingController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: const InputDecoration(
                    hintText: '-',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                ),
              ),
              Text(
                unit,
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 14,
                ),
              ),
            ],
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
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home, 'Home', false, () => context.go('/home')),
              _buildNavItem(Icons.track_changes, 'Record', true, () {}),
              _buildNavItem(Icons.insights, 'Insights', false, () {}),
              _buildNavItem(Icons.person, 'Profile', false, () {}),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.primaryColor.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isActive ? AppTheme.primaryColor : Colors.grey, size: 24),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: isActive ? AppTheme.primaryColor : Colors.grey, fontSize: 10, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
