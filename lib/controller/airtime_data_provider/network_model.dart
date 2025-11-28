// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'network_model.freezed.dart';
part 'network_model.g.dart';

@freezed
class NetworkModel with _$NetworkModel {
  const factory NetworkModel({
    required int id,
    required String network,
    required String status,
    required String airtime,
    required String data,
    required String prefix,
    @JsonKey(name: 'created_at') required String createdAt,
    @JsonKey(name: 'updated_at') required String updatedAt,
  }) = _NetworkModel;

  factory NetworkModel.fromJson(Map<String, dynamic> json) =>
      _$NetworkModelFromJson(json);
}
