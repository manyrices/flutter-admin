import 'dart:ui';

class OrderQuery {
  int pageIndex;
  int pageSize;
  String name;

  OrderQuery({
    required this.pageIndex,
    required this.pageSize,
    required this.name,
  });
}

enum OrderStatus {
  all(
    label: '全部',
    textColor: Color(0xFF333333),
    bgColor: Color(0xFFF5F5F5),
    borderColor: Color(0xFFD9D9D9),
  ),
  pendingPayment(
    label: '待付款',
    textColor: Color(0xFFFA8C16),
    bgColor: Color(0xFFFFF7E6),
    borderColor: Color(0xFFFFD591),
  ),
  paid(
    label: '已付款',
    textColor: Color(0xFF1677FF),
    bgColor: Color(0xFFE6F4FF),
    borderColor: Color(0xFF91CAFF),
  ),
  processing(
    label: '处理中',
    textColor: Color(0xFF1677FF),
    bgColor: Color(0xFFE6F4FF),
    borderColor: Color(0xFF91CAFF),
  ),
  shipped(
    label: '已发货',
    textColor: Color(0xFF13C2C2),
    bgColor: Color(0xFFE6FFFB),
    borderColor: Color(0xFF87E8DE),
  ),
  delivered(
    label: '已送达',
    textColor: Color(0xFF52C41A),
    bgColor: Color(0xFFF6FFED),
    borderColor: Color(0xFFB7EB8F),
  ),
  cancelled(
    label: '已取消',
    textColor: Color(0xFF8C8C8C),
    bgColor: Color(0xFFFAFAFA),
    borderColor: Color(0xFFD9D9D9),
  ),
  refunding(
    label: '退款中',
    textColor: Color(0xFFFAAD14),
    bgColor: Color(0xFFFFFBE6),
    borderColor: Color(0xFFFFE58F),
  ),
  refunded(
    label: '退款完成',
    textColor: Color(0xFF722ED1),
    bgColor: Color(0xFFF9F0FF),
    borderColor: Color(0xFFD3ADF7),
  );

  const OrderStatus({
    required this.label,
    required this.textColor,
    required this.bgColor,
    required this.borderColor,
  });

  final String label;
  final Color textColor;
  final Color bgColor;
  final Color borderColor;

  static OrderStatus fromString(String? value) {
    return OrderStatus.values.firstWhere(
      (e) => e.name == value?.toLowerCase(),
      orElse: () => OrderStatus.cancelled,
    );
  }
}

class Order {
  Order({
    required this.pageIndex,
    required this.pageSize,
    required this.total,
    required this.totalPages,
    required this.list,
  });

  final int? pageIndex;
  final int? pageSize;
  final int? total;
  final int? totalPages;
  final List<OrderElement> list;

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      pageIndex: json["pageIndex"],
      pageSize: json["pageSize"],
      total: json["total"],
      totalPages: json["totalPages"],
      list: json["list"] == null
          ? []
          : List<OrderElement>.from(
              json["list"]!.map((x) => OrderElement.fromJson(x)),
            ),
    );
  }
}

class OrderElement {
  OrderElement({
    required this.id,
    required this.orderNumber,
    required this.shop,
    required this.status,
    required this.statusLabel,
    required this.paymentStatus,
    required this.fulfillmentStatus,
    required this.customer,
    required this.shippingAddress,
    required this.billingAddress,
    required this.amount,
    required this.items,
    required this.notes,
    required this.createdAt,
    required this.paidAt,
    required this.shippedAt,
    required this.deliveredAt,
  });

  final String? id;
  final String? orderNumber;
  final String? status;
  final String? statusLabel;
  final String? paymentStatus;
  final String? fulfillmentStatus;
  final Shop? shop;
  final Customer? customer;
  final IngAddress? shippingAddress;
  final IngAddress? billingAddress;
  final Amount? amount;
  final List<Item> items;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? paidAt;
  final DateTime? shippedAt;
  final DateTime? deliveredAt;

  OrderElement copyWith({
    String? id,
    String? orderNumber,
    String? status,
    String? statusLabel,
    String? paymentStatus,
    String? fulfillmentStatus,
    Shop? shop,
    Customer? customer,
    IngAddress? shippingAddress,
    IngAddress? billingAddress,
    Amount? amount,
    List<Item>? items,
    String? notes,
    DateTime? createdAt,
    DateTime? paidAt,
    DateTime? shippedAt,
    DateTime? deli,
  }) {
    return OrderElement(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      status: status ?? this.status,
      statusLabel: statusLabel ?? this.statusLabel,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      fulfillmentStatus: fulfillmentStatus ?? this.fulfillmentStatus,
      shop: shop ?? this.shop,
      customer: customer ?? this.customer,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      billingAddress: billingAddress ?? this.billingAddress,
      amount: amount ?? this.amount,
      items: items ?? this.items,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      paidAt: paidAt ?? this.paidAt,
      shippedAt: shippedAt ?? this.shippedAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
    );
  }

  factory OrderElement.fromJson(Map<String, dynamic> json) {
    return OrderElement(
      id: json["id"],
      orderNumber: json["orderNumber"],
      shop: json["shop"] == null ? null : Shop.fromJson(json["shop"]),
      status: json["status"],
      statusLabel: json["statusLabel"],
      paymentStatus: json["paymentStatus"],
      fulfillmentStatus: json["fulfillmentStatus"],
      customer: json["customer"] == null
          ? null
          : Customer.fromJson(json["customer"]),
      shippingAddress: json["shippingAddress"] == null
          ? null
          : IngAddress.fromJson(json["shippingAddress"]),
      billingAddress: json["billingAddress"] == null
          ? null
          : IngAddress.fromJson(json["billingAddress"]),
      amount: json["amount"] == null ? null : Amount.fromJson(json["amount"]),
      items: json["items"] == null
          ? []
          : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
      notes: json["notes"],
      createdAt: DateTime.tryParse(json["createdAt"] ?? ""),
      paidAt: DateTime.tryParse(json["paidAt"] ?? ""),
      shippedAt: DateTime.tryParse(json["shippedAt"] ?? ""),
      deliveredAt: DateTime.tryParse(json["deliveredAt"] ?? ""),
    );
  }
}

class Shop {
  Shop({required this.id, required this.name, required this.logo});
  final String id;
  final String name;
  final String logo;
  factory Shop.fromJson(Map<String, dynamic> json) {
    return Shop(id: json["id"], name: json["name"], logo: json["logo"]);
  }
}

class Amount {
  Amount({
    required this.currency,
    required this.subtotal,
    required this.discount,
    required this.shippingCost,
    required this.tax,
    required this.total,
    required this.paidAmount,
  });

  final String? currency;
  final String? subtotal;
  final String? discount;
  final String? shippingCost;
  final String? tax;
  final String? total;
  final String? paidAmount;

  factory Amount.fromJson(Map<String, dynamic> json) {
    return Amount(
      currency: json["currency"],
      subtotal: json["subtotal"],
      discount: json["discount"],
      shippingCost: json["shippingCost"],
      tax: json["tax"],
      total: json["total"],
      paidAmount: json["paidAmount"],
    );
  }
}

class IngAddress {
  IngAddress({
    required this.country,
    required this.province,
    required this.city,
    required this.district,
    required this.street,
    required this.postalCode,
    required this.recipient,
    required this.phone,
  });

  final String? country;
  final String? province;
  final String? city;
  final String? district;
  final String? street;
  final String? postalCode;
  final String? recipient;
  final String? phone;

  factory IngAddress.fromJson(Map<String, dynamic> json) {
    return IngAddress(
      country: json["country"],
      province: json["province"],
      city: json["city"],
      district: json["district"],
      street: json["street"],
      postalCode: json["postalCode"],
      recipient: json["recipient"],
      phone: json["phone"],
    );
  }
}

class Customer {
  Customer({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
  });

  final String? id;
  final String? name;
  final String? email;
  final String? phone;

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json["id"],
      name: json["name"],
      email: json["email"],
      phone: json["phone"],
    );
  }
}

class Item {
  Item({
    required this.productId,
    required this.sku,
    required this.name,
    required this.spec,
    required this.imageUrl,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  final String? productId;
  final String? sku;
  final String? name;
  final String? spec;
  final String? imageUrl;
  final int? quantity;
  final String? unitPrice;
  final String? totalPrice;

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      productId: json["productId"],
      sku: json["sku"],
      name: json["name"],
      spec: json["spec"],
      imageUrl: json["imageUrl"],
      quantity: json["quantity"],
      unitPrice: json["unitPrice"],
      totalPrice: json["totalPrice"],
    );
  }
}
