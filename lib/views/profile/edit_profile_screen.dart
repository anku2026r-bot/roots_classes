import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../../core/utils/validators.dart';
import '../../models/user_model.dart';
import '../widgets/custom_button.dart';

class EditProfileScreen extends StatefulWidget {
  final UserModel? user;

  const EditProfileScreen({super.key, this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // The same choices as on sign-up, so what was picked there is found here.
  static const _classes = ['9th', '10th', '11th', '12th', 'Dropper'];
  static const _courses = [
    'NEET',
    'JEE (Main + Adv)',
    'CUET',
    'Foundation',
    'CBSE Board',
  ];
  static const _genders = ['Male', 'Female', 'Other'];

  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user?.name);
  late final _phone = TextEditingController(text: widget.user?.phone);
  late final _address = TextEditingController(text: widget.user?.address);
  late DateTime? _dob = DateTime.tryParse(widget.user?.dateofBirth ?? '');
  late String? _class = _known(widget.user?.currentClass, _classes);
  late String? _course = _known(widget.user?.interestedCourse, _courses);
  late String? _gender = _known(widget.user?.gender, _genders);
  bool _isSaving = false;

  /// The account's own value, in our spelling when only the capitals differ
  /// ("male" and "Male"). A value we do not offer is kept as it is.
  static String? _known(String? value, List<String> options) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    return options.firstWhere(
      (o) => o.toLowerCase() == v.toLowerCase(),
      orElse: () => v,
    );
  }

  static String _iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 16),
      firstDate: DateTime(1950),
      lastDate: now,
      helpText: 'Date of birth',
    );
    if (picked != null && mounted) setState(() => _dob = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);

    final auth = context.read<AuthController>();
    final saved = await auth.updateProfile(
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
      dateofBirth: _dob == null ? null : _iso(_dob!),
      currentClass: _class,
      gender: _gender,
      interestedCourse: _course,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Profile saved.'
              : auth.errorMessage ?? 'Could not save your profile.',
        ),
        backgroundColor: saved ? AppColors.success : AppColors.error,
      ),
    );
    if (saved) AppNavigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpace.lg),
          children: [
            _Labelled(
              label: 'Full name',
              child: TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                validator: Validators.validateFullName,
              ),
            ),
            _Labelled(
              label: 'Mobile number',
              child: TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                validator: Validators.validatePhone,
              ),
            ),
            _choice(
              label: 'Class',
              value: _class,
              options: _classes,
              onChanged: (v) => _class = v,
            ),
            _choice(
              label: 'Preparing for',
              value: _course,
              options: _courses,
              onChanged: (v) => _course = v,
            ),
            _choice(
              label: 'Gender (optional)',
              value: _gender,
              options: _genders,
              onChanged: (v) => _gender = v,
            ),
            _Labelled(
              label: 'Date of birth (optional)',
              child: InkWell(
                onTap: _pickDob,
                borderRadius: AppRadii.mdAll,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    suffixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                  ),
                  child: Text(
                    _dob == null
                        ? 'Choose a date'
                        : '${_dob!.day}/${_dob!.month}/${_dob!.year}',
                    style: _dob == null ? context.bodyMuted : context.body,
                  ),
                ),
              ),
            ),
            _Labelled(
              label: 'Address (optional)',
              child: TextFormField(
                controller: _address,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        // Keeps the button above the keyboard.
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.palette.surface,
            border: Border(top: BorderSide(color: context.palette.border)),
          ),
          child: SafeArea(
            minimum: const EdgeInsets.all(AppSpace.md),
            child: CustomButton(
              text: 'Save',
              height: AppSizes.button,
              isLoading: _isSaving,
              onPressed: _save,
            ),
          ),
        ),
      ),
    );
  }

  Widget _choice({
    required String label,
    required String? value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return _Labelled(
      label: label,
      child: DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        hint: const Text('Choose'),
        borderRadius: AppRadii.mdAll,
        style: context.body,
        items: [
          for (final o in {...options, ?value})
            DropdownMenuItem(value: o, child: Text(o)),
        ],
        onChanged: onChanged,
      ),
    );
  }
}

class _Labelled extends StatelessWidget {
  final String label;
  final Widget child;

  const _Labelled({required this.label, required this.child});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: context.label.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            child,
          ],
        ),
      );
}
