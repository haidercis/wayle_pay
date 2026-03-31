import '../core/json_utils.dart';
import 'common.dart';

class ProductInventory {
  const ProductInventory(this.raw);

  factory ProductInventory.fromJson(Object? json) {
    return ProductInventory(mapOrEmpty(json));
  }

  final JsonMap raw;
}

class Product {
  const Product({
    required this.id,
    required this.name,
    this.price,
    this.url,
    this.status,
    this.image,
    this.tags,
    this.description,
    this.createdAt,
    this.updatedAt,
    this.productType,
    this.downloadable,
    this.discountType,
    this.discountExpiry,
    this.discountValue,
    this.inventories = const <ProductInventory>[],
    this.quantity,
    this.unlimited,
    this.notifyOn,
  });

  factory Product.fromJson(Object? json) {
    final map = mapOrEmpty(json);

    return Product(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      price: stringOrNull(map['price']),
      url: uriOrNull(map['url']),
      status: stringOrNull(map['status']),
      image: uriOrNull(map['image']),
      tags: stringOrNull(map['tags']),
      description: stringOrNull(map['description']),
      createdAt: dateTimeOrNull(map['createdAt']),
      updatedAt: dateTimeOrNull(map['updatedAt']),
      productType: stringOrNull(map['productType']),
      downloadable: uriOrNull(map['downloadable']),
      discountType: stringOrNull(map['discountType']),
      discountExpiry: dateTimeOrNull(map['discountExpiry']),
      discountValue: stringOrNull(map['discountValue']),
      inventories: listOf(map['inventories'], ProductInventory.fromJson),
      quantity: doubleOrNull(map['qt']),
      unlimited: boolOrNull(map['unlimited']),
      notifyOn: doubleOrNull(map['notifyOn']),
    );
  }

  final String id;
  final String name;
  final String? price;
  final Uri? url;
  final String? status;
  final Uri? image;
  final String? tags;
  final String? description;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? productType;
  final Uri? downloadable;
  final String? discountType;
  final DateTime? discountExpiry;
  final String? discountValue;
  final List<ProductInventory> inventories;
  final double? quantity;
  final bool? unlimited;
  final double? notifyOn;
}

class ListProductsQuery extends PaginationQuery {
  const ListProductsQuery({super.skip, super.take});
}
