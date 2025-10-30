import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

// 1. Model Imports (Assuming these are the real paths)
// The model for bank account data (used by the provider)
import 'package:maxplug/controller/bank_provider/bankmodel.dart';
// The actual Riverpod generated provider which contains the backend logic
import 'package:maxplug/controller/bank_provider/bank_account_provider.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/utils/notification_tab.dart';

// --- Local Definition ---
// BankModel: Represents a bank from the static list
class BankModel {
  final String name;
  final String code;
  BankModel({required this.name, required this.code});
}

// Extension to simulate firstWhereOrNull functionality (used for pre-filling)
extension ListExtension<T> on List<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (var element in this) {
      if (test(element)) {
        return element;
      }
    }
    return null;
  }
}
// --------------------------------------------------------------------------
// UPDATE BANK ACCOUNT SCREEN
// --------------------------------------------------------------------------

class UpdateBankAccountScreen extends ConsumerStatefulWidget {
  const UpdateBankAccountScreen({super.key});

  @override
  ConsumerState<UpdateBankAccountScreen> createState() =>
      _UpdateBankAccountScreenState();
}

class _UpdateBankAccountScreenState
    extends ConsumerState<UpdateBankAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _accountNumberController = TextEditingController();

  BankModel? _selectedBank;
  bool _isSaving = false;

  // Define local bank list
  final List<BankModel> _nigeriaBanks = [
    BankModel(name: "Access Bank", code: "044"),
    BankModel(name: "GTBank", code: "058"),
    BankModel(name: "First Bank", code: "011"),
    BankModel(name: "UBA", code: "033"),
    BankModel(name: "Zenith Bank", code: "057"),
    BankModel(name: "Providus Bank", code: "101"),
    BankModel(name: "Wema Bank", code: "035"),
    // ...add the rest of the banks
  ];

  @override
  void initState() {
    super.initState();
    // Invalidate and reload data when the screen initializes to ensure a fresh fetch
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(bankAccountNotifierProvider);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _accountNumberController.dispose();
    super.dispose();
  }

  /// Fills the controllers and sets the selected bank when initial data loads
  /// from the backend API.
  void _preFillControllers(BankAccountData data) {
    // Check if the loaded data is valid (i.e., not the BankAccountData.empty() instance)
    // Assuming BankAccountData.empty() sets accountName to null or an empty string.
    final bool hasValidData =
        data.accountName != null && data.accountName!.isNotEmpty;

    if (hasValidData) {
      _nameController.text = data.accountName!;
      _accountNumberController.text = data.accountNumber!;

      // Safely find the corresponding BankModel using the bankName from the backend
      final foundBank = _nigeriaBanks.firstWhereOrNull(
        (bank) => bank.name == data.bankName,
      );

      // Only update the state if a bank was found and it's different from the current selection
      if (foundBank != null && foundBank != _selectedBank) {
        setState(() {
          _selectedBank = foundBank;
        });
      }
    } else if (_selectedBank == null) {
      // If no data is found AND no bank is yet selected, set a default
      setState(() {
        _selectedBank = _nigeriaBanks.first;
      });
    }
  }

  // Submission handler to send data to the backend via the notifier
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedBank == null) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: "Please fill all fields and select a bank.",
              color: Colors.red,
              icon: Icons.check_circle,
            ),
          );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      // Use the actual Riverpod-generated notifier to call the updateDetails method
      final message = await ref
          .read(bankAccountNotifierProvider.notifier)
          .updateDetails(
            accountName: _nameController.text.trim(),
            bankName: _selectedBank!.name,
            accountNumber: _accountNumberController.text.trim(),
          );

      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Success!',
              message: message,
              color: Colors.green,
              icon: Icons.check,
            ),
          );
    } catch (e) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: "Error: ${e.toString().replaceFirst('Exception: ', '')}",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch the actual Riverpod generated provider for the BankAccountData
    final asyncData = ref.watch(bankAccountNotifierProvider);

    // --- Listen to data changes for pre-filling ---
    ref.listen<AsyncValue<BankAccountData>>(bankAccountNotifierProvider, (
      previous,
      next,
    ) {
      // Only pre-fill when data is successfully loaded AND we are not in the middle of a submission
      if (next.hasValue && !_isSaving) {
        _preFillControllers(next.value!);
      }
    });
    //

    return Scaffold(
      appBar: AppBar(title: const Text("Bank Account Details")),
      body: Stack(
        children: [
          asyncData.when(
            loading:
                () => const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Loading existing bank details...'),
                    ],
                  ),
                ),
            error:
                (e, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Failed to load details: ${e.toString()}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed:
                              () => ref.invalidate(bankAccountNotifierProvider),
                          child: const Text('Retry Load'),
                        ),
                      ],
                    ),
                  ),
                ),
            data: (_) {
              // Data is guaranteed to be available here
              return Form(
                key: _formKey,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: "Account Name",
                            border: OutlineInputBorder(),
                          ),
                          validator:
                              (v) =>
                                  v!.isEmpty
                                      ? "Account Name is required"
                                      : null,
                        ),
                        const SizedBox(height: 20),
                        DropdownButtonFormField<BankModel>(
                          value: _selectedBank,
                          decoration: const InputDecoration(
                            labelText: "Select Bank",
                            border: OutlineInputBorder(),
                          ),
                          items:
                              _nigeriaBanks
                                  .map(
                                    (bank) => DropdownMenuItem(
                                      value: bank,
                                      child: Text(bank.name),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (value) {
                            if (mounted) {
                              setState(() => _selectedBank = value);
                            }
                          },
                          validator:
                              (v) => v == null ? "Please select a bank" : null,
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          keyboardType: TextInputType.number,
                          controller: _accountNumberController,
                          decoration: const InputDecoration(
                            labelText: "Account Number",
                            border: OutlineInputBorder(),
                          ),
                          validator:
                              (v) =>
                                  v!.length != 10
                                      ? "Account Number must be 10 digits"
                                      : null,
                        ),
                        const SizedBox(height: 40),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child:
                                _isSaving
                                    ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 3,
                                      ),
                                    )
                                    : const Text(
                                      "Save Account Details",
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          NotificationTab(),
        ],
      ),
    );
  }
}
