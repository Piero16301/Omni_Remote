import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:omni_remote/app/app.dart';
import 'package:omni_remote/bootstrap.dart';

class MockCrashService extends Mock implements CrashService;

class _TestCubit extends Cubit<int> {
  new() : super(0);
}

void main() {
  late CrashService crashService;

  setUpAll(() {
    registerFallbackValue(StackTrace.empty);
  });

  setUp(() async {
    crashService = MockCrashService();
    final getIt = GetIt.instance;
    if (getIt.isRegistered<CrashService>()) {
      await getIt.unregister<CrashService>();
    }
    getIt.registerSingleton<CrashService>(crashService);
  });

  tearDown(() async {
    final getIt = GetIt.instance;
    if (getIt.isRegistered<CrashService>()) {
      await getIt.unregister<CrashService>();
    }
  });

  group('AppBlocObserver', () {
    test('onChange logs state change and onError records error', () async {
      const observer = AppBlocObserver();
      final cubit = _TestCubit();
      final error = Exception('cubit failure');
      final stack = StackTrace.current;

      observer
        ..onChange(cubit, const Change(currentState: 0, nextState: 1))
        ..onError(cubit, error, stack);

      verify(
        () => crashService.recordError(
          error,
          stack,
          reason: 'Bloc _TestCubit Error',
        ),
      ).called(1);

      await cubit.close();
    });
  });

  group('handlePlatformError', () {
    test(
      'logs SocketException as non-fatal breadcrumb instead of fatal error',
      () {
        const error = SocketException('Connection reset by peer');
        final stack = StackTrace.current;

        final handled = handlePlatformError(error, stack);

        expect(handled, isTrue);
        verify(() => crashService.log('Transient SocketException: $error'))
            .called(1);
        verifyNever(
          () => crashService.recordError(
            any<Object>(),
            any<StackTrace?>(),
            reason: any<Object?>(named: 'reason'),
            fatal: any<bool?>(named: 'fatal'),
          ),
        );
      },
    );

    test('records non-socket errors as fatal PlatformDispatcher Error', () {
      final error = StateError('boom');
      final stack = StackTrace.current;

      final handled = handlePlatformError(error, stack);

      expect(handled, isTrue);
      verify(
        () => crashService.recordError(
          error,
          stack,
          reason: 'PlatformDispatcher Error',
          fatal: true,
        ),
      ).called(1);
    });
  });

  group('bootstrap', () {
    testWidgets('wires error handlers, Bloc.observer, and runs app', (
      tester,
    ) async {
      final previousFlutterOnError = FlutterError.onError;
      final previousPlatformOnError = PlatformDispatcher.instance.onError;
      final previousObserver = Bloc.observer;

      addTearDown(() {
        FlutterError.onError = previousFlutterOnError;
        PlatformDispatcher.instance.onError = previousPlatformOnError;
        Bloc.observer = previousObserver;
      });

      await bootstrap(() => const SizedBox(key: Key('bootstrapped')));

      expect(find.byKey(const Key('bootstrapped')), findsOneWidget);
      expect(Bloc.observer, isA<AppBlocObserver>());
      expect(PlatformDispatcher.instance.onError, equals(handlePlatformError));

      final error = StateError('flutter error');
      final stack = StackTrace.current;
      FlutterError.onError!(
        FlutterErrorDetails(exception: error, stack: stack),
      );

      verify(
        () => crashService.recordError(
          error,
          stack,
          reason: 'Flutter Error',
          fatal: true,
        ),
      ).called(1);
    });
  });
}
