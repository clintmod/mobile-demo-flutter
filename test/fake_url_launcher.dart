import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

/// Stands in for the native half of url_launcher, which `flutter test` can't run.
class FakeUrlLauncher extends UrlLauncherPlatform
    with MockPlatformInterfaceMixin {
  FakeUrlLauncher({this.opens = true, this.error});

  /// What the phone answers: did something open the link?
  final bool opens;

  /// Thrown instead of answering, if set.
  final Exception? error;

  final openedUrls = <String>[];
  final modes = <PreferredLaunchMode>[];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    openedUrls.add(url);
    modes.add(options.mode);
    if (error != null) throw error!;
    return opens;
  }
}
