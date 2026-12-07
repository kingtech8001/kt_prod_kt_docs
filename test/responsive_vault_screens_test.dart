import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:kt_prod_kt_docs/app/modules/appliance_vault/controllers/appliance_vault_controller.dart';
import 'package:kt_prod_kt_docs/app/modules/document_upload/controllers/document_upload_controller.dart';
import 'package:kt_prod_kt_docs/app/modules/personal_docs/controllers/personal_docs_controller.dart';
import 'package:kt_prod_kt_docs/app/modules/vehicle_docs/controllers/vehicle_docs_controller.dart';
import 'package:kt_prod_kt_docs/app/routes/app_routes.dart';
import 'package:kt_prod_kt_docs/core/values/app_constants.dart';
import 'package:kt_prod_kt_docs/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'https://test.invalid',
      publishableKey: 'test-key',
      authOptions: const FlutterAuthClientOptions(
        autoRefreshToken: false,
        detectSessionInUri: false,
        localStorage: EmptyLocalStorage(),
      ),
    );
  });
  tearDownAll(() => Supabase.instance.dispose());

  for (final width in [320.0, 768.0, 1024.0, 1440.0, 1920.0]) {
    testWidgets('bill upload product actions fit at $width', (tester) async {
      await _open(tester, AppRoutes.UPLOAD, width);
      final controller = Get.find<DocumentUploadController>();
      final category = controller.categories.singleWhere(
        (category) => category.code == 'appliance_warranty',
      );
      controller.onCategoryChanged(category.id);
      await tester.pumpAndSettle();
      final addProduct = find.text('Add Another Product');
      await tester.ensureVisible(addProduct);
      await tester.pumpAndSettle();
      expect(addProduct.hitTestable(), findsOneWidget);
      await tester.tap(addProduct);
      await tester.pumpAndSettle();
      expect(controller.applianceItems, hasLength(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('utility bill cycle actions fit at $width', (tester) async {
      await _open(tester, AppRoutes.UTILITY_BILLS, width);
      final cycles = find.text('All Cycles');
      await _reveal(tester, cycles);
      await tester.tap(cycles);
      await tester.pumpAndSettle();
      final action = find.byTooltip('Move to Trash');
      await _reveal(tester, action);
      expect(action.hitTestable(), findsAtLeastNWidgets(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('appliance list, renewal, history and detail fit at $width', (
      tester,
    ) async {
      await _open(tester, AppRoutes.APPLIANCES, width);
      final controller = Get.find<ApplianceVaultController>();
      final doc = controller.applianceDocuments.first;
      final action = find.byTooltip('Warranty & Renewal History');
      await _reveal(tester, action);
      expect(action.hitTestable(), findsAtLeastNWidgets(1));

      controller.openApplianceHistoryDialog(doc);
      await tester.pumpAndSettle();
      expect(find.text('CURRENT ACTIVE'), findsOneWidget);
      Get.back<void>();
      await tester.pumpAndSettle();

      controller.openRenewWarrantyDialog(doc);
      await tester.pumpAndSettle();
      final save = find.text('Save & Renew Warranty');
      expect(save.hitTestable(), findsOneWidget);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.textContaining('Please select or drop'), findsOneWidget);
      expect(find.byType(Dialog), findsOneWidget);
      Get.back<void>();
      await tester.pumpAndSettle();

      controller.openApplianceDetail(doc);
      await tester.pumpAndSettle();
      final history = find.text('WARRANTY & RENEWAL HISTORY');
      await tester.ensureVisible(history);
      await tester.pumpAndSettle();
      expect(history, findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('personal list and details fit at $width', (tester) async {
      await _open(tester, AppRoutes.PERSONAL_DOCS, width);
      final controller = Get.find<PersonalDocsController>();
      controller.toggleViewMode(false);
      await tester.pumpAndSettle();
      final action = find.byTooltip('View Details');
      await _reveal(tester, action);
      expect(action.hitTestable(), findsAtLeastNWidgets(1));
      await tester.tap(action.hitTestable().first);
      await tester.pumpAndSettle();
      final history = find.textContaining('Document Version History');
      await tester.ensureVisible(history);
      await tester.pumpAndSettle();
      expect(history, findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('vehicle list and insurance renewal fit at $width', (
      tester,
    ) async {
      await _open(tester, AppRoutes.VEHICLE_DOCS, width);
      final controller = Get.find<VehicleDocsController>();
      controller.toggleViewMode();
      await tester.pumpAndSettle();
      final action = find.byTooltip('Renew Document');
      await _reveal(tester, action);
      expect(action.hitTestable(), findsAtLeastNWidgets(1));
      final doc = controller.vehicleDocuments.firstWhere(
        (doc) => doc.vehicleMetadata?.insuranceCompany != null,
      );
      controller.openRenewDocumentDialog(doc);
      await tester.pumpAndSettle();
      final confirm = find.text('Confirm & Activate Renewal');
      expect(confirm.hitTestable(), findsOneWidget);
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.textContaining('Please select'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> _reveal(WidgetTester tester, Finder target) async {
  final scrollView = find.byType(CustomScrollView).first;
  for (var attempt = 0; target.evaluate().isEmpty && attempt < 20; attempt++) {
    await tester.drag(scrollView, const Offset(0, -350));
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(target.first);
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester, String route, double width) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 900);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(Get.reset);
  await tester.pumpWidget(KTVaultApp(isDemoMode: true, initialRoute: route));
  await tester.pumpAndSettle();
  expect(find.text(AppConstants.demoModeLabel), findsOneWidget);
}
