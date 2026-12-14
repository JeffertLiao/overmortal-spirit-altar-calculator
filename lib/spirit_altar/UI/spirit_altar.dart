import 'package:flutter/material.dart';
import '../Data/spirit_altar_data.dart';
import '../Logic/spirit_altar_caculator.dart';

class SpiritAltarPage extends StatefulWidget {
  const SpiritAltarPage({super.key});

  @override
  State<SpiritAltarPage> createState() => _SpiritAltarPageState();
}

class _SpiritAltarPageState extends State<SpiritAltarPage> {

  // 境界
  String selectedRealm = SpiritAltarData.majorRealms[0];

  // 化靈台
  bool isMaxRealm = false;
  String selectedAltarLevel = SpiritAltarData.spiritPurificationPlatform[0];
  int cultivation = 0;
  int quality = 0;
  int spiritSurge = 0;

  // 使用數量
  final TextEditingController quantityController = TextEditingController(text: '0');
  final ValueNotifier<String> resultContainer = ValueNotifier<String>('');

  @override
  void dispose() {
    quantityController.dispose();
    resultContainer.dispose();
    super.dispose();
  }

  // Level下拉選單
  Widget buildLevelDropdown(
    String label,
    int value,
    ValueChanged<int?> onChanged,
  ) {
    return Expanded(
      child: DropdownButtonFormField<int>(
        key: ValueKey(label),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 12,
          ),
        ),
        items: SpiritAltarData.spiritPurificationPlatformAttributeLevel.map((level) {
          return DropdownMenuItem<int>(
            value: level,
            child: Text('$level'),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  // 計算功能
  void calculate() {
    SpiritAltarCalculator.altarExpCal(
      realm: selectedRealm,
      altarLevel: selectedAltarLevel,
      isMaxRealm: isMaxRealm,
      cultivation: cultivation,
      quality: quality,
      spiritSurge: spiritSurge,
      quantity: int.tryParse(quantityController.text) ?? 0,
      resultContainer: resultContainer
    );
  }

  // UI建構
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('萬妖果經驗計算器'),
        backgroundColor: Colors.blueGrey.shade100,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // 境界
            const Text(
              '境界',
              style: TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              initialValue: selectedRealm,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: SpiritAltarData.majorRealms.map((realm) {
                return DropdownMenuItem<String>(
                  value: realm,
                  child: Text(realm),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  selectedRealm = value;
                });
              },
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Checkbox(
                  value: isMaxRealm,
                  onChanged: (bool? value) {
                    setState(() {
                      isMaxRealm = value ?? false;
                    });
                  },
                ),
                const Expanded(
                  child: Text(
                    '仙友修為境界是否與位面最高境界相同',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // 化靈台
            const Text(
              '化靈台',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            // 化靈台
            const Text(
              '化靈台品質',
              style: TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              initialValue: selectedAltarLevel,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: SpiritAltarData.spiritPurificationPlatform.map((altarLevels) {
                return DropdownMenuItem<String>(
                  value: altarLevels,
                  child: Text(altarLevels),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  selectedAltarLevel = value;
                  if (!SpiritAltarData.hasQuality(value)) quality = 0;
                  if (!SpiritAltarData.hasSurge(value)) spiritSurge = 0;
                  resultContainer.value = '';
                });
              },
            ),

            const SizedBox(height: 12),

            // 化靈台增幅屬性
            Row(
              children: [
                buildLevelDropdown(
                  '修為',
                  cultivation,
                  (value) {
                    setState(() {
                      cultivation = value ?? 0;
                    });
                  },
                ),
                if (SpiritAltarData.hasQuality(selectedAltarLevel)) ...[
                  const SizedBox(width: 8),
                  buildLevelDropdown(
                    '品質',
                    quality,
                    (value) {
                      setState(() {
                        quality = value ?? 0;
                      });
                    },
                  ),
                ],
                if (SpiritAltarData.hasSurge(selectedAltarLevel)) ...[
                  const SizedBox(width: 8),
                  buildLevelDropdown(
                    '靈湧',
                    spiritSurge,
                    (value) {
                      setState(() {
                        spiritSurge = value ?? 0;
                      });
                    },
                  ),
                ],
              ],
            ),

            const SizedBox(height: 24),

            // 使用數量
            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '使用數量',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),

            // 計算按鈕
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: calculate,
                child: const Text('計算'),
              ),
            ),

            const SizedBox(height: 24),

            // 計算結果
            ValueListenableBuilder<String>(
              valueListenable: resultContainer,
              builder: (context, result, child) {
                if (result.isEmpty) {
                  return const SizedBox.shrink();
                }

                return Text(
                  result,
                  style: const TextStyle(fontSize: 16),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
