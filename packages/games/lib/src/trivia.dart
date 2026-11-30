/// A multiple-choice question from a quiz database.
class TriviaQuestion {
  const TriviaQuestion(this.question, this.answer, this.wrong, this.category);
  final String question;
  final String answer;
  final List<String> wrong;
  final String category;
}
