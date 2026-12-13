# Last failed run #49158443453

https://github.com/rosie-builds/midad-notes/actions/runs/49158443453

```
Build signed arm64 release APK	Test	2026-12-13T20:17:22.2871265Z ✅ /home/runner/work/midad-notes/midad-notes/test/app_test.dart: search finds notebooks by tag and title
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0068716Z ##[endgroup]
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0084453Z ##[group]❌ /home/runner/work/midad-notes/midad-notes/test/app_test.dart: language switch flips the whole app to English and LTR (failed)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0086620Z ══╡ EXCEPTION CAUGHT BY FLUTTER TEST FRAMEWORK ╞════════════════════════════════════════════════════
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0087767Z The following TestFailure was thrown running a test:
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0088656Z Expected: exactly one matching candidate
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0089499Z   Actual: _TextWidgetFinder:<Found 0 widgets with text "Language": []>
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0090285Z    Which: means none were found but one was expected
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0090775Z 
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0091126Z When the exception was thrown, this was the stack:
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0092017Z #4      main.<anonymous closure> (file:///home/runner/work/midad-notes/midad-notes/test/app_test.dart:104:5)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0092899Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0093732Z #5      testWidgets.<anonymous closure>.<anonymous closure> (package:flutter_test/src/widget_tester.dart:192:15)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0094721Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0095493Z #6      TestWidgetsFlutterBinding._runTestBody (package:flutter_test/src/binding.dart:1968:5)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0100198Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0100902Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0101548Z (elided one frame from package:stack_trace)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0102077Z 
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0102538Z This was caught by the test expectation on the following line:
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0103524Z   file:///home/runner/work/midad-notes/midad-notes/test/app_test.dart line 104
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0104438Z The test description was:
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0105156Z   language switch flips the whole app to English and LTR
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0106586Z ════════════════════════════════════════════════════════════════════════════════════════════════════
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0107910Z Test failed. See exception logs above.
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0108839Z The test description was: language switch flips the whole app to English and LTR
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0109566Z 
Build signed arm64 release APK	Test	2026-12-13T20:17:24.0110407Z ##[endgroup]
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8515042Z ##[group]❌ /home/runner/work/midad-notes/midad-notes/test/app_test.dart: new notebook sheet creates a notebook with the chosen paper (failed)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8516885Z ══╡ EXCEPTION CAUGHT BY FLUTTER TEST FRAMEWORK ╞════════════════════════════════════════════════════
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8517698Z The following StateError was thrown running a test:
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8518230Z Bad state: No element
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8518468Z 
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8518696Z When the exception was thrown, this was the stack:
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8519328Z #0      Iterable.first (dart:core/iterable.dart:663:7)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8520036Z #1      _FirstFinderMixin.filter (package:flutter_test/src/finders.dart:1383:28)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8520881Z #3      ExpandIterator.moveNext (dart:_internal/iterable.dart:507:21)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8522315Z #4      SetBase.addAll (dart:collection/set.dart:58:23)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8522840Z #5      _Set.addAll (dart:_compact_hash:1191:11)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8523506Z #6      new LinkedHashSet.of (dart:collection/linked_hash_set.dart:193:27)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8524268Z #7      Iterable.toSet (dart:core/iterable.dart:532:21)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8525150Z #8      _DescendantFinderMixin.allCandidates (package:flutter_test/src/finders.dart:1780:10)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8526374Z #9      FinderBase.evaluate (package:flutter_test/src/finders.dart:1030:76)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8527257Z #10     WidgetController.state (package:flutter_test/src/controller.dart:931:31)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8528267Z #11     WidgetTester.showKeyboard.<anonymous closure> (package:flutter_test/src/widget_tester.dart:1126:42)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8529446Z #13     TestAsyncUtils.guard (package:flutter_test/src/test_async_utils.dart:74:41)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8530379Z #14     WidgetTester.showKeyboard (package:flutter_test/src/widget_tester.dart:1125:27)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8531456Z #15     WidgetTester.enterText.<anonymous closure> (package:flutter_test/src/widget_tester.dart:1161:13)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8532392Z #17     TestAsyncUtils.guard (package:flutter_test/src/test_async_utils.dart:74:41)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8533214Z #18     WidgetTester.enterText (package:flutter_test/src/widget_tester.dart:1160:27)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8534182Z #19     main.<anonymous closure> (file:///home/runner/work/midad-notes/midad-notes/test/app_test.dart:122:18)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8534951Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8535667Z #20     testWidgets.<anonymous closure>.<anonymous closure> (package:flutter_test/src/widget_tester.dart:192:15)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8537086Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8537776Z #21     TestWidgetsFlutterBinding._runTestBody (package:flutter_test/src/binding.dart:1968:5)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8540272Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8540730Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8541347Z (elided 4 frames from dart:async, dart:async-patch, and package:stack_trace)
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8541890Z 
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8542066Z The test description was:
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8542549Z   new notebook sheet creates a notebook with the chosen paper
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8543850Z ════════════════════════════════════════════════════════════════════════════════════════════════════
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8544540Z Test failed. See exception logs above.
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8545321Z The test description was: new notebook sheet creates a notebook with the chosen paper
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8545871Z 
Build signed arm64 release APK	Test	2026-12-13T20:17:24.8546498Z ##[endgroup]
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1060773Z ##[group]❌ /home/runner/work/midad-notes/midad-notes/test/app_test.dart: eraser removes a stroke from the database (failed)
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1072604Z 
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1094805Z Warning: A call to tap() with finder "Found 1 widget with text "خطة الأسبوع" (ignoring all but last): [
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1106773Z   Text("خطة الأسبوع", inherit: true, color: Color(alpha: 1.0000, red: 0.1098, green: 0.1020, blue: 0.0863, colorSpace: ColorSpace.sRGB), family: ElMessiri, size: 15.0, weight: 600, height: 1.2x, overflow: ellipsis, maxLines: 1, dependencies: [DefaultSelectionStyle, DefaultTextStyle, MediaQuery]),
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1127073Z ]" derived an Offset (Offset(298.4, 956.7)) that would not hit test on the specified widget.
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1138092Z Maybe the widget is actually off-screen, or another widget is obscuring it, or the widget cannot receive pointer events.
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1167036Z Indeed, Offset(298.4, 956.7) is outside the bounds of the root of the render tree, Size(360.0, 800.0).
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1168463Z The finder corresponds to this RenderBox: RenderParagraph#7f55b relayoutBoundary=up1
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1187398Z The hit test result at that offset is: HitTestResult(HitTestEntry<HitTestTarget>#342ce(_ReusableRenderView#ed077), HitTestEntry<HitTestTarget>#cbd81(<AutomatedTestWidgetsFlutterBinding>))
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1204914Z #0      WidgetController._getElementPoint (package:flutter_test/src/controller.dart:2164:25)
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1220910Z #1      WidgetController.getCenter (package:flutter_test/src/controller.dart:1946:12)
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1236659Z #2      WidgetController.tap (package:flutter_test/src/controller.dart:1079:7)
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1253323Z #3      main.<anonymous closure> (file:///home/runner/work/midad-notes/midad-notes/test/app_test.dart:138:18)
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1271185Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1297278Z #4      testWidgets.<anonymous closure>.<anonymous closure> (package:flutter_test/src/widget_tester.dart:192:15)
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1307910Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1309575Z #5      TestWidgetsFlutterBinding._runTestBody (package:flutter_test/src/binding.dart:1968:5)
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1311277Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1318900Z #6      StackZoneSpecification._registerCallback.<anonymous closure> (package:stack_trace/src/stack_zone_specification.dart:114:42)
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1332333Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1333531Z To silence this warning, pass "warnIfMissed: false" to "tap()".
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1334463Z To make this warning fatal, set WidgetController.hitTestWarningShouldBeFatal to true.
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1335090Z 
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1335839Z ══╡ EXCEPTION CAUGHT BY FLUTTER TEST FRAMEWORK ╞════════════════════════════════════════════════════
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1336915Z The following assertion was thrown running a test:
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1338180Z The finder "Found 0 widgets with type "InkSurface": []" (used in a call to "getTopLeft()") could not
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1338999Z find any matching widgets.
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1352155Z 
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1352431Z When the exception was thrown, this was the stack:
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1354516Z #0      WidgetController._getElementPoint (package:flutter_test/src/controller.dart:2094:7)
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1358166Z #1      WidgetController.getTopLeft (package:flutter_test/src/controller.dart:1962:12)
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1368187Z #2      WidgetController.getRect (package:flutter_test/src/controller.dart:2346:23)
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1369495Z #3      main.<anonymous closure> (file:///home/runner/work/midad-notes/midad-notes/test/app_test.dart:141:25)
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1370638Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1371430Z #4      testWidgets.<anonymous closure>.<anonymous closure> (package:flutter_test/src/widget_tester.dart:192:15)
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1372316Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1373008Z #5      TestWidgetsFlutterBinding._runTestBody (package:flutter_test/src/binding.dart:1968:5)
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1373781Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1374156Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1374566Z (elided one frame from package:stack_trace)
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1374899Z 
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1375052Z The test description was:
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1375452Z   eraser removes a stroke from the database
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1377551Z ════════════════════════════════════════════════════════════════════════════════════════════════════
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1379344Z Test failed. See exception logs above.
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1380297Z The test description was: eraser removes a stroke from the database
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1387451Z 
Build signed arm64 release APK	Test	2026-12-13T20:17:26.1388324Z ##[endgroup]
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2262128Z ##[group]❌ /home/runner/work/midad-notes/midad-notes/test/app_test.dart: ink survives leaving and reopening the notebook (failed)
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2265955Z 
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2267180Z Warning: A call to tap() with finder "Found 1 widget with text "أفكار التطبيقات" (ignoring all but last): [
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2272038Z   Text("أفكار التطبيقات", debugLabel: (tall titleLarge 2021).merge((((blackMountainView titleLarge).apply).apply).merge(unknown)), inherit: false, color: Color(alpha: 1.0000, red: 0.1098, green: 0.1020, blue: 0.0863, colorSpace: ColorSpace.sRGB), family: ElMessiri, size: 21.0, weight: 600, letterSpacing: 0.0, baseline: alphabetic, height: 1.3x, leadingDistribution: even, decoration: Color(alpha: 1.0000, red: 0.1098, green: 0.1020, blue: 0.0863, colorSpace: ColorSpace.sRGB) TextDecoration.none, overflow: ellipsis, maxLines: 1, dependencies: [DefaultSelectionStyle, DefaultTextStyle, MediaQuery]),
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2277923Z ]" derived an Offset (Offset(315.3, 21.5)) that would not hit test on the specified widget.
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2279430Z Maybe the widget is actually off-screen, or another widget is obscuring it, or the widget cannot receive pointer events.
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2280878Z The finder corresponds to this RenderBox: RenderParagraph#17d88 relayoutBoundary=up9
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2292389Z The hit test result at that offset is: HitTestResult(RenderPointerListener#28a6f@Offset(315.8, 21.5), RenderSemanticsGestureHandler#ee8b6@Offset(315.8, 21.5), RenderPointerListener#78497@Offset(315.8, 21.5), _RenderScrollSemantics#7f8df@Offset(315.8, 21.5), RenderClipRect#53f51@Offset(315.8, 21.5), RenderStack#3e388@Offset(315.8, 21.5), RenderPadding#e1365@Offset(315.8, 21.5), RenderDecoratedBox#a3d58@Offset(315.8, 21.5), RenderCustomMultiChildLayoutBox#e5ed2@Offset(315.8, 21.5), _RenderInkFeatures#13939@Offset(315.8, 21.5), RenderPhysicalModel#e75cf@Offset(315.8, 21.5), RenderSemanticsAnnotations#f0224@Offset(315.8, 21.5), RenderRepaintBoundary#fa0e0@Offset(315.8, 21.5), RenderIgnorePointer#816fb@Offset(315.8, 21.5), RenderAnimatedOpacity#76993@Offset(315.8, 21.5), RenderAnimatedOpacity#da840@Offset(315.3, 21.5), _RenderColoredBox#97b1e@Offset(315.3, 21.5), RenderAnimatedOpacity#86c1d@Offset(315.3, 21.5), RenderIgnorePointer#40762@Offset(315.3, 21.5), RenderAnimatedOpacity#5d551@Offset(315.3, 21.5), RenderRepaintBoundary#7aec6@Offset(315.3, 21.5), RenderSemanticsAnnotations#6094a@Offset(315.3, 21.5), RenderOffstage#5f815@Offset(315.3, 21.5), RenderSemanticsAnnotations#f8171@Offset(315.3, 21.5), _RenderTheater#f9b93@Offset(315.3, 21.5), RenderAbsorbPointer#04da9@Offset(315.3, 21.5), RenderPointerListener#9dfba@Offset(315.3, 21.5), RenderSemanticsAnnotations#028b2@Offset(315.3, 21.5), RenderSemanticsAnnotations#09267@Offset(315.3, 21.5), RenderSemanticsAnnotations#3465c@Offset(315.3, 21.5), RenderSemanticsAnnotations#d21d6@Offset(315.3, 21.5), RenderTapRegionSurface#e4217@Offset(315.3, 21.5), RenderSemanticsAnnotations#0c8bd@Offset(315.3, 21.5), RenderSemanticsAnnotations#cc0f2@Offset(315.3, 21.5), RenderRepaintBoundary#016cc@Offset(315.3, 21.5), HitTestEntry<HitTestTarget>#8f9ef(_ReusableRenderView#ed077), HitTestEntry<HitTestTarget>#f43b6(<AutomatedTestWidgetsFlutterBinding>))
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2304858Z #0      WidgetController._getElementPoint (package:flutter_test/src/controller.dart:2164:25)
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2306496Z #1      WidgetController.getCenter (package:flutter_test/src/controller.dart:1946:12)
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2307938Z #2      WidgetController.tap (package:flutter_test/src/controller.dart:1079:7)
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2309270Z #3      main.<anonymous closure> (file:///home/runner/work/midad-notes/midad-notes/test/app_test.dart:168:18)
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2310738Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2311831Z #4      testWidgets.<anonymous closure>.<anonymous closure> (package:flutter_test/src/widget_tester.dart:192:15)
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2313008Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2314015Z #5      TestWidgetsFlutterBinding._runTestBody (package:flutter_test/src/binding.dart:1968:5)
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2315147Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2316328Z #6      StackZoneSpecification._registerCallback.<anonymous closure> (package:stack_trace/src/stack_zone_specification.dart:114:42)
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2317324Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2317835Z To silence this warning, pass "warnIfMissed: false" to "tap()".
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2318673Z To make this warning fatal, set WidgetController.hitTestWarningShouldBeFatal to true.
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2319257Z 
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2319981Z ══╡ EXCEPTION CAUGHT BY FLUTTER TEST FRAMEWORK ╞════════════════════════════════════════════════════
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2320846Z The following TestFailure was thrown running a test:
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2321194Z Expected: exactly one matching candidate
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2321571Z   Actual: _TypeWidgetFinder:<Found 0 widgets with type "InkSurface": []>
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2322008Z    Which: means none were found but one was expected
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2322220Z 
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2322355Z When the exception was thrown, this was the stack:
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2322879Z #4      main.<anonymous closure> (file:///home/runner/work/midad-notes/midad-notes/test/app_test.dart:176:5)
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2323382Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2323850Z #5      testWidgets.<anonymous closure>.<anonymous closure> (package:flutter_test/src/widget_tester.dart:192:15)
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2324347Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2324752Z #6      TestWidgetsFlutterBinding._runTestBody (package:flutter_test/src/binding.dart:1968:5)
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2325201Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2325440Z <asynchronous suspension>
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2325689Z (elided one frame from package:stack_trace)
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2325887Z 
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2326274Z This was caught by the test expectation on the following line:
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2327075Z   file:///home/runner/work/midad-notes/midad-notes/test/app_test.dart line 176
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2328098Z The test description was:
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2328559Z   ink survives leaving and reopening the notebook
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2329601Z ════════════════════════════════════════════════════════════════════════════════════════════════════
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2330369Z Test failed. See exception logs above.
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2331031Z The test description was: ink survives leaving and reopening the notebook
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2331556Z 
Build signed arm64 release APK	Test	2026-12-13T20:17:28.2332135Z ##[endgroup]
Build signed arm64 release APK	Test	2026-12-13T20:17:29.4873727Z ##[group]✅ Passing tests
Build signed arm64 release APK	Test	2026-12-13T20:17:29.4886512Z ✅ /home/runner/work/midad-notes/midad-notes/test/export_test.dart: a page rasterises to a real PNG
Build signed arm64 release APK	Test	2026-12-13T20:17:30.1903298Z ✅ /home/runner/work/midad-notes/midad-notes/test/export_test.dart: a notebook exports as a multi-page PDF
Build signed arm64 release APK	Test	2026-12-13T20:17:31.2122583Z ✅ /home/runner/work/midad-notes/midad-notes/test/data_test.dart: first run seeds notebooks, folders and tags
Build signed arm64 release APK	Test	2026-12-13T20:17:31.4823895Z ✅ /home/runner/work/midad-notes/midad-notes/test/data_test.dart: notebook creation writes its pages and page count
Build signed arm64 release APK	Test	2026-12-13T20:17:31.7365643Z ✅ /home/runner/work/midad-notes/midad-notes/test/data_test.dart: adding and deleting pages keeps indexes contiguous
Build signed arm64 release APK	Test	2026-12-13T20:17:31.9815535Z ✅ /home/runner/work/midad-notes/midad-notes/test/data_test.dart: strokes round-trip with pressure
Build signed arm64 release APK	Test	2026-12-13T20:17:32.2310326Z ✅ /home/runner/work/midad-notes/midad-notes/test/data_test.dart: text blocks are stored and searchable
Build signed arm64 release APK	Test	2026-12-13T20:17:32.4833488Z ✅ /home/runner/work/midad-notes/midad-notes/test/data_test.dart: search matches titles, tags and folders
Build signed arm64 release APK	Test	2026-12-13T20:17:32.7555890Z ##[endgroup]
Build signed arm64 release APK	Test	2026-12-13T20:17:32.7577522Z ##[group]❌ /home/runner/work/midad-notes/midad-notes/test/data_test.dart: deleting a notebook removes its pages and ink (failed)
Build signed arm64 release APK	Test	2026-12-13T20:17:32.7578703Z Expected: <0>
Build signed arm64 release APK	Test	2026-12-13T20:17:32.7585286Z   Actual: <156>
Build signed arm64 release APK	Test	2026-12-13T20:17:32.7585938Z 
Build signed arm64 release APK	Test	2026-12-13T20:17:32.7586758Z package:matcher                                     expect
Build signed arm64 release APK	Test	2026-12-13T20:17:32.7587644Z package:flutter_test/src/widget_tester.dart 473:18  expect
Build signed arm64 release APK	Test	2026-12-13T20:17:32.7588500Z test/data_test.dart 142:5                           main.<fn>
Build signed arm64 release APK	Test	2026-12-13T20:17:32.7589470Z ##[endgroup]
Build signed arm64 release APK	Test	2026-12-13T20:17:32.9849812Z ##[group]✅ Passing tests
Build signed arm64 release APK	Test	2026-12-13T20:17:32.9850995Z ✅ /home/runner/work/midad-notes/midad-notes/test/data_test.dart: pinned notebooks sort first
Build signed arm64 release APK	Test	2026-12-13T20:17:33.2254154Z ✅ /home/runner/work/midad-notes/midad-notes/test/data_test.dart: settings persist
Build signed arm64 release APK	Test	2026-12-13T20:17:33.5347610Z ✅ /home/runner/work/midad-notes/midad-notes/test/data_test.dart: PDF import rasterises every page into a notebook
Build signed arm64 release APK	Test	2026-12-13T20:17:34.4491523Z ✅ /home/runner/work/midad-notes/midad-notes/test/ink_test.dart: stroke points encode and decode losslessly enough
Build signed arm64 release APK	Test	2026-12-13T20:17:34.4522413Z ✅ /home/runner/work/midad-notes/midad-notes/test/ink_test.dart: hit testing finds nearby ink only
Build signed arm64 release APK	Test	2026-12-13T20:17:34.4550190Z ✅ /home/runner/work/midad-notes/midad-notes/test/ink_test.dart: pressure drives width between a floor and a ceiling
Build signed arm64 release APK	Test	2026-12-13T20:17:34.4579480Z ✅ /home/runner/work/midad-notes/midad-notes/test/ink_test.dart: thinning drops points that are too close
Build signed arm64 release APK	Test	2026-12-13T20:17:36.9908504Z ✅ /home/runner/work/midad-notes/midad-notes/test/screenshots_test.dart: 01 library
Build signed arm64 release APK	Test	2026-12-13T20:17:38.7175219Z ✅ /home/runner/work/midad-notes/midad-notes/test/screenshots_test.dart: 02 editor with fresh ink
Build signed arm64 release APK	Test	2026-12-13T20:17:40.1867004Z ✅ /home/runner/work/midad-notes/midad-notes/test/screenshots_test.dart: 03 pen shelf
Build signed arm64 release APK	Test	2026-12-13T20:17:41.6944556Z ✅ /home/runner/work/midad-notes/midad-notes/test/screenshots_test.dart: 04 search
Build signed arm64 release APK	Test	2026-12-13T20:17:42.7578357Z ✅ /home/runner/work/midad-notes/midad-notes/test/screenshots_test.dart: 05 new notebook sheet
Build signed arm64 release APK	Test	2026-12-13T20:17:45.0297641Z ✅ /home/runner/work/midad-notes/midad-notes/test/screenshots_test.dart: 06 dark library
Build signed arm64 release APK	Test	2026-12-13T20:17:46.7217538Z ✅ /home/runner/work/midad-notes/midad-notes/test/screenshots_test.dart: 08 english library
Build signed arm64 release APK	Test	2026-12-13T20:17:48.3647873Z ✅ /home/runner/work/midad-notes/midad-notes/test/screenshots_test.dart: 09 pdf annotation
Build signed arm64 release APK	Test	2026-12-13T20:17:49.5828955Z ✅ /home/runner/work/midad-notes/midad-notes/test/screenshots_test.dart: 10 editor zoomed page rail
Build signed arm64 release APK	Test	2026-12-13T20:17:49.6157866Z ##[endgroup]
Build signed arm64 release APK	Test	2026-12-13T20:17:49.6158473Z 
Build signed arm64 release APK	Test	2026-12-13T20:17:49.6167354Z ##[error]27 tests passed, 6 failed.
Build signed arm64 release APK	Test	2026-12-13T20:17:49.7120456Z ##[error]Process completed with exit code 1.
```
