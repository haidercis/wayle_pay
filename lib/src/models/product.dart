import '../core/json_utils.dart';
import 'common.dart';

/// Raw inventory payload attached to a product.
class ProductInventory {
  /// Creates a product inventory wrapper.
  const ProductInventory(this.raw);

  /// Parses product inventory from JSON.
  factory ProductInventory.fromJson(Object? json) {
    return ProductInventory(mapOrEmpty(json));
  }

  /// Unmodified inventory payload returned by the API.
  final JsonMap raw;
}

/// Product returned by the Wayl merchant API.
class Product {
  /// Creates a product model.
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

  /// Parses a product from JSON.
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

  /// Unique product identifier.
  final String id;

  /// Product name.
  final String name;

  /// Product price as returned by the API.
  final String? price;

  /// Product URL.
  final Uri? url;

  /// Product status.
  final String? status;

  /// Product image URL.
  final Uri? image;

  /// Product tags.
  final String? tags;

  /// Product description.
  final String? description;

  /// Creation timestamp.
  final DateTime? createdAt;

  /// Last update timestamp.
  final DateTime? updatedAt;

  /// Product type returned by the API.
  final String? productType;

  /// Downloadable asset URL, when applicable.
  final Uri? downloadable;

  /// Discount type, when applicable.
  final String? discountType;

  /// Discount expiry time.
  final DateTime? discountExpiry;

  /// Discount value.
  final String? discountValue;

  /// Product inventories.
  final List<ProductInventory> inventories;

  /// Available quantity.
  final double? quantity;

  /// Whether the product has unlimited inventory.
  final bool? unlimited;

  /// Stock threshold for notifications.
  final double? notifyOn;
}

/// Query parameters used when listing products.
class ListProductsQuery extends PaginationQuery {
  /// Creates a list-products query.
  const ListProductsQuery({super.skip, super.take});
}
