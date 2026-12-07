import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:tronclass/tronclass/number_rollcalls/number_rollcalls_controller.dart';
import 'package:tronclass/tronclass/number_rollcalls/number_rollcalls_page.dart';

class _RecordingController extends NumberRollcallsController {
  _RecordingController() : super(rollcallId: 1);

  final submissions = <String>[];

  @override
  Future<void> submitCode(String inputCode) async => submissions.add(inputCode);
}

void main() {
  testWidgets('numeric attendance only submits the entered four-digit code', (
    tester,
  ) async {
    addTearDown(Get.reset);
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = _RecordingController();
    Get.put<NumberRollcallsController>(controller);
    await tester.pumpWidget(
      GetMaterialApp(
        home: NumberRollcallsPage(args: NumberRollcallsPageArgs(rollcallId: 1)),
      ),
    );
    await tester.pump();
    expect(find.textContaining('一键签到'), findsNothing);
    expect(find.byIcon(Icons.flash_on), findsNothing);
    expect(controller.submissions, isEmpty);
    await tester.enterText(find.byType(EditableText), '042');
    expect(controller.submissions, isEmpty);
    await tester.enterText(find.byType(EditableText), '0427');
    expect(controller.submissions, ['0427']);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
