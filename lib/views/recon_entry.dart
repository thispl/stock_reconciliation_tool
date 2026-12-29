import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stock_reconcile/controller/recon_controller.dart';
import 'package:stock_reconcile/model/recon_list_model.dart';
import 'package:stock_reconcile/utils/authentication_manager.dart';
import 'package:stock_reconcile/views/home_view.dart';
import 'package:stock_reconcile/views/login/login_view.dart';

class ReconEntry extends StatelessWidget {
  final ReconController recon = Get.put(ReconController());
  final TextEditingController warehouse = TextEditingController();
  final TextEditingController itemCode = TextEditingController();
  final FocusNode warehouseFocus = FocusNode();
  final FocusNode itemCodeFocus = FocusNode();
  final FocusNode physicalQtyFocus = FocusNode();
  final FocusNode reenterQtyFocus = FocusNode();

  TextEditingController physicalQty = TextEditingController();
  TextEditingController reenterQty = TextEditingController();

  void resetItemEntry() {
    itemCode.clear();
    physicalQty.clear();
    reenterQty.clear();
    recon.item_code.value = '';
    recon.is_valid_item.value = false;
    recon.itemName.value = '';
    recon.stockQty.value = 0;
  }

  Future<void> submitRack(BuildContext context, String value) async {
    if (recon.isProcessingScan.value) return;

    final rack = value.trim();
    warehouse.text = rack;
    resetItemEntry();
    recon.warehouse.value = rack;
    recon.is_valid_warehouse.value = false;

    if (rack.isEmpty) {
      warehouseFocus.requestFocus();
      return;
    }

    bool isValid = false;
    recon.isProcessingScan.value = true;
    try {
      isValid = await recon.scanBarcode('warehouse', rack);
    } finally {
      recon.isProcessingScan.value = false;
    }

    if (!context.mounted) return;

    if (isValid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) itemCodeFocus.requestFocus();
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        warehouseFocus.requestFocus();
        warehouse.selection =
            TextSelection(baseOffset: 0, extentOffset: rack.length);
      });
    }
  }

  Future<void> submitItem(BuildContext context, String value) async {
    if (recon.isProcessingScan.value) return;

    if (!recon.is_valid_warehouse.value) {
      warehouseFocus.requestFocus();
      return;
    }

    final item = value.trim();
    itemCode.text = item;
    physicalQty.clear();
    reenterQty.clear();
    recon.item_code.value = item;
    recon.is_valid_item.value = false;
    recon.itemName.value = '';
    recon.stockQty.value = 0;

    if (item.isEmpty) {
      itemCodeFocus.requestFocus();
      return;
    }

    bool isValid = false;
    recon.isProcessingScan.value = true;
    try {
      isValid = await recon.scanBarcode('item', item);
    } finally {
      recon.isProcessingScan.value = false;
    }

    if (!context.mounted) return;

    if (isValid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) physicalQtyFocus.requestFocus();
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        itemCodeFocus.requestFocus();
        itemCode.selection =
            TextSelection(baseOffset: 0, extentOffset: item.length);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ReconModel reconModel = Get.arguments;
    AuthenticationManager _authManager = Get.find();
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Norden Communication Middle East FZE',
          style: TextStyle(fontSize: 17),
        ),
        leading: IconButton(
          onPressed: () {
            Get.delete<ReconController>();
            Get.off(
              () => const HomeView(),
            );
          },
          icon: const Icon(Icons.arrow_back),
        ),
        automaticallyImplyLeading: false,
        backgroundColor: const Color.fromARGB(255, 189, 15, 15),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () {
              _authManager.logOut();
              Get.offAll(() => const LoginView());
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(4.0),
        child: Column(
          children: <Widget>[
            // Card for scanning warehouse and item
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Obx(() => Column(
                      children: <Widget>[
                        TextFormField(
                          controller: TextEditingController(
                              text:
                                  'Device Supported : ${recon.is_device_supported.string}'),
                          decoration: const InputDecoration(
                            border:
                                OutlineInputBorder(), // Adds a border around the field
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold, // Makes the text bold
                            fontSize: 16.0, // Adjust the font size if needed
                          ), // Aligns the text to the center
                          readOnly:
                              true, // Set to  // Set to true to prevent editing
                        ),
                        TextFormField(
                          controller:
                              TextEditingController(text: reconModel.name),
                          decoration: const InputDecoration(
                            border:
                                OutlineInputBorder(), // Adds a border around the field
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold, // Makes the text bold
                            fontSize: 16.0, // Adjust the font size if needed
                          ), // Aligns the text to the center
                          readOnly:
                              true, // Set to  // Set to true to prevent editing
                        ),
                        TextFormField(
                          focusNode: warehouseFocus,
                          enabled: !recon.isProcessingScan.value,
                          textInputAction: TextInputAction.next,
                          onEditingComplete: () =>
                              submitRack(context, warehouse.text),
                          onFieldSubmitted: (text) => submitRack(context, text),
                          controller: warehouse,
                          decoration: InputDecoration(
                            labelText: 'Rack',
                            suffixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (recon.warehouse.value != '')
                                  if (recon.is_valid_warehouse.value)
                                    const Icon(
                                      Icons.check_outlined,
                                      color: Colors.green,
                                    )
                                  else
                                    const Icon(
                                      Icons.cancel_outlined,
                                      color: Colors.red,
                                    ),
                                GetBuilder<ReconController>(
                                  init: ReconController(),
                                  builder: (_) {
                                    return IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        warehouse.clear();
                                        recon.warehouse.value = '';
                                        recon.is_valid_warehouse.value = false;
                                        resetItemEntry();
                                        warehouseFocus.requestFocus();
                                        recon.update();
                                      },
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        TextFormField(
                          focusNode: itemCodeFocus,
                          enabled: !recon.isProcessingScan.value,
                          textInputAction: TextInputAction.next,
                          onEditingComplete: () =>
                              submitItem(context, itemCode.text),
                          onFieldSubmitted: (text) => submitItem(context, text),
                          controller: itemCode,
                          decoration: InputDecoration(
                            labelText: 'Item',
                            suffixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (recon.item_code.value != '')
                                  if (recon.is_valid_item.value)
                                    const Icon(
                                      Icons.check_outlined,
                                      color: Colors.green,
                                    )
                                  else
                                    const Icon(
                                      Icons.cancel_outlined,
                                      color: Colors.red,
                                    ),
                                IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    itemCode.clear();
                                    physicalQty.clear();
                                    reenterQty.clear();
                                    recon.item_code.value = '';
                                    recon.is_valid_item.value = false;
                                    recon.itemName.value = '';
                                    recon.stockQty.value = 0;
                                    itemCodeFocus.requestFocus();
                                    recon.update();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )),
              ),
            ),

            const SizedBox(height: 16.0), // Space between cards

            // Card for quantity inputs and buttons
            Obx(() {
              if (recon.is_valid_warehouse.value && recon.is_valid_item.value) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: <Widget>[
                        ListTile(
                          title: Text(
                            recon.itemName.value.toString(),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color.fromARGB(255, 189, 15, 15),
                            ),
                          ),
                        ),
                        ListTile(
                          leading: const Text('Qty'),
                          title: TextFormField(
                            focusNode: physicalQtyFocus,
                            controller: physicalQty,
                            keyboardType: TextInputType.number,
                            onFieldSubmitted: (text) {
                              FocusScope.of(context).requestFocus(
                                  reenterQtyFocus); // Move focus to reenterQtyFocus
                            },
                          ),
                        ),
                        ListTile(
                          leading: const Text('Re-Enter Qty'),
                          title: TextFormField(
                            focusNode: reenterQtyFocus,
                            controller: reenterQty,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(height: 16.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: <Widget>[
                            Obx(() {
                              if (recon.isSubmitClicked.value) {
                                return const SizedBox.shrink(); // Hide button
                              }
                              return ElevatedButton(
                                onPressed: () {
                                  double? physicalQtyValue =
                                      double.tryParse(physicalQty.text);
                                  double? reenterQtyValue =
                                      double.tryParse(reenterQty.text);
                                  if (physicalQtyValue == null ||
                                      reenterQtyValue == null) {
                                    // Show error if one or both quantities are not valid numbers
                                    Get.snackbar(
                                      'Error',
                                      'Please enter valid qty',
                                      snackPosition: SnackPosition.BOTTOM,
                                    );
                                  } else if (physicalQtyValue !=
                                      reenterQtyValue) {
                                    // Show error if quantities do not match
                                    Get.snackbar(
                                      'Error',
                                      'Qty and Re-Enter Qty do not match',
                                      snackPosition: SnackPosition.BOTTOM,
                                    );
                                  } else {
                                    // Proceed with submission if they are valid and match
                                    recon.updatePhysicalQty(
                                        recon.warehouse.value,
                                        recon.item_code.value,
                                        recon.stockQty.value,
                                        physicalQtyValue,
                                        reconModel.name);
                                    Get.snackbar('Success', 'Updated',
                                        snackPosition: SnackPosition.BOTTOM);
                                    recon.item_code.value = '';
                                    recon.is_valid_item.value = false;
                                    itemCode.text = '';
                                    recon.stockQty.value = 0;
                                    physicalQty.text = '';
                                    reenterQty.text = '';
                                    recon.update();
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color.fromARGB(255, 32,
                                      139, 226), // Button background color
                                  foregroundColor: Colors.white,
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius
                                        .zero, // Makes the button rectangular
                                  ), // Button text (foreground) color
                                ),
                                child: const Text('Submit'),
                              );
                            }),
                            ElevatedButton(
                              onPressed: () {
                                Get.to(() => const HomeView());
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color.fromARGB(255, 32,
                                    139, 226), // Button background color
                                foregroundColor: Colors.white,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius
                                      .zero, // Makes the button rectangular
                                ), // Button text (foreground) color
                              ),
                              child: const Text('Back'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              } else {
                return const SizedBox
                    .shrink(); // Return an empty widget if conditions are not met
              }
            }),
          ],
        ),
      ),
    );
  }
}
