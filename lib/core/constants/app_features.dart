/// Switches for what this release shows.
class AppFeatures {
  AppFeatures._();

  /// Whether courses and tests that cost money are listed.
  ///
  /// Off for the first Google Play release: recorded courses and tests are
  /// digital goods, and Play has its own billing rules for selling those inside
  /// an app. Anything the student already owns is still shown.
  static const bool paidContentEnabled = false;

  /// YouTube videos that belong to other channels, not to Roots Classes.
  ///
  /// TODO(backend): remove these topics' videos from the courses on the server,
  /// then delete this list.
  static const Set<String> _hiddenVideoIds = {
    'FQWdip218PA', // Physics Class 10th: "Hindi"
    'K5UFx46GUDc', // Class 10 Maths (Hindi medium): chapter 6
    'JA2lSz5HomA', // chapter 8
    'iJACuAXbCPY', // chapter 9
    'KFGyOgA-D8E', // chapter 13
  };

  static bool isVideoHidden(String url) =>
      _hiddenVideoIds.any((id) => url.contains(id));

  /// Files attached as notes that are not notes, or that do not exist.
  ///
  /// TODO(backend): replace or remove these on the server, then delete this
  /// list.
  static const Set<String> _hiddenNoteFiles = {
    // Personal CVs and an internal project document.
    'l7tdadkzjqjkxw7qqixh', // Physics Class 10th: "Laws of motion"
    'unmvi6ts53lijpsxahju', // Physics Class 10th: "Hindi"
    'twxxb0io08o242wlr5tk', // Physics Class 10th: "Kinetic & Potential Energy"
    'rtia13k9ewnjbukxgqat', // Class 10th English: "Story Explanation"
    'hconwkhgvhbigyrme8oh', // Class 10th English: "Theme (Faith in God)"
    // Class 10 Maths (Hindi medium): the server answers with a web page.
    'chapter_8_trikonmiti_parichay.pdf',
    'chapter_9_trikonmiti_anuprayog.pdf',
    'chapter_11_vritto_ke_kshetraphal.pdf',
    'chapter_12_prishtiy_kshetraphal.pdf',
  };

  static bool isNoteHidden(String url) =>
      _hiddenNoteFiles.any((file) => url.contains(file));
}
