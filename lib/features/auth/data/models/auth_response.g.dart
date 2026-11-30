// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthResponse _$AuthResponseFromJson(
        Map<String, dynamic> json) =>
    AuthResponse(
      message: json['message'] as String?,
      statusCode: (json['status_code'] as num?)?.toInt(),
      isSuccess: json['is_success'] as bool?,
      data: json['data']
    );

Map<String, dynamic> _$AuthResponseToJson(
        AuthResponse instance) =>
    <String, dynamic>{
      'issuccess': instance.isSuccess,
      'statusCode': instance.statusCode,
      'message': instance.message,
      'data': instance.data,
    };
