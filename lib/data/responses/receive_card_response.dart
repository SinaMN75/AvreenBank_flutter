part of "../data.dart";

class ReceiveCardResponse {
  final bool? result;

  ReceiveCardResponse({
    this.result,
  });

  factory ReceiveCardResponse .fromJson(String str) => ReceiveCardResponse.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ReceiveCardResponse.fromMap(Map<String, dynamic> json) => ReceiveCardResponse(
    result: json["result"],
  );

  Map<String, dynamic> toMap() => <String, dynamic>{
    "result": result,
  };
}