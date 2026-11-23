part of "../data.dart";

extension TransactionDetailResponseExtension on TransactionDetailResponse {
  String transactionTypeName() {
    switch (transactionType) {
      case "000000":
        return U.s.purchase;
      default:
        return transactionType ?? "";
    }
  }

  String receiptText() => <String>[
    U.s.transactionReceipt,
    if (merchantName.isNotNullOrEmpty()) "${U.s.merchant}: $merchantName",
    if (transactionType.isNotNullOrEmpty()) "${U.s.transactionType}: ${transactionTypeName()}",
    if (stan.isNotNullOrEmpty()) "${U.s.traceNumber}: $stan",
    if ((discountAmount ?? 0) > 0) "${U.s.discount}: ${discountAmount.rial()}",
    if (loanId.isNotNullOrEmpty()) "${U.s.loanId}: $loanId",
    ...accountTypes.map((TransactionAccount e) => "${e.accountTypeName ?? e.accountType ?? ""}: ${e.amount.rial()}"),
    if (logMessage.isNotNullOrEmpty()) "${U.s.description}: $logMessage",
  ].join("\n");
}

class TransactionDetailResponse {
  TransactionDetailResponse({
    this.logId,
    this.fileId,
    this.logMessage,
    this.transactionType,
    this.merchantName,
    this.stan,
    this.discountAmount,
    this.loanId,
    this.accountTypes = const <TransactionAccount>[],
  });

  factory TransactionDetailResponse.fromJson(String str) => TransactionDetailResponse.fromMap(json.decode(str));

  factory TransactionDetailResponse.fromMap(Map<String, dynamic> json) => TransactionDetailResponse(
    logId: json["logId"],
    fileId: json["fileId"],
    logMessage: json["logMessage"],
    transactionType: json["transactionType"],
    merchantName: json["merchantName"],
    stan: json["stan"],
    discountAmount: (json["discountAmount"] as num?)?.toInt(),
    loanId: json["loanId"],
    accountTypes: json["accountTypes"] == null ? <TransactionAccount>[] : List<TransactionAccount>.from(json["accountTypes"].map(TransactionAccount.fromMap)),
  );

  final String? logId;
  final String? fileId;
  final String? logMessage;
  final String? transactionType;
  final String? merchantName;
  final String? stan;
  final int? discountAmount;
  final String? loanId;
  final List<TransactionAccount> accountTypes;

  String toJson() => json.encode(toMap());

  Map<String, dynamic> toMap() => <String, dynamic>{
    "logId": logId,
    "fileId": fileId,
    "logMessage": logMessage,
    "transactionType": transactionType,
    "merchantName": merchantName,
    "stan": stan,
    "discountAmount": discountAmount,
    "loanId": loanId,
    "accountTypes": List<dynamic>.from(accountTypes.map((TransactionAccount x) => x.toMap())),
  };
}

class TransactionAccount {
  TransactionAccount({
    this.accountType,
    this.accountTypeName,
    this.amount,
  });

  factory TransactionAccount.fromJson(String str) => TransactionAccount.fromMap(json.decode(str));

  factory TransactionAccount.fromMap(dynamic json) => TransactionAccount(
    accountType: json["accountType"],
    accountTypeName: json["accountTypeName"],
    amount: (json["amount"] as num?)?.toInt(),
  );

  final String? accountType;
  final String? accountTypeName;
  final int? amount;

  String toJson() => json.encode(toMap());

  Map<String, dynamic> toMap() => <String, dynamic>{
    "accountType": accountType,
    "accountTypeName": accountTypeName,
    "amount": amount,
  };
}
