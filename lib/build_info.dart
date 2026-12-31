/// What the pipeline baked into this build, so a tester can see exactly which one they have.
class BuildInfo {
  const BuildInfo({required this.number, required this.commit});

  /// Set with --dart-define in fastlane/Fastfile.
  static const current = BuildInfo(
    number: int.fromEnvironment('BUILD_NUMBER'),
    commit: String.fromEnvironment('GIT_SHA'),
  );

  /// Seconds since 1970. Zero for a local run.
  final int number;
  final String commit;

  bool get isLocal => number == 0;

  /// The build number is a timestamp, so it also says when the build was made.
  /// Null if it can't be one: before 2020, or past Google Play's limit in 2036.
  DateTime? get builtAt => number < 1577836800 || number > 2100000000
      ? null
      : DateTime.fromMillisecondsSinceEpoch(number * 1000, isUtc: true);

  String get shortCommit => commit.length > 7 ? commit.substring(0, 7) : commit;

  /// Where to see the commit on GitHub. Null if the build didn't record one.
  Uri? get commitUrl => commit.isEmpty
      ? null
      : Uri.https('github.com', '/clintmod/mobile-demo-flutter/commit/$commit');
}
