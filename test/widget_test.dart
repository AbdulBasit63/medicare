import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:medicare/app/injection_container.dart';
import 'package:medicare/app/medicare_app.dart';
import 'package:medicare/core/providers/theme_provider.dart';
import 'package:medicare/features/auth/presentation/providers/auth_provider.dart';
import 'package:medicare/features/auth/presentation/screens/login_screen.dart';
import 'package:medicare/features/calendar/presentation/screens/calendar_screen.dart';
import 'package:medicare/features/medicine/data/datasources/medicine_local_data_source.dart';
import 'package:medicare/features/medicine/presentation/providers/medicine_provider.dart';
import 'package:medicare/features/medicine/presentation/screens/add_medicine.dart';

void main() {
  setUp(() async {
    await di.reset();
    initializeDependencies();
    di.unregister<MedicineLocalDataSource>();
    di.registerLazySingleton<MedicineLocalDataSource>(
      InMemoryMedicineLocalDataSource.new,
    );
  });

  testWidgets('MediCare app launches successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MediCareApp());

    expect(find.text('MediCare'), findsOneWidget);
    expect(find.text('Your daily medicine companion'), findsOneWidget);
    expect(find.byType(MediCareApp), findsOneWidget);
  });

  testWidgets('User-added medicine is stored at runtime', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<MedicineProvider>(
        create: (_) => di<MedicineProvider>(),
        child: const MaterialApp(home: AddMedicine()),
      ),
    );

    await tester.enterText(find.byType(TextField).at(0), 'Aspirin');
    await tester.enterText(find.byType(TextField).at(1), '1 tablet');
    await tester.scrollUntilVisible(find.text('Save Medicine'), 200);
    await tester.tap(find.text('Save Medicine'));
    await tester.pump();

    final medicines = (await di<MedicineLocalDataSource>().getAll());
    expect(medicines, hasLength(1));
    expect(medicines.single.name, 'Aspirin');
  });

  testWidgets('Add Medicine rejects empty required fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<MedicineProvider>(
        create: (_) => di<MedicineProvider>(),
        child: const MaterialApp(home: AddMedicine()),
      ),
    );

    await tester.scrollUntilVisible(find.text('Save Medicine'), 200);
    await tester.tap(find.text('Save Medicine'));
    await tester.pump();

    expect(find.text('Medicine name is required'), findsOneWidget);
    expect((await di<MedicineLocalDataSource>().getAll()), isEmpty);
  });

  testWidgets('Login shows validation messages for empty fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => di<AuthProvider>(),
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pump();

    expect(find.text('Email address is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('Dark mode switch changes the app theme mode', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MediCareApp());
    await tester.pump(const Duration(seconds: 2));

    di<ThemeProvider>().setDarkMode(true);
    await tester.pump();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  testWidgets('Calendar shows correct weekdays and leap-year dates', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<MedicineProvider>(
        create: (_) => di<MedicineProvider>(),
        child: MaterialApp(
          home: CalendarScreen(initialDate: DateTime(2024, 2, 1)),
        ),
      ),
    );

    expect(find.text('February 2024'), findsOneWidget);
    expect(find.text('Mon'), findsOneWidget);
    expect(find.text('Sun'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Thursday, February 1, 2024'), findsOneWidget);
    expect(find.text('29'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();

    expect(find.text('March 2024'), findsOneWidget);
    expect(find.text('31'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Friday, March 1, 2024'), findsOneWidget);
  });
}
