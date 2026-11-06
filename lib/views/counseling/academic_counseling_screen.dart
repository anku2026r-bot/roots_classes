import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';

class AcademicCounselingScreen extends StatefulWidget {
  final String? initialStream;

  const AcademicCounselingScreen({
    super.key,
    this.initialStream,
  });

  @override
  State<AcademicCounselingScreen> createState() => _AcademicCounselingScreenState();
}

class _AcademicCounselingScreenState extends State<AcademicCounselingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  late String _selectedStream;
  String _selectedSlot = 'Morning (10:00 AM - 1:00 PM)';
  bool _isSubmitted = false;

  final List<String> _streams = [
    'Foundation (8-10)',
    'Medical (NEET)',
    'Engineering (JEE)',
    'Board Booster (10th/12th)',
    'RSAT 100% Scholarship Test',
  ];

  final List<String> _slots = [
    'Morning (10:00 AM - 1:00 PM)',
    'Afternoon (2:00 PM - 5:00 PM)',
    'Evening (5:00 PM - 7:30 PM)',
  ];

  @override
  void initState() {
    super.initState();
    _selectedStream = widget.initialStream ?? _streams.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Academic Counseling & RSAT'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => AppNavigator.pop(context),
        ),
        actions: [
          IconButton(
            tooltip: 'Reset / Refresh Form',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Refreshing counseling form...'), duration: Duration(milliseconds: 600)),
              );
              await Future.delayed(const Duration(milliseconds: 350));
              if (mounted) {
                setState(() {
                  _nameController.clear();
                  _phoneController.clear();
                  _emailController.clear();
                  _isSubmitted = false;
                });
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 350));
            if (mounted) {
              setState(() {
                _nameController.clear();
                _phoneController.clear();
                _emailController.clear();
                _isSubmitted = false;
              });
            }
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpace.xl),
            child: _isSubmitted ? _buildSuccessView() : _buildFormView(),
          ),
        ),
      ),
    );
  }

  Widget _buildFormView() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Container(
            padding: const EdgeInsets.all(AppSpace.lg),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: context.isDark
                    ? [const Color(0xFF1E3A8A), context.palette.background]
                    : const [AppColors.primary, Color(0xFF1D4ED8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: AppRadii.xlAll,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpace.md),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.school_rounded, color: Colors.white, size: 28),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '1-on-1 Academic Counseling',
                        style: context.subtitle.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        'Book a free session with Senior Faculty or apply for up to 100% RSAT Scholarship.',
                        style: context.caption.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xl),

          Text(
            'Student Full Name *',
            style: context.label.copyWith(fontSize: 14),
          ),
          const SizedBox(height: AppSpace.sm),
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              hintText: 'Enter student full name',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter name' : null,
          ),
          const SizedBox(height: AppSpace.lg),

          Text(
            'Mobile / WhatsApp Number *',
            style: context.label.copyWith(fontSize: 14),
          ),
          const SizedBox(height: AppSpace.sm),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              hintText: '10-digit mobile number',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Please enter phone';
              if (v.trim().length < 10) return 'Enter a valid 10-digit phone number';
              return null;
            },
          ),
          const SizedBox(height: AppSpace.lg),

          Text(
            'Email Address (Optional)',
            style: context.label.copyWith(fontSize: 14),
          ),
          const SizedBox(height: AppSpace.sm),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              hintText: 'student@example.com',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: AppSpace.lg),

          Text(
            'Target Course / Stream *',
            style: context.label.copyWith(fontSize: 14),
          ),
          const SizedBox(height: AppSpace.sm),
          DropdownButtonFormField<String>(
            initialValue: _selectedStream,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.menu_book_rounded),
            ),
            items: _streams.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _selectedStream = val);
            },
          ),
          const SizedBox(height: AppSpace.lg),

          Text(
            'Preferred Consultation Slot *',
            style: context.label.copyWith(fontSize: 14),
          ),
          const SizedBox(height: AppSpace.sm),
          DropdownButtonFormField<String>(
            initialValue: _selectedSlot,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.access_time_rounded),
            ),
            items: _slots.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _selectedSlot = val);
            },
          ),

          const SizedBox(height: AppSpace.xxl),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _handleSubmit,
              child: const Text('Submit Counseling Request'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: AppSpace.huge),
          Container(
            padding: const EdgeInsets.all(AppSpace.xl),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: AppColors.success,
              size: 64,
            ),
          ),
          const SizedBox(height: AppSpace.xl),
          Text(
            'Request Submitted Successfully!',
            textAlign: TextAlign.center,
            style: context.title,
          ),
          const SizedBox(height: AppSpace.md),
          Text(
            'Thank you, ${_nameController.text.trim()}!\nOur senior academic counselor will call you at ${_phoneController.text.trim()} during your preferred slot ($selectedSlotShort).',
            textAlign: TextAlign.center,
            style: context.bodyMuted,
          ),
          const SizedBox(height: AppSpace.xxl),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => AppNavigator.pop(context),
              child: const Text('Return to Home'),
            ),
          ),
        ],
      ),
    );
  }

  String get selectedSlotShort => _selectedSlot.split(' ')[0];
}
