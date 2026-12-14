import 'package:flutter/foundation.dart';
import '../Data/spirit_altar_data.dart';

class SpiritAltarCalculator {

  static List<double> qualitySlot = [1.0,1.3,1.6,2.0,2.4,3.0];

  // ==========================================
  // 檢查化靈台品質顏色與屬性等級是否符合限制
  // ==========================================
  static bool checkAltarLevel({
    required String altarLevel,
    required int cultivation,
    required int quality,
    required int spiritSurge,
    required ValueNotifier<String> resultContainer,
  }) {
    final int index = SpiritAltarData.spiritPurificationPlatform.indexOf(altarLevel);

    if (index == -1) {
      resultContainer.value = '未知的化靈台品質等級';
      return false;
    }

    final int minLevel = index == 0 ? 0 : (index - 1) * 5 + 1;
    final int maxLevel = (index + 1) * 5;

    final levels = [
      cultivation,
      if (SpiritAltarData.hasQuality(altarLevel)) quality,
      if (SpiritAltarData.hasSurge(altarLevel)) spiritSurge,
    ];
    if (levels.any((level) => level < minLevel)) {
      resultContainer.value =
          '不存在此化靈台組合，屬性等級低於品質下限 ($minLevel)';
      return false;
    }

    if (levels.any((level) => level > maxLevel)) {
      resultContainer.value =
          '不存在此化靈台組合，屬性等級高於品質上限 ($maxLevel)';
      return false;
    }

    return true;
  }

  // ==========================================
  // 單顆萬妖果非靈湧經驗
  // ==========================================
  static double perAltar({
    required String realm,
    required String altarLevel,
    required bool isMaxRealm,
    required int cultivation,
    required int quality,
    required int spiritSurge
  }) {

    // 
    final List<double> cultivationSlot = List<double>.filled(6, 1.0);
    final List<double> qualityhappenSlot = List<double>.filled(6, 0.0);
    double attribureMultiplier = 0.0;
    double perAltarExp;

    //
    final int altarLevelIndex = SpiritAltarData.spiritPurificationPlatform.indexOf(altarLevel);
    final int baseExp = SpiritAltarData.spiritPurificationBaseExp[SpiritAltarData.majorRealms.indexOf(realm)];

    // baseExp x isMaxRealm (1.5) x cultivation (1.8 is maximum) x quality (1/1.3/1.6/2/2.4/3)
    // 1. 計算修為屬性倍率
    {
      // 1-1. 化靈台品質帶來的影響
      for(int i = 0; i <= altarLevelIndex; i++) {
        cultivationSlot[i] += 0.2;
      }
      // 1-2. 化靈台屬性-修為帶來的影響
      for (int j = 0; j < 6; j++) {
        cultivationSlot[j] += cultivation * 0.02;
      }
    }
    // 2. 計算品質屬性發生分布
    if (!SpiritAltarData.hasQuality(altarLevel)) {
      qualityhappenSlot[0] = 1.0;
    } else {
      qualityhappenSlot[altarLevelIndex] += 0.3;

      if (quality < 5) {
        // 品質 0~4，剩餘機率全部歸入白色
        qualityhappenSlot[0] += 0.7;
      }
      else if (quality % 5 == 0) {
        qualityhappenSlot[(quality ~/ 5) - 1] += 0.7;
      }
      else {
        final int index = quality ~/ 5;
        final double probability = (quality % 5) * 0.1 + 0.2;

        qualityhappenSlot[index] += probability;
        qualityhappenSlot[index - 1] += 0.7 - probability;
      }
    }
    // 3. 計算單顆期望基礎經驗
    {
      for(int i = 0; i < 6; i++){
        attribureMultiplier += cultivationSlot[i]*qualitySlot[i]*qualityhappenSlot[i];
      }
      if(isMaxRealm) attribureMultiplier *= 1.5;
      perAltarExp = attribureMultiplier*baseExp;
    }

    return perAltarExp;
  }

  // ==========================================
  // 靈湧期望倍率
  // ==========================================
  static double surgeEVMultiplier({
    required int spiritSurge
  }) {
    double happen;
    double surgeMulti = 1.5;
    double evSurgeMulti = 0.0;

    // 1. 計算一般靈湧發生機率
    happen = 0.1 + ((spiritSurge > 0 ? spiritSurge - 1 : 0) ~/ 5) * 0.05;

    // 2. 計算靈湧倍率
    surgeMulti += spiritSurge * 0.04;

    // 3. 計算保底機制下的長期平均發生率
    final double miss = 1.0 - happen;

    double expectedInterval = 0.0;
    double survivalProbability = 1.0;

    for (int i = 0; i < 6; i++) {
      expectedInterval += survivalProbability;
      survivalProbability *= miss;
    }

    final double actualHappen = 1.0 / expectedInterval;

    // 4. 計算靈湧期望倍率
    evSurgeMulti = 1.0 + actualHappen * (surgeMulti - 1.0);

    return evSurgeMulti;
  }

  // ==========================================
  // 化靈台總經驗計算
  // ==========================================
  static void altarExpCal({
    required String realm,
    required String altarLevel,
    required bool isMaxRealm,
    required int cultivation,
    required int quality,
    required int spiritSurge,
    required int quantity,
    required ValueNotifier<String> resultContainer,
  }) {

    // 計算前檢查
    // 1. 檢查化靈台品質顏色與屬性等級是否符合限制
    if(!checkAltarLevel(
      altarLevel: altarLevel,
      cultivation: cultivation,
      quality: quality,
      spiritSurge: spiritSurge,
      resultContainer: resultContainer
    )) {
      return;
    }

    // 2. 單顆基礎經驗
    final int baseExp = SpiritAltarData.spiritPurificationBaseExp[SpiritAltarData.majorRealms.indexOf(realm)];

    // 3. 單顆非靈湧期望經驗 
    // baseExp x isMaxRealm (1.5) x cultivation (1.8 is maximum) x quality (1/1.3/1.6/2/2.4/3)
    final double evExp = perAltar(
      realm: realm,
      altarLevel: altarLevel,
      isMaxRealm: isMaxRealm,
      cultivation: cultivation,
      quality: quality,
      spiritSurge: spiritSurge
    );

    // 4. 靈湧期望倍率
    final hasSurge = SpiritAltarData.hasSurge(altarLevel);
    final surgeMultiplier = hasSurge
        ? surgeEVMultiplier(spiritSurge: spiritSurge)
        : 1.0;
    final surgeLine = hasSurge
        ? '靈湧期望倍率：${surgeMultiplier.toStringAsFixed(4)}x\n'
        : '';

    // 5. 總期望經驗
    final double totalExp = evExp * surgeMultiplier * quantity;

    // 6. 更新UI容器
    resultContainer.value =
        "每顆萬妖果基礎經驗(根據境界): $baseExp\n"
        '每顆非靈湧期望經驗：${evExp.toStringAsFixed(2)}\n'
        '$surgeLine'
        '使用數量：$quantity\n'
        '總期望經驗：${totalExp.toStringAsFixed(2)}';
  }
}
