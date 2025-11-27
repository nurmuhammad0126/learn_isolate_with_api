// ItemModel - JSON dan ma'lumotlarni parse qilish uchun model class
// Bu class JSON objectni Dart objectiga aylantiradi

class ItemModel {
  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final int stock;

  ItemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.stock,
  });

  // JSON dan model yaratish - factory constructor
  // Bu metod JSON mapni ItemModel objectiga aylantiradi
  // fromJson() metodi JSON formatidagi ma'lumotlarni Dart objectiga o'girish uchun ishlatiladi
  // Har bir JSON field mos Dart propertyga map qilinadi
  factory ItemModel.fromJson(Map<String, dynamic> json) {
    return ItemModel(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toDouble(), // num dan double ga o'tkazish
      stock: json['stock'] as int,
    );
  }

  // Modelni JSON ga aylantirish (agar kerak bo'lsa)
  // toJson() metodi Dart objectni JSON formatiga o'girish uchun ishlatiladi
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'stock': stock,
    };
  }
}

