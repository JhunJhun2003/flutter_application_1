// model/Product.dart
class Product {
  int? id;
  String? productName;
  String? price;
  String? cost;
  String? description;
  String? warranty;
  String? rating;
  String? made;
  String? brand;
  String? category;
  String? images;
  String? publicIds;
  String? types;
  String? colors;
  String? sizes;
  String? weights;
  String? totalStock;
  String? status;
  String? tags;

  Product({
    this.id,
    this.productName,
    this.price,
    this.cost,
    this.description,
    this.warranty,
    this.rating,
    this.made,
    this.brand,
    this.category,
    this.images,
    this.publicIds,
    this.types,
    this.colors,
    this.sizes,
    this.weights,
    this.totalStock,
    this.status,
    this.tags,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json["id"] as int?,
      productName: json["productName"]?.toString(),
      price: json["price"]?.toString(),
      cost: json["cost"]?.toString(),
      description: json["description"]?.toString(),
      warranty: json["warranty"]?.toString(),
      rating: json["rating"]?.toString(),
      made: json["made"]?.toString(),
      brand: json["brand"]?.toString(),
      category: json["category"]?.toString(),
      images: json["images"]?.toString(),
      publicIds: json["public_ids"]?.toString(),
      types: json["types"]?.toString(),
      colors: json["colors"]?.toString(),
      sizes: json["sizes"]?.toString(),
      weights: json["weights"]?.toString(),
      totalStock: json["total_stock"]?.toString(),
      status: json["status"]?.toString(),
      tags: json["tags"]?.toString(),
    );
  }

  // Helper method to convert price to double
  double get priceAsDouble => double.tryParse(price ?? '0') ?? 0.0;
  
  // Helper method to convert cost to double
  double get costAsDouble => double.tryParse(cost ?? '0') ?? 0.0;
  
  // Helper method to convert rating to double
  double get ratingAsDouble => double.tryParse(rating ?? '0') ?? 0.0;
  
  // Helper method to get available status as bool
  bool get isAvailable => status == "isAvailable";
  
  // Helper method to get formatted price
  String get formattedPrice => "\$${priceAsDouble.toStringAsFixed(2)}";
}
// {
//     "status": "success",
//     "message": "Products shown successfully",
//     "data": [
//         {
//             "id": 1,
//             "productName": "FirstProductNmae",
//             "price": "1000000.00",
//             "cost": "1234567.00",
//             "description": "descriptiondescriptiondescriptiondescription",
//             "warranty": "warrantywarranty",
//             "rating": "2.3",
//             "made": "Myanmar",
//             "brand": "Myanmar",
//             "category": "Boxing",
//             "images": "https://res.cloudinary.com/drehgbauv/image/upload/v1775359260/products_images/dzw6bb3rygu0rok4rkaq.jpg",
//             "public_ids": "products_images/dzw6bb3rygu0rok4rkaq",
//             "types": "Feature",
//             "colors": "blue",
//             "sizes": "3.7",
//             "weights": "2.30",
//             "total_stock": "8",
//             "status": "isAvailable",
//             "tags": "special promotion"
//         }]
// }