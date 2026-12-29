import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:stock_reconcile/controller/recon_controller.dart';
import 'package:stock_reconcile/model/recon_list_model.dart';
import 'package:stock_reconcile/service/reconciliation_service.dart';
import 'package:stock_reconcile/utils/authentication_manager.dart';
import 'package:stock_reconcile/views/recon_entry.dart';

class FakeReconService extends ReconService {
  String? checkedWarehouse;
  String? checkedItem;

  @override
  Future checkWarehouse(String warehouse) async {
    checkedWarehouse = warehouse;
    return warehouse == 'IND18-03-001' ? 1 : 0;
  }

  @override
  Future checkItem(String item) async {
    checkedItem = item;
    return item == 'ITEM-001' ? 1 : 0;
  }

  @override
  Future getitemname(String itemCode, String warehouse) async {
    return 'Test Item';
  }
}

class TestReconController extends ReconController {
  @override
  void onInit() {
    isLoading(false);
  }
}

Finder fieldByLabel(String label) {
  return find.ancestor(
    of: find.text(label),
    matching: find.byType(TextFormField),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('rack and item submissions validate then move focus',
      (tester) async {
    Get.put<AuthenticationManager>(AuthenticationManager());
    final service = FakeReconService();
    Get.put<ReconService>(service);
    final controller = TestReconController();
    Get.put<ReconController>(controller);
    addTearDown(Get.reset);

    final entry = ReconEntry();
    await tester.pumpWidget(
      const GetMaterialApp(home: Scaffold(body: SizedBox())),
    );
    Get.to(
      () => entry,
      arguments: ReconModel(
        name: 'TEST- STOCK COUNT 2027',
        creation: DateTime(2027),
      ),
    );
    await tester.pumpAndSettle();

    expect(entry.recon, same(controller));

    await tester.enterText(fieldByLabel('Rack'), ' INVALID-RACK ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(service.checkedWarehouse, 'INVALID-RACK');
    expect(controller.is_valid_warehouse.value, isFalse);
    expect(entry.warehouseFocus.hasFocus, isTrue);

    await tester.enterText(fieldByLabel('Rack'), ' IND18-03-001 ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(service.checkedWarehouse, 'IND18-03-001');
    expect(controller.is_valid_warehouse.value, isTrue);
    expect(entry.itemCodeFocus.hasFocus, isTrue);

    await tester.enterText(fieldByLabel('Item'), ' INVALID-ITEM ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(service.checkedItem, 'INVALID-ITEM');
    expect(controller.is_valid_item.value, isFalse);
    expect(entry.itemCodeFocus.hasFocus, isTrue);
    expect(find.text('Qty'), findsNothing);

    await tester.enterText(fieldByLabel('Item'), ' ITEM-001 ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(service.checkedItem, 'ITEM-001');
    expect(controller.is_valid_item.value, isTrue);
    expect(controller.itemName.value, 'Test Item');
    expect(find.text('Qty'), findsOneWidget);
    expect(entry.physicalQtyFocus.hasFocus, isTrue);
  });
}
