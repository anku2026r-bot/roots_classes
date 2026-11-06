import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../widgets/app_card.dart';

class VideoQualityScreen extends StatefulWidget {
  final String currentQuality;

  const VideoQualityScreen({
    super.key,
    required this.currentQuality,
  });

  @override
  State<VideoQualityScreen> createState() => _VideoQualityScreenState();
}

class _VideoQualityScreenState extends State<VideoQualityScreen> {
  late String _selected;

  static const List<Map<String, String>> _options = [
    {
      'title': 'Auto (Recommended)',
      'desc': 'Adjusts automatically based on your network speed (consumes 150 - 600 MB/hr)',
      'value': 'Auto (Adapts to Speed)',
      'badge': 'Recommended',
    },
    {
      'title': 'Standard (480p)',
      'desc': 'Saves mobile data while keeping board text and equations clear (~250 MB/hr)',
      'value': 'Standard (480p - Saves Data)',
      'badge': 'Data Saver',
    },
    {
      'title': 'High (720p)',
      'desc': 'Crystal-clear lecture visuals and diagrams (~650 MB/hr)',
      'value': 'High (720p - Recommended)',
      'badge': 'HD',
    },
    {
      'title': 'Full HD (1080p)',
      'desc': 'Maximum classroom fidelity for large tablet or desktop displays (~1.4 GB/hr)',
      'value': 'Full HD (1080p)',
      'badge': 'Full HD',
    },
  ];

  @override
  void initState() {
    super.initState();
    _selected = widget.currentQuality;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Streaming Quality',
          style: context.title.copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Reset Preference',
            icon: const Icon(Icons.refresh_rounded),
            // Said "Refreshing quality preferences..." after a 350ms wait. It
            // only puts the choice back to the one already in use.
            onPressed: () {
              setState(() => _selected = widget.currentQuality);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Reset to your current quality.'),
                  duration: Duration(milliseconds: 900),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: context.colors.primary,
          onRefresh: () async {
            // Nothing to fetch here; a pull just resets the choice.
            if (mounted) setState(() => _selected = widget.currentQuality);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpace.xl),
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpace.lg),
              decoration: BoxDecoration(
                color: context.palette.primarySoft,
                borderRadius: AppRadii.lgAll,
                border: Border.all(
                  color: context.colors.primary.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.hd_rounded, color: AppColors.primary, size: 28),
                  const SizedBox(width: AppSpace.lg),
                  Expanded(
                    child: Text(
                      'Choose your default video playback resolution across all concept lectures and revision sessions.',
                      style: context.label.copyWith(
                        color: context.palette.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            Text(
              'Select Quality Level',
              style: context.body.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpace.md),
            ..._options.map((opt) {
              final isSelected = _selected.contains(opt['value']!.split(' ')[0]);
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.md),
                child: AppCard(
                  padding: EdgeInsets.zero,
                  color: context.palette.surface,
                  selected: isSelected,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.lg,
                      vertical: AppSpace.sm,
                    ),
                    leading: Radio<String>(
                      value: opt['value']!,
                      // ignore: deprecated_member_use
                      groupValue: _selected,
                      activeColor: AppColors.primary,
                      // ignore: deprecated_member_use
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selected = val);
                        }
                      },
                    ),
                    title: Row(
                      children: [
                        Flexible(
                          child: Text(
                            opt['title']!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.body.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: AppSpace.sm),
                        AppBadge(
                          label: opt['badge']!,
                          color: isSelected
                              ? context.colors.primary
                              : context.palette.textSecondary,
                        ),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: AppSpace.xs),
                      child: Text(
                        opt['desc']!,
                        style: context.caption,
                      ),
                    ),
                    onTap: () {
                      setState(() => _selected = opt['value']!);
                    },
                  ),
                ),
              );
            }),
            const SizedBox(height: AppSpace.xl),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: AppSpace.lg),
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadii.mdAll,
                ),
              ),
              onPressed: () {
                AppNavigator.pop(context, _selected);
              },
              child: Text(
                'Save Quality Preference',
                style: context.body.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
}
