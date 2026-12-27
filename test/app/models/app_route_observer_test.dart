import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:omni_remote/app/app.dart';

class MockAnalyticsService extends Mock implements AnalyticsService;

PageRoute<dynamic> _pageRoute(String? name) => MaterialPageRoute<void>(
  settings: RouteSettings(name: name),
  builder: (_) => const SizedBox.shrink(),
);

void main() {
  late MockAnalyticsService analyticsService;
  late AppRouteObserver observer;

  setUp(() {
    analyticsService = MockAnalyticsService();
    when(
      () => analyticsService.setCurrentScreen(
        screenName: any<String>(named: 'screenName'),
      ),
    ).thenReturn(null);
    observer = AppRouteObserver(analyticsService: analyticsService);
  });

  group('AppRouteObserver', () {
    test('didPush sends screen view for PageRoute with name', () {
      observer.didPush(_pageRoute('home'), null);

      verify(() => analyticsService.setCurrentScreen(screenName: 'home'))
          .called(1);
    });

    test('didPop sends previous PageRoute screen view', () {
      observer.didPop(_pageRoute('settings'), _pageRoute('home'));

      verify(() => analyticsService.setCurrentScreen(screenName: 'home'))
          .called(1);
    });

    test('didRemove sends previous PageRoute screen view', () {
      observer.didRemove(_pageRoute('settings'), _pageRoute('home'));

      verify(() => analyticsService.setCurrentScreen(screenName: 'home'))
          .called(1);
    });

    test('didReplace sends new PageRoute screen view', () {
      observer.didReplace(
        newRoute: _pageRoute('connection'),
        oldRoute: _pageRoute('home'),
      );

      verify(() => analyticsService.setCurrentScreen(screenName: 'connection'))
          .called(1);
    });

    test('didChangeTop sends top PageRoute screen view', () {
      observer.didChangeTop(_pageRoute('settings'), _pageRoute('home'));

      verify(() => analyticsService.setCurrentScreen(screenName: 'settings'))
          .called(1);
    });

    test('ignores routes without name or non-PageRoute', () {
      observer
        ..didPush(_pageRoute(null), null)
        ..didPop(_FakeRoute(), _pageRoute('home'));

      verifyNever(
        () => analyticsService.setCurrentScreen(
          screenName: any<String>(named: 'screenName'),
        ),
      );
    });
  });
}

class _FakeRoute extends Fake implements Route<dynamic>;
