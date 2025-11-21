import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';

import 'package:maxplug/controller/bank_provider/bank_account_provider.dart';
import 'package:maxplug/controller/bank_provider/bank_verification_provider.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class UpdateBankAccountScreen extends ConsumerStatefulWidget {
  const UpdateBankAccountScreen({super.key});

  @override
  ConsumerState<UpdateBankAccountScreen> createState() =>
      _UpdateBankAccountScreenState();
}

class _UpdateBankAccountScreenState
    extends ConsumerState<UpdateBankAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _accountNumberController = TextEditingController();
  final _searchController = TextEditingController();

  BankData? _selectedBank;
  bool _isSaving = false;
  bool _isVerifying = false;
  bool _isLoadingExistingDetails = true;
  String _searchQuery = '';

  // To store existing account details
  Map<String, dynamic>? _existingAccountDetails;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(bankAccountNotifierProvider);
      _loadExistingAccountDetails();
    });
  }

  @override
  void dispose() {
    _accountNumberController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Loads existing account details from the server
  Future<void> _loadExistingAccountDetails() async {
    setState(() {
      _isLoadingExistingDetails = true;
    });

    try {
      final details =
          await ref
              .read(bankAccountNotifierProvider.notifier)
              .getExistingAccountDetails();

      if (details != null && mounted) {
        setState(() {
          _existingAccountDetails = details;
          // Pre-fill the account number if it exists
          if (details['accountNumber'] != null) {
            _accountNumberController.text = details['accountNumber'];
          }
        });

        // Try to match and select the bank from the list
        _preselectBankFromExistingDetails();
      }
    } catch (e) {
      // Handle error silently or show a notification
      debugPrint('Error loading existing account details: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingExistingDetails = false;
        });
      }
    }
  }

  /// Preselects the bank based on existing account details
  void _preselectBankFromExistingDetails() {
    if (_existingAccountDetails == null) return;

    final banksAsync = ref.read(bankListProvider);
    banksAsync.whenData((banks) {
      final bankName = _existingAccountDetails!['bankName'];
      if (bankName != null) {
        final matchingBank = banks.firstWhere(
          (bank) => bank.name.toLowerCase() == bankName.toLowerCase(),
          orElse: () => banks.first,
        );

        if (mounted) {
          setState(() {
            _selectedBank = matchingBank;
          });
        }
      }
    });
  }

  /// Verifies the account number with the selected bank
  Future<void> _verifyAccount() async {
    if (_selectedBank == null) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: "Please select a bank first.",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    final accountNumber = _accountNumberController.text.trim();
    if (accountNumber.isEmpty || accountNumber.length != 10) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: "Please enter a valid 10-digit account number.",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    setState(() {
      _isVerifying = true;
    });

    try {
      await ref
          .read(accountVerificationProvider.notifier)
          .verifyAccount(
            bankCode: _selectedBank!.code,
            accountNumber: accountNumber,
          );
    } finally {
      if (mounted) {
        setState(() {
          _isVerifying = false;
        });
      }
    }
  }

  /// Saves the verified account details
  Future<void> _submit() async {
    final verificationResult = ref.read(accountVerificationProvider);

    if (verificationResult == null || !verificationResult.isSuccess) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: "Please verify your account details first.",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    if (!_formKey.currentState!.validate() || _selectedBank == null) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: "Please fill all fields correctly.",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final message = await ref
          .read(bankAccountNotifierProvider.notifier)
          .updateDetails(
            accountName: verificationResult.accountName!,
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

      // Reset verification state after successful save
      ref.read(accountVerificationProvider.notifier).reset();

      // Reload existing account details
      await _loadExistingAccountDetails();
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

  /// Shows bottom sheet with bank list
  void _showBankListBottomSheet(List<BankData> banks) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredBanks =
                banks.where((bank) {
                  return bank.name.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  );
                }).toList();

            return DraggableScrollableSheet(
              initialChildSize: 0.9,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              expand: false,
              builder: (context, scrollController) {
                return Column(
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          bottom: BorderSide(color: Colors.grey.shade200),
                        ),
                      ),
                      child: Column(
                        children: [
                          // Drag handle
                          Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Title
                          Row(
                            children: [
                              const Text(
                                'Select Bank',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(Icons.close),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Search field
                          TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Search banks...',
                              prefixIcon: const Icon(Icons.search),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                            onChanged: (value) {
                              setModalState(() {
                                _searchQuery = value;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    // Bank list
                    Expanded(
                      child:
                          filteredBanks.isEmpty
                              ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.search_off,
                                      size: 64,
                                      color: Colors.grey.shade400,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'No banks found',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                              : ListView.builder(
                                controller: scrollController,
                                itemCount: filteredBanks.length,
                                itemBuilder: (context, index) {
                                  final bank = filteredBanks[index];
                                  return ListTile(
                                    leading: Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        color: Colors.grey.shade100,
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          bank.bankUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder: (
                                            context,
                                            error,
                                            stack,
                                          ) {
                                            return Icon(
                                              Icons.account_balance,
                                              color: Colors.grey.shade400,
                                            );
                                          },
                                          loadingBuilder: (
                                            context,
                                            child,
                                            progress,
                                          ) {
                                            if (progress == null) return child;
                                            return Center(
                                              child: SizedBox(
                                                width: 20,
                                                height: 20,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  value:
                                                      progress.expectedTotalBytes !=
                                                              null
                                                          ? progress
                                                                  .cumulativeBytesLoaded /
                                                              progress
                                                                  .expectedTotalBytes!
                                                          : null,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      bank.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    trailing:
                                        _selectedBank?.code == bank.code
                                            ? const Icon(
                                              Icons.check_circle,
                                              color: Colors.green,
                                            )
                                            : null,
                                    onTap: () {
                                      setState(() {
                                        _selectedBank = bank;
                                        // Reset verification when bank changes
                                        ref
                                            .read(
                                              accountVerificationProvider
                                                  .notifier,
                                            )
                                            .reset();
                                      });
                                      Navigator.pop(context);
                                      _searchController.clear();
                                      _searchQuery = '';
                                    },
                                  );
                                },
                              ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final banksAsync = ref.watch(bankListProvider);
    final verificationResult = ref.watch(accountVerificationProvider);

    return Scaffold(
      appBar: const CustomAppbar(title: "Bank Account Details"),
      body: Stack(
        children: [
          banksAsync.when(
            loading:
                () => const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Loading banks...'),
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
                          'Failed to load banks, kindly check your network connectivity and retry',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => ref.invalidate(bankListProvider),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
            data: (banks) {
              return Form(
                key: _formKey,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Existing Account Details Card (if available)
                        if (_existingAccountDetails != null &&
                            !_isLoadingExistingDetails) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.blue.shade200,
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      color: Colors.blue.shade700,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Current Account Details',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Colors.blue.shade900,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                _buildDetailRow(
                                  'Account Name:',
                                  _existingAccountDetails!['accountName'] ??
                                      'N/A',
                                ),
                                const SizedBox(height: 8),
                                _buildDetailRow(
                                  'Bank Name:',
                                  _existingAccountDetails!['bankName'] ?? 'N/A',
                                ),
                                const SizedBox(height: 8),
                                _buildDetailRow(
                                  'Account Number:',
                                  _existingAccountDetails!['accountNumber'] ??
                                      'N/A',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Update Account Details',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],

                        // Bank Selection Card
                        InkWell(
                          onTap: () => _showBankListBottomSheet(banks),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                // Bank logo
                                if (_selectedBank != null)
                                  Container(
                                    width: 50,
                                    height: 50,
                                    margin: const EdgeInsets.only(right: 12),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: Colors.grey.shade100,
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        _selectedBank!.bankUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stack) {
                                          return Icon(
                                            Icons.account_balance,
                                            color: Colors.grey.shade400,
                                          );
                                        },
                                      ),
                                    ),
                                  )
                                else
                                  Container(
                                    width: 50,
                                    height: 50,
                                    margin: const EdgeInsets.only(right: 12),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: Colors.grey.shade100,
                                    ),
                                    child: Icon(
                                      Icons.account_balance,
                                      color: Colors.grey.shade400,
                                    ),
                                  ),
                                // Bank name or placeholder
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Select Bank',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _selectedBank?.name ?? 'Tap to select',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color:
                                              _selectedBank != null
                                                  ? Colors.black
                                                  : Colors.grey.shade400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                  color: Colors.grey.shade600,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Account Number Field
                        TextFormField(
                          keyboardType: TextInputType.number,
                          controller: _accountNumberController,
                          decoration: const InputDecoration(
                            labelText: "Account Number",
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.numbers),
                          ),
                          maxLength: 10,
                          onChanged: (_) {
                            // Reset verification when account number changes
                            ref
                                .read(accountVerificationProvider.notifier)
                                .reset();
                          },
                          validator:
                              (v) =>
                                  v!.length != 10
                                      ? "Account Number must be 10 digits"
                                      : null,
                        ),
                        const SizedBox(height: 12),

                        // Verify Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isVerifying ? null : _verifyAccount,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: secondaryLight,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child:
                                _isVerifying
                                    ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 3,
                                      ),
                                    )
                                    : const Text(
                                      "Verify Account",
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Verification Result Display
                        if (verificationResult != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color:
                                  verificationResult.isSuccess
                                      ? Colors.green.shade50
                                      : Colors.red.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color:
                                    verificationResult.isSuccess
                                        ? Colors.green
                                        : Colors.red,
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      verificationResult.isSuccess
                                          ? Icons.check_circle
                                          : Icons.error,
                                      color:
                                          verificationResult.isSuccess
                                              ? Colors.green
                                              : Colors.red,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      verificationResult.isSuccess
                                          ? "Verification Successful"
                                          : "Verification Failed",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color:
                                            verificationResult.isSuccess
                                                ? Colors.green.shade900
                                                : Colors.red.shade900,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  verificationResult.isSuccess
                                      ? "Account Name: ${verificationResult.accountName}"
                                      : verificationResult.errorMessage ?? "",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color:
                                        verificationResult.isSuccess
                                            ? Colors.green.shade900
                                            : Colors.red.shade900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],

                        // Save Button (only enabled after successful verification)
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed:
                                (verificationResult?.isSuccess ?? false)
                                    ? (_isSaving ? null : _submit)
                                    : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              disabledBackgroundColor: Colors.grey.shade300,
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
                                        fontSize: 14,
                                        color: Colors.white,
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

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.blue.shade900,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: TextStyle(fontSize: 14, color: Colors.blue.shade800),
          ),
        ),
      ],
    );
  }
}
