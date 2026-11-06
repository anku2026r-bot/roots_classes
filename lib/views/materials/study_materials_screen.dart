import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../../models/class_model.dart';
import '../widgets/app_card.dart';
import '../widgets/empty_state.dart';

/// Free study materials.
///
/// This screen used to hold six PDFs written into the file by hand - "Physics
/// Formula Compendium 2025, 4.8 MB, 14.2k downloads", a Chemistry pack
/// "curated by Akash Sir", and four more - none of which exist. Download waited
/// 350 milliseconds and then said 'Downloaded "..." successfully! Saved to
/// offline storage.' No file was fetched and nothing was saved, so a student
/// who went looking in their Downloads folder found nothing.
///
/// The hardcoded list and the fake download are gone. The screen now shows
/// whatever [materials] it is given and an [EmptyState] when that is empty,
/// which is the case everywhere in the app today.
///
/// TODO(backend): materials have to come from the server. The app needs
/// `GET /student/study-materials` (id, title, fileType, fileSize, downloadUrl,
/// and a subject if the list is ever to be filtered by subject again), added to
/// `ApiConstants` and fetched through a service in `lib/services/`. Saving a
/// file to the phone also needs a package decision (opening the link in the
/// browser, or `dio` + `path_provider` to download into app storage); until
/// then the link is copied to the clipboard and nothing claims to have been
/// saved.
class StudyMaterialsScreen extends StatelessWidget {
  /// The materials to show. Empty until a route exists to load them - this
  /// screen never invents its own.
  final List<StudyMaterialModel> materials;

  const StudyMaterialsScreen({super.key, this.materials = const []});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Free Study Materials & DPP'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => AppNavigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: materials.isEmpty
            ? const EmptyState(
                icon: Icons.folder_open_rounded,
                title: 'No study materials yet',
                message: 'Roots Classes has not published any notes or practice '
                    'sheets to the app. Ask at the centre for the notes for '
                    'your batch.',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpace.lg),
                itemCount: materials.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpace.md),
                itemBuilder: (context, index) =>
                    _MaterialCard(material: materials[index]),
              ),
      ),
    );
  }
}

class _MaterialCard extends StatelessWidget {
  final StudyMaterialModel material;

  const _MaterialCard({required this.material});

  Future<void> _copyLink(BuildContext context) async {
    final link = material.downloadUrl;
    if (link == null || link.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: link));
    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'Link copied. Paste it into your browser to open the file - the app '
          'cannot save it to your phone yet.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final link = material.downloadUrl;
    final hasLink = link != null && link.isNotEmpty;
    final fileType = material.fileType.trim();
    // Empty means the server did not say how big the file is. Better to leave
    // the line out than to print "MB" with nothing in front of it, or to make
    // a size up the way the old screen did.
    final fileSize = material.fileSize.trim();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpace.md),
                decoration: BoxDecoration(
                  color: context.colors.primary.withValues(alpha: 0.12),
                  borderRadius: AppRadii.mdAll,
                ),
                child: Icon(
                  Icons.description_rounded,
                  color: context.colors.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      material.title,
                      style: context.body.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (fileSize.isNotEmpty) ...[
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        fileSize,
                        // A file size is a figure; tabular keeps it steady
                        // between rows.
                        style: context.caption.tabular,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          const Divider(height: 1),
          const SizedBox(height: AppSpace.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (fileType.isNotEmpty)
                AppBadge(label: fileType)
              else
                const SizedBox.shrink(),
              if (hasLink)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.md,
                      vertical: AppSpace.sm,
                    ),
                  ),
                  icon: const Icon(Icons.link_rounded, size: 16),
                  label: const Text('Copy link'),
                  onPressed: () => _copyLink(context),
                )
              else
                Text(
                  'No file link yet',
                  style: context.caption,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
