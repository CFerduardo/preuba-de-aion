enum PaymentFlowType {
  purchase,
  mobilePayment,
}

class PaymentOrder {
  final String id;
  final PaymentFlowType flowType;
  final String concept;
  final double amountBs;
  final String bankCode;
  final String bankName;
  final String destinationPhone;
  final String destinationId;
  final String? referenceNumber;
  final String? screenshotPath;
  final DateTime createdAt;

  const PaymentOrder({
    required this.id,
    required this.flowType,
    required this.concept,
    required this.amountBs,
    required this.bankCode,
    required this.bankName,
    required this.destinationPhone,
    required this.destinationId,
    required this.createdAt,
    this.referenceNumber,
    this.screenshotPath,
  });

  PaymentOrder copyWith({
    String? referenceNumber,
    String? screenshotPath,
  }) {
    return PaymentOrder(
      id: id,
      flowType: flowType,
      concept: concept,
      amountBs: amountBs,
      bankCode: bankCode,
      bankName: bankName,
      destinationPhone: destinationPhone,
      destinationId: destinationId,
      createdAt: createdAt,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      screenshotPath: screenshotPath ?? this.screenshotPath,
    );
  }
}