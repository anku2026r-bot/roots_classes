import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';

class AskDoubtScreen extends StatefulWidget {
  final String? initialSubject;

  const AskDoubtScreen({super.key, this.initialSubject});

  @override
  State<AskDoubtScreen> createState() => _AskDoubtScreenState();
}

class _AskDoubtScreenState extends State<AskDoubtScreen> {
  final _formKey = GlobalKey<FormState>();
  final _topicController = TextEditingController();
  final _questionController = TextEditingController();
  late String _selectedSubject;
  bool _hasImageAttached = false;
  bool _isSubmitted = false;

  final List<String> _subjects = [
    'Physics (Mechanics, Optics & Electrodynamics)',
    'Chemistry (Organic, Inorganic & Physical)',
    'Mathematics (Calculus, Algebra & Geometry)',
    'Biology (Zoology & Botany)',
  ];

  @override
  void initState() {
    super.initState();
    _selectedSubject = widget.initialSubject ?? _subjects.first;
    if (!_subjects.contains(_selectedSubject)) _selectedSubject = _subjects.first;
  }

  @override
  void dispose() {
    _topicController.dispose();
    _questionController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitted = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ask a Doubt & Mentorship'),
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
                const SnackBar(content: Text('Refreshing doubt forum...'), duration: Duration(milliseconds: 600)),
              );
              await Future.delayed(const Duration(milliseconds: 350));
              if (mounted) {
                setState(() {
                  _topicController.clear();
                  _questionController.clear();
                  _hasImageAttached = false;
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
                _topicController.clear();
                _questionController.clear();
                _hasImageAttached = false;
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
    final palette = context.palette;
    final accent = context.colors.primary;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpace.lg),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: context.isDark
                    ? [palette.card, palette.background]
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
                  child: const Icon(Icons.question_answer_rounded, color: Colors.white, size: 26),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Instant Academic Doubt Counter',
                        style: context.subtitle.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        'Submit your questions or derivations. Our senior faculty answers within 24 hours with step-by-step video solutions.',
                        style: context.caption.copyWith(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xl),

          Text('Subject Domain *', style: context.label.copyWith(fontSize: 14)),
          const SizedBox(height: AppSpace.sm),
          DropdownButtonFormField<String>(
            initialValue: _selectedSubject,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.menu_book_rounded),
            ),
            items: _subjects
                .map((s) => DropdownMenuItem(
                      value: s,
                      child: Text(s, style: context.label),
                    ))
                .toList(),
            onChanged: (val) {
              if (val != null) setState(() => _selectedSubject = val);
            },
          ),
          const SizedBox(height: AppSpace.lg),

          Text('Chapter / Topic Name *', style: context.label.copyWith(fontSize: 14)),
          const SizedBox(height: AppSpace.sm),
          TextFormField(
            controller: _topicController,
            decoration: const InputDecoration(
              hintText: 'e.g. Rotational Mechanics, Aldehydes, Integration',
              prefixIcon: Icon(Icons.tag_rounded),
            ),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please specify chapter' : null,
          ),
          const SizedBox(height: AppSpace.lg),

          Text('Describe Your Doubt in Detail *', style: context.label.copyWith(fontSize: 14)),
          const SizedBox(height: AppSpace.sm),
          TextFormField(
            controller: _questionController,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText: 'Type your question, formula, or describe where you got stuck in the derivation...',
            ),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please describe your doubt' : null,
          ),
          const SizedBox(height: AppSpace.lg),

          // Attach Photo / Diagram Button
          InkWell(
            onTap: () {
              setState(() => _hasImageAttached = !_hasImageAttached);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(_hasImageAttached ? 'Question photo attached successfully!' : 'Photo removed.'),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
            borderRadius: AppRadii.mdAll,
            child: Container(
              padding: const EdgeInsets.all(AppSpace.md),
              decoration: BoxDecoration(
                color: _hasImageAttached
                    ? AppColors.success.withValues(alpha: 0.1)
                    : palette.inputFill,
                borderRadius: AppRadii.mdAll,
                border: Border.all(
                  color: _hasImageAttached ? AppColors.success : palette.border,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _hasImageAttached ? Icons.check_circle_rounded : Icons.add_photo_alternate_rounded,
                    color: _hasImageAttached ? AppColors.success : accent,
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _hasImageAttached ? 'Photo Attached (question_snapshot.jpg)' : 'Attach Question Snapshot / Handwritten Work',
                          style: context.label,
                        ),
                        Text(
                          'Upload photo of textbook problem or your rough calculation',
                          style: context.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.xxl),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _handleSubmit,
              child: const Text('Submit Doubt to Faculty'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpace.xl),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mark_email_read_rounded,
                color: AppColors.success,
                size: 64,
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            Text('Doubt Submitted!', style: context.title),
            const SizedBox(height: AppSpace.sm),
            Text(
              'Your doubt for ${_topicController.text.trim()} has been assigned to our faculty team.\nYou will receive a detailed solution and notification soon.',
              textAlign: TextAlign.center,
              style: context.bodyMuted,
            ),
            const SizedBox(height: AppSpace.xxl),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => AppNavigator.pop(context),
                child: const Text('Back to Dashboard'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
