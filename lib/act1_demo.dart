// The demo reports its results in the terminal or debug console.
// ignore_for_file: avoid_print

import 'state/activity_store.dart';

Future<void> main() async {
  for (final fail in [false, true]) {
    print('fail=$fail → กำลังรอ...');

    try {
      await fakeSubmit(fail: fail);
      print('fail=$fail → สำเร็จ');
    } on Exception catch (error) {
      print('fail=$fail → ผิดพลาด ($error)');
    }
  }
}
