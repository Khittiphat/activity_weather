import 'package:activity_weather/data/profile_repository.dart';
import 'package:activity_weather/main.dart';
import 'package:activity_weather/screens/activity_list_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Activity list starts empty and supports add, edit, and delete', (
    tester,
  ) async {
    await tester.pumpWidget(const ActivityApp());
    expect(find.text('ยังไม่มีกิจกรรม'), findsOneWidget);

    Future<void> addActivity(String title) async {
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, title);
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('พักผ่อน').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('บันทึกฉบับร่าง'));
      await tester.pumpAndSettle();
    }

    await addActivity('เดินเล่น');
    await addActivity('อ่านหนังสือ');
    expect(find.text('เดินเล่น'), findsOneWidget);
    expect(find.text('อ่านหนังสือ'), findsOneWidget);

    await tester.tap(find.byTooltip('แก้ไขกิจกรรม').first);
    await tester.pumpAndSettle();
    expect(find.text('เดินเล่น'), findsOneWidget);
    expect(find.text('พักผ่อน'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'เดินเล่นในสวน');
    await tester.tap(find.text('บันทึกการแก้ไข'));
    await tester.pumpAndSettle();
    expect(find.text('เดินเล่น'), findsNothing);
    expect(find.text('เดินเล่นในสวน'), findsOneWidget);
    expect(find.text('อ่านหนังสือ'), findsOneWidget);

    await tester.tap(find.byTooltip('ลบกิจกรรม').last);
    await tester.pumpAndSettle();
    expect(find.text('อ่านหนังสือ'), findsNothing);
    expect(find.text('เดินเล่นในสวน'), findsOneWidget);
  });

  testWidgets('Mock submit blocks repeat taps and shows both outcomes', (
    tester,
  ) async {
    await tester.pumpWidget(const ActivityApp());
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'อ่านหนังสือ');
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('พักผ่อน').last);
    await tester.pumpAndSettle();

    final submitButton = find.widgetWithText(OutlinedButton, 'ทดลองบันทึก');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pump();
    expect(find.text('กำลังรอผล…'), findsOneWidget);
    expect(tester.widget<OutlinedButton>(submitButton).onPressed, isNull);

    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(submitButton);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('กำลังรอผล…'), findsNothing);
    expect(find.text('บันทึกสำเร็จ (จำลอง)'), findsOneWidget);
    expect(tester.widget<OutlinedButton>(submitButton).onPressed, isNotNull);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    await tester.tap(submitButton);
    await tester.pump();
    expect(find.text('กำลังรอผล…'), findsOneWidget);
    expect(tester.widget<OutlinedButton>(submitButton).onPressed, isNull);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('กำลังรอผล…'), findsNothing);
    expect(find.text('บันทึกไม่สำเร็จ (จำลอง)'), findsOneWidget);
    expect(tester.widget<OutlinedButton>(submitButton).onPressed, isNotNull);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('ยังไม่มีกิจกรรม'), findsOneWidget);
  });
  testWidgets('Profile can be created, edited, and reopened', (tester) async {
    final repository = _TestProfileRepository();
    await tester.pumpWidget(
      ActivityApp(home: ActivityListPage(profileRepository: repository)),
    );

    await tester.tap(find.text('โปรไฟล์'));
    await tester.pumpAndSettle();
    expect(find.text('ยังไม่มีโปรไฟล์'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Mali');
    await tester.enterText(find.byType(TextFormField).last, 'Bangkok');
    await tester.tap(find.text('บันทึกโปรไฟล์'));
    await tester.pumpAndSettle();
    expect(find.text('Bangkok'), findsOneWidget);

    await tester.tap(find.text('แก้ไขโปรไฟล์'));
    await tester.pumpAndSettle();
    expect(find.text('Mali'), findsOneWidget);
    expect(find.text('Bangkok'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, 'Chiang Mai');
    await tester.tap(find.text('บันทึกโปรไฟล์'));
    await tester.pumpAndSettle();
    expect(find.text('Chiang Mai'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('โปรไฟล์'));
    await tester.pumpAndSettle();
    expect(find.text('Mali'), findsOneWidget);
    expect(find.text('Chiang Mai'), findsOneWidget);
  });
}

class _TestProfileRepository implements ProfileRepository {
  Profile? _profile;

  @override
  Future<Profile?> fetchOwnProfile() async => _profile;

  @override
  Future<Profile> saveOwnProfile({
    required String displayName,
    String? preferredCity,
  }) async {
    final profile = Profile(
      displayName: displayName,
      preferredCity: preferredCity,
    );
    _profile = profile;
    return profile;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
