import '../summarizer/extractive_summarizer.dart';

class ReviewCard {
  final String question;
  final String answer;

  const ReviewCard({required this.question, required this.answer});
}

abstract final class ReviewCardsGenerator {
  static List<ReviewCard> generate(
    SummaryResult result, {
    required bool isArabic,
  }) {
    final cards = <ReviewCard>[];
    for (var i = 0; i < result.points.length; i++) {
      final point = result.points[i];
      final keyword = _firstKeywordIn(point, result.keywords);
      final question = keyword != null
          ? (isArabic
                ? 'إيه اللي اتقال عن «$keyword»؟'
                : 'What does the text say about "$keyword"?')
          : (isArabic
                ? 'افتكر النقطة رقم ${i + 1} من الملخص'
                : 'Recall point ${i + 1} of the summary');
      cards.add(ReviewCard(question: question, answer: point));
    }
    return cards;
  }

  static String? _firstKeywordIn(String point, List<String> keywords) {
    final lowered = point.toLowerCase();
    for (final keyword in keywords) {
      if (keyword.trim().isEmpty) continue;
      if (lowered.contains(keyword.toLowerCase())) return keyword;
    }
    return null;
  }
}
