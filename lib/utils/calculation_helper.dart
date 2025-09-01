// utils/calculation_helper.dart
class CalculationResult {
  final String totalLength;
  final String totalBreadth;
  final String totalWeight;

  CalculationResult({
    required this.totalLength,
    required this.totalBreadth,
    required this.totalWeight,
  });
}

class CalculationHelper {
  static CalculationResult calculate(String lengthStr, String breadthStr, String gazetteStr, String paperType) {
    double? length = double.tryParse(lengthStr);
    double? breadth = double.tryParse(breadthStr);
    double? gazette = double.tryParse(gazetteStr);

    if (length == null || breadth == null || gazette == null) {
      return CalculationResult(totalLength: '0', totalBreadth: '0', totalWeight: '0');
    }

    double extraWidth = 1.5;
    double extraLength = 0.5;
    double gsm = (paperType == "Loop") ? 82 : 110; // Change gsm for Loop

    double totalWidth;
    double totalLength;

    if (paperType == "Loop") {
      // Change total width and total length calculation for Loop
      totalWidth = breadth + extraWidth;
      totalLength = length + extraLength;
    } else {
      // Default calculation for Box
      totalWidth = breadth + gazette + extraWidth;
      totalLength = length + (gazette / 2) + extraLength;
    }

    double weight = ((totalWidth * totalLength * 2 * gsm) / 1552) + 3;

    return CalculationResult(
      totalLength: totalLength.toStringAsFixed(2),
      totalBreadth: totalWidth.toStringAsFixed(2),
      totalWeight: weight.toStringAsFixed(2),
    );
  }
}
