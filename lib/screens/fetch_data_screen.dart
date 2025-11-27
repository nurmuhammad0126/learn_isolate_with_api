import 'package:flutter/material.dart';
import '../models/item_model.dart';
import '../services/api_service.dart';
import '../utils/isolate_helper.dart';
import '../widgets/shimmer_loading.dart';

class FetchDataScreen extends StatefulWidget {
  const FetchDataScreen({super.key});
  @override
  State<FetchDataScreen> createState() => _FetchDataScreenState();
}

class _FetchDataScreenState extends State<FetchDataScreen> {
  final ApiService _apiService = ApiService();
  List<ItemModel> _data = [];
  bool _isLoading = false;
  String? _error;
  bool _useIsolate = false;
  final int _expandCount = 100; // Har bir elementni 1000 marta takrorlash

  Future<void> fetchData() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _data = [];
    });

    try {
      // API'dan data olish
      final jsonData = await _apiService.fetchData();

      if (_useIsolate) {
        // ✅ ISOLATE BILAN: Expand + Parse alohida thread'da
        // UI qotmaydi, animation ishlaydi
        final parsedData = await parseWithIsolate(jsonData, _expandCount);
        setState(() {
          _data = parsedData;
          _isLoading = false;
        });
      } else {
        // ❌ ISOLATESIZ: Expand + Parse main thread'da
        // UI qotadi, animation to'xtaydi
        final parsedData = parseOnMainThread(jsonData, _expandCount);
        
        setState(() {
          _data = parsedData;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Isolate Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // Isolate switch
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              children: [
                const Text('Isolate', style: TextStyle(fontSize: 12)),
                Switch(
                  value: _useIsolate,
                  onChanged: (value) {
                    setState(() {
                      _useIsolate = value;
                    });
                  },
                ),
              ],
            ),
          ),
          // Fetch button
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : fetchData,
              icon: const Icon(Icons.download, size: 18),
              label: const Text('Yuklash'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
      body: _buildBody(),
      // ⭐ ASOSIY TEST INDIKATORI: Bu animation qotishi/qotmasligi farqni ko'rsatadi
      floatingActionButton: _isLoading
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _useIsolate ? Colors.green : Colors.red,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 50,
                    height: 50,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _useIsolate ? 'SILLIQ' : 'QOTGAN',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Column(
        children: [
          const Expanded(child: ShimmerLoading()),
          // ⭐ TEST UCHUN: Rotating animation
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.amber.shade100,
            child: Row(
              children: [
                // 🎯 BU ANIMATION ISOLATESIZ QOTADI!
                const SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    strokeWidth: 6,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _useIsolate
                            ? '🟢 ISOLATE MODE: Animation silliq aylanadi'
                            : '🔴 MAIN THREAD: Animation qotib qoladi',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _useIsolate
                            ? 'Agar aylanayotgan bo\'lsa - UI responsive!'
                            : 'Agar to\'xtab qolsa - UI freeze!',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Xatolik yuz berdi',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: fetchData,
              child: const Text('Qayta Urinish'),
            ),
          ],
        ),
      );
    }

    if (_data.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.data_usage, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'Ma\'lumotlar topilmadi',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'Ma\'lumotlarni yuklash uchun yuqoridagi tugmani bosing',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // Info
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(horizontal: 32),
              decoration: BoxDecoration(
                color: _useIsolate
                    ? Colors.green.shade50
                    : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _useIsolate ? Colors.green : Colors.orange,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _useIsolate ? Icons.check_circle : Icons.warning,
                    color: _useIsolate ? Colors.green : Colors.orange,
                    size: 48,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _useIsolate
                        ? 'ISOLATE REJIMI'
                        : 'MAIN THREAD REJIMI',
                    style: TextStyle(
                      color: _useIsolate
                          ? Colors.green.shade900
                          : Colors.orange.shade900,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _useIsolate
                        ? 'Og\'ir ishlar alohida thread\'da bajariladi.\nUI qotmaydi, animation ishlaydi.'
                        : 'Og\'ir ishlar main thread\'da bajariladi.\nUI qotadi, animation to\'xtaydi.',
                    style: TextStyle(
                      color: _useIsolate
                          ? Colors.green.shade700
                          : Colors.orange.shade700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Data mavjud
    return Column(
      children: [
        // Info banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _useIsolate ? Colors.green.shade100 : Colors.orange.shade100,
            border: Border(
              bottom: BorderSide(
                color: _useIsolate ? Colors.green : Colors.orange,
                width: 2,
              ),
            ),
          ),
          child: Row(
            children: [
              Icon(
                _useIsolate ? Icons.check_circle : Icons.warning_amber,
                color: _useIsolate ? Colors.green : Colors.orange,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _useIsolate
                      ? '✅ ${_data.length} ta item ISOLATE bilan yuklandi'
                      : '⚠️ ${_data.length} ta item MAIN THREAD bilan yuklandi',
                  style: TextStyle(
                    color: _useIsolate
                        ? Colors.green.shade900
                        : Colors.orange.shade900,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
        // ListView
        Expanded(
          child: ListView.builder(
            itemCount: _data.length,
            itemBuilder: (context, index) {
              final item = _data[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                elevation: 2,
                child: ListTile(
                  dense: true,
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue,
                    radius: 20,
                    child: Text(
                      '${item.id}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  title: Text(
                    item.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    '${item.price.toStringAsFixed(0)} so\'m',
                    style: TextStyle(
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                  trailing: Chip(
                    label: Text(
                      item.category,
                      style: const TextStyle(fontSize: 10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}