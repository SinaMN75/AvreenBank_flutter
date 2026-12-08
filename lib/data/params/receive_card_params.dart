part of "../data.dart";

class ReceiveCardParams {
  ReceiveCardParams({
    required this.panId,
    required this.fileId,
  });

  factory ReceiveCardParams.fromJson(String str) => ReceiveCardParams.fromMap(json.decode(str));

  factory ReceiveCardParams.fromMap(Map<String, dynamic> json) => ReceiveCardParams(
    panId: json["panId"],
    fileId: json["fileId"],
  );

  final String panId;
  final String fileId;

  String toJson() => json.encode(toMap());

  Map<String, dynamic> toMap() => <String, dynamic>{
    "panId": panId,
    "fileId": fileId,
  };
}
