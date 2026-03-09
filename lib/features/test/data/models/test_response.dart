import 'package:json_annotation/json_annotation.dart';
part 'test_response.g.dart';


@JsonSerializable()
class TestResponse {
  @JsonKey(name: 'message')
  final String? message;
  @JsonKey(name: 'status_code')
  final int? statusCode;
  @JsonKey(name: 'is_success')
  final bool? isSuccess;
  @JsonKey(name: 'data')
  final dynamic data;

  TestResponse({
    this.message,
    this.statusCode,
    this.isSuccess,
    this.data,
  });

  factory TestResponse.fromJson(Map<String, dynamic> json) =>
      _$TestResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TestResponseToJson(this);
}
