// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Amount _$AmountFromJson(Map<String, dynamic> json) => Amount(
  currency: json['currency'] as String?,
  subtotal: json['subtotal'] as String?,
  discount: json['discount'] as String?,
  shippingCost: json['shippingCost'] as String?,
  tax: json['tax'] as String?,
  total: json['total'] as String?,
  paidAmount: json['paidAmount'] as String?,
);

Map<String, dynamic> _$AmountToJson(Amount instance) => <String, dynamic>{
  'currency': instance.currency,
  'subtotal': instance.subtotal,
  'discount': instance.discount,
  'shippingCost': instance.shippingCost,
  'tax': instance.tax,
  'total': instance.total,
  'paidAmount': instance.paidAmount,
};
