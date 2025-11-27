class ApiService {
  Future<List<dynamic>> fetchData() async {
    try {
      await Future.delayed(const Duration(seconds: 1));
      
      final mockData = List.generate(
        10000, 
        (index) => {
          'id': index + 1,
          'title': 'Mahsulot ${index + 1}',
          'description':
              'Bu ${index + 1}-chi mahsulotning tavsifi. Bu juda qiziqarli va foydali mahsulot hisoblanadi.',
          'category': 'Kategoriya ${(index % 5) + 1}',
          'price': (100 + index * 10).toDouble(),
          'stock': 50 + index,
        },
      );
      
      print('📡 API: ${mockData.length} ta item qaytardi');
      return mockData;
    } catch (e) {
      throw Exception('Ma\'lumotlarni yuklashda xatolik: $e');
    }
  }
}