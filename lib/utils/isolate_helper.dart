import 'package:flutter/foundation.dart';
import '../models/item_model.dart';

// Isolate uchun top-level function
List<ItemModel> parseAndExpandInIsolate(Map<String, dynamic> params) {
  final jsonList = params['jsonList'] as List<dynamic>;
  final expandCount = params['expandCount'] as int;
  
  // 1. Expand qilish (og'ir ish)
  final expandedData = jsonList
      .expand((item) => List.filled(expandCount, item))
      .toList();
  
  // 2. Parse qilish (og'ir ish)
  return expandedData
      .map((json) => ItemModel.fromJson(json as Map<String, dynamic>))
      .toList();
}

// Compute bilan ishlatish uchun
Future<List<ItemModel>> parseWithIsolate(List<dynamic> jsonList, int expandCount) async {
  return await compute(parseAndExpandInIsolate, {
    'jsonList': jsonList,
    'expandCount': expandCount,
  });
}

// Main thread'da ishlash (UI qotadi)
List<ItemModel> parseOnMainThread(List<dynamic> jsonList, int expandCount) {
  // 1. Expand qilish (UI qotadi bu yerda)
  final expandedData = jsonList
      .expand((item) => List.filled(expandCount, item))
      .toList();
  
  // 2. Parse qilish (UI qotadi bu yerda ham)
  return expandedData
      .map((json) => ItemModel.fromJson(json as Map<String, dynamic>))
      .toList();
}