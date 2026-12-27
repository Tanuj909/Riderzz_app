import 'package:riderzz_app/core/models/admin_withdrawal_model.dart' show PayoutStatus;

class CustomerWalletWithdrawalModel {
  final int? withdrawalId;
  final int? bankAccountId;
  final String? bankName;
  final String? accountNumberLast4;
  final double amount;
  final PayoutStatus status;
  final String rawStatus;
  final String? withdrawalMethod;
  final String? payoutReference;
  final String? remarks;
  final String? failureReason;
  final String? createdAt;
  final String? processedAt;

  CustomerWalletWithdrawalModel({
    this.withdrawalId,
    this.bankAccountId,
    this.bankName,
    this.accountNumberLast4,
    required this.amount,
    required this.status,
    required this.rawStatus,
    this.withdrawalMethod,
    this.payoutReference,
    this.remarks,
    this.failureReason,
    this.createdAt,
    this.processedAt,
  });

  factory CustomerWalletWithdrawalModel.fromJson(Map<String, dynamic> json) {
    final statusStr = json['status']?.toString() ?? 'PENDING';
    final PayoutStatus status = PayoutStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == statusStr.toLowerCase(),
      orElse: () => PayoutStatus.pending,
    );

    return CustomerWalletWithdrawalModel(
      withdrawalId: (json['withdrawalId'] as num?)?.toInt() ?? (json['id'] as num?)?.toInt(),
      bankAccountId: (json['bankAccountId'] as num?)?.toInt(),
      bankName: json['bankName']?.toString(),
      accountNumberLast4: json['accountNumberLast4']?.toString(),
      amount: (json['amount'] as num?)?.toDouble() ??
          double.tryParse(json['amount']?.toString() ?? '0') ??
          0.0,
      status: status,
      rawStatus: statusStr,
      withdrawalMethod: json['withdrawalMethod']?.toString(),
      payoutReference: json['payoutReference']?.toString(),
      remarks: json['remarks']?.toString(),
      failureReason: json['failureReason']?.toString(),
      createdAt: json['createdAt']?.toString(),
      processedAt: json['processedAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'withdrawalId': withdrawalId,
      'bankAccountId': bankAccountId,
      'bankName': bankName,
      'accountNumberLast4': accountNumberLast4,
      'amount': amount,
      'status': rawStatus,
      'withdrawalMethod': withdrawalMethod,
      'payoutReference': payoutReference,
      'remarks': remarks,
      'failureReason': failureReason,
      'createdAt': createdAt,
      'processedAt': processedAt,
    };
  }
}
