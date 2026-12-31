import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_demo/build_info.dart';

void main() {
  test('the build number says when the build was made', () {
    const info = BuildInfo(number: 1790000000, commit: '');
    expect(info.builtAt, DateTime.utc(2026, 9, 21, 14, 13, 20));
  });

  test('a number that cannot be a timestamp gives no build time', () {
    const notTimestamps = [
      -1,
      0,
      42,
      1577836799, // the last second of 2019
      2100000001, // more than Google Play takes
      1790000000000, // milliseconds by mistake
    ];
    for (final number in notTimestamps) {
      expect(
        BuildInfo(number: number, commit: '').builtAt,
        isNull,
        reason: '$number',
      );
    }
  });

  test('the first and last possible timestamps give a build time', () {
    const first = BuildInfo(number: 1577836800, commit: '');
    const last = BuildInfo(number: 2100000000, commit: '');
    expect(first.builtAt, DateTime.utc(2020));
    expect(last.builtAt, DateTime.utc(2036, 7, 18, 13, 20));
  });

  test('the build number fits both stores', () {
    // Google Play's limit is 2,100,000,000. Timestamps reach it in 2036.
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    expect(now, lessThan(2100000000));
  });

  test('a long commit is shortened and a missing one is fine', () {
    expect(
      const BuildInfo(number: 1, commit: 'abcdef1234567').shortCommit,
      'abcdef1',
    );
    expect(const BuildInfo(number: 1, commit: 'abc').shortCommit, 'abc');
    expect(const BuildInfo(number: 1, commit: '').shortCommit, '');
  });

  test('the link uses the whole commit, and a missing one has no link', () {
    expect(
      const BuildInfo(number: 1, commit: 'abcdef1234567').commitUrl.toString(),
      'https://github.com/clintmod/mobile-demo-flutter/commit/abcdef1234567',
    );
    expect(const BuildInfo(number: 1, commit: '').commitUrl, isNull);
  });
}
