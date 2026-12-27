import 'package:flutter/material.dart';
import 'package:riderzz_app/features/user/wallet/data/models/customer_wallet_model.dart';
import 'package:riderzz_app/features/user/wallet/data/models/customer_wallet_withdrawal_model.dart';
import 'package:riderzz_app/features/user/wallet/data/models/customer_bank_account_model.dart';
import 'package:riderzz_app/features/user/wallet/data/repositories/customer_wallet_repository.dart';

class CustomerWalletProvider extends ChangeNotifier {
  final CustomerWalletRepository _repository;

  CustomerWalletProvider(this._repository);

  CustomerWalletModel? _wallet;
  bool _isLoading = false;
  bool _isCreatingWallet = false;
  bool _isWithdrawing = false;
  String? _errorMessage;

  CustomerBankAccountModel? _bankAccount;
  bool _isBankAccountLoading = false;
  bool _isSavingBankAccount = false;
  String? _bankAccountError;

  List<CustomerWalletWithdrawalModel> _withdrawals = [];
  bool _isWithdrawalsLoading = false;
  String? _withdrawalsError;

  CustomerWalletModel? get wallet => _wallet;
  bool get isLoading => _isLoading;
  bool get isCreatingWallet => _isCreatingWallet;
  bool get isWithdrawing => _isWithdrawing;
  String? get errorMessage => _errorMessage;

  bool get isWalletNotFound {
    if (_wallet != null) return false;
    if (_errorMessage == null) return false;
    final lower = _errorMessage!.toLowerCase();
    return lower.contains('not found') ||
        lower.contains('not exist') ||
        lower.contains('no wallet') ||
        lower.contains('does not exist') ||
        lower.contains('wallet not created') ||
        lower.contains('404');
  }

  CustomerBankAccountModel? get bankAccount => _bankAccount;
  bool get isBankAccountLoading => _isBankAccountLoading;
  bool get isSavingBankAccount => _isSavingBankAccount;
  String? get bankAccountError => _bankAccountError;

  List<CustomerWalletWithdrawalModel> get withdrawals => _withdrawals;
  bool get isWithdrawalsLoading => _isWithdrawalsLoading;
  String? get withdrawalsError => _withdrawalsError;

  Future<void> fetchCustomerWallet({bool force = false}) async {
    if (_wallet != null && !force) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _repository.fetchCustomerWallet();
      if (response.success && response.data != null) {
        _wallet = response.data;
        _errorMessage = null;
      } else {
        _errorMessage = response.message.isNotEmpty
            ? response.message
            : 'Failed to fetch wallet';
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createCustomerWallet() async {
    _isCreatingWallet = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _repository.createCustomerWallet();
      if (response.data != null) {
        _wallet = response.data;
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.message.isNotEmpty
            ? response.message
            : 'Failed to create wallet';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    } finally {
      _isCreatingWallet = false;
      notifyListeners();
    }
  }

  Future<void> fetchBankAccount({bool force = false}) async {
    if (_bankAccount != null && !force) return;

    _isBankAccountLoading = true;
    _bankAccountError = null;
    notifyListeners();

    try {
      final response = await _repository.fetchBankAccount();
      _bankAccount = response.data;
      _bankAccountError = null;
    } catch (e) {
      _bankAccountError = e.toString();
    } finally {
      _isBankAccountLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addBankAccount({
    required String accountHolderName,
    required String accountNumber,
    required String ifscCode,
    required String bankName,
    String? bankRegisteredPhone,
  }) async {
    _isSavingBankAccount = true;
    _bankAccountError = null;
    notifyListeners();

    try {
      final response = await _repository.addBankAccount(
        accountHolderName: accountHolderName,
        accountNumber: accountNumber,
        ifscCode: ifscCode,
        bankName: bankName,
        bankRegisteredPhone: bankRegisteredPhone,
      );
      if (response.data != null) {
        _bankAccount = response.data;
        _bankAccountError = null;
        return true;
      } else {
        _bankAccountError = response.message.isNotEmpty ? response.message : 'Failed to add bank account';
        return false;
      }
    } catch (e) {
      _bankAccountError = e.toString();
      return false;
    } finally {
      _isSavingBankAccount = false;
      notifyListeners();
    }
  }

  Future<bool> updateBankAccount({
    required String accountHolderName,
    required String accountNumber,
    required String ifscCode,
    required String bankName,
    String? bankRegisteredPhone,
  }) async {
    _isSavingBankAccount = true;
    _bankAccountError = null;
    notifyListeners();

    try {
      final response = await _repository.updateBankAccount(
        accountHolderName: accountHolderName,
        accountNumber: accountNumber,
        ifscCode: ifscCode,
        bankName: bankName,
        bankRegisteredPhone: bankRegisteredPhone,
      );
      if (response.data != null) {
        _bankAccount = response.data;
        _bankAccountError = null;
        return true;
      } else {
        _bankAccountError = response.message.isNotEmpty ? response.message : 'Failed to update bank account';
        return false;
      }
    } catch (e) {
      _bankAccountError = e.toString();
      return false;
    } finally {
      _isSavingBankAccount = false;
      notifyListeners();
    }
  }

  Future<bool> deleteBankAccount() async {
    _isSavingBankAccount = true;
    _bankAccountError = null;
    notifyListeners();

    try {
      await _repository.deleteBankAccount();
      _bankAccount = null;
      _bankAccountError = null;
      return true;
    } catch (e) {
      _bankAccountError = e.toString();
      return false;
    } finally {
      _isSavingBankAccount = false;
      notifyListeners();
    }
  }

  Future<CustomerWalletWithdrawalModel?> requestWithdrawal(double amount) async {
    _isWithdrawing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _repository.requestWithdrawal(amount: amount);
      if (response.success && response.data != null) {
        // Refresh balance after initiating withdrawal
        await fetchCustomerWallet(force: true);
        return response.data;
      } else {
        _errorMessage = response.message.isNotEmpty
            ? response.message
            : 'Withdrawal request failed';
        return null;
      }
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isWithdrawing = false;
      notifyListeners();
    }
  }

  Future<void> fetchWithdrawals({bool force = false}) async {
    if (_withdrawals.isNotEmpty && !force) return;

    _isWithdrawalsLoading = true;
    _withdrawalsError = null;
    notifyListeners();

    try {
      final response = await _repository.fetchWithdrawals();
      _withdrawals = response.data ?? [];
      _withdrawalsError = null;
    } catch (e) {
      _withdrawalsError = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isWithdrawalsLoading = false;
      notifyListeners();
    }
  }

  void clearData() {
    _wallet = null;
    _bankAccount = null;
    _withdrawals = [];
    _isLoading = false;
    _isCreatingWallet = false;
    _isWithdrawing = false;
    _isBankAccountLoading = false;
    _isSavingBankAccount = false;
    _isWithdrawalsLoading = false;
    _errorMessage = null;
    _bankAccountError = null;
    _withdrawalsError = null;
    notifyListeners();
  }
}
