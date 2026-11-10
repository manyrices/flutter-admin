class QueryQuery {
  int pageIndex;
  int pageSize;
  String name;

  QueryQuery({
    required this.pageIndex,
    required this.pageSize,
    required this.name,
  });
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
    final List<ListElement> list;

    factory Order.fromJson(Map<String, dynamic> json){ 
        return Order(
            pageIndex: json["pageIndex"],
            pageSize: json["pageSize"],
            total: json["total"],
            totalPages: json["totalPages"],
            list: json["list"] == null ? [] : List<ListElement>.from(json["list"]!.map((x) => ListElement.fromJson(x))),
        );
    }

}

class ListElement {
    ListElement({
        required this.id,
        required this.orderNumber,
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

    factory ListElement.fromJson(Map<String, dynamic> json){ 
        return ListElement(
            id: json["id"],
            orderNumber: json["orderNumber"],
            status: json["status"],
            statusLabel: json["statusLabel"],
            paymentStatus: json["paymentStatus"],
            fulfillmentStatus: json["fulfillmentStatus"],
            customer: json["customer"] == null ? null : Customer.fromJson(json["customer"]),
            shippingAddress: json["shippingAddress"] == null ? null : IngAddress.fromJson(json["shippingAddress"]),
            billingAddress: json["billingAddress"] == null ? null : IngAddress.fromJson(json["billingAddress"]),
            amount: json["amount"] == null ? null : Amount.fromJson(json["amount"]),
            items: json["items"] == null ? [] : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
            notes: json["notes"],
            createdAt: DateTime.tryParse(json["createdAt"] ?? ""),
            paidAt: DateTime.tryParse(json["paidAt"] ?? ""),
            shippedAt: DateTime.tryParse(json["shippedAt"] ?? ""),
            deliveredAt: DateTime.tryParse(json["deliveredAt"] ?? ""),
        );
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

    factory Amount.fromJson(Map<String, dynamic> json){ 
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

    factory IngAddress.fromJson(Map<String, dynamic> json){ 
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

    factory Customer.fromJson(Map<String, dynamic> json){ 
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
        required this.imageUrl,
        required this.quantity,
        required this.unitPrice,
        required this.totalPrice,
    });

    final String? productId;
    final String? sku;
    final String? name;
    final String? imageUrl;
    final int? quantity;
    final String? unitPrice;
    final String? totalPrice;

    factory Item.fromJson(Map<String, dynamic> json){ 
        return Item(
            productId: json["productId"],
            sku: json["sku"],
            name: json["name"],
            imageUrl: json["imageUrl"],
            quantity: json["quantity"],
            unitPrice: json["unitPrice"],
            totalPrice: json["totalPrice"],
        );
    }

}
