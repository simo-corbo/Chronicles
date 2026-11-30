import 'data/opentdb.dart';
import 'seeded_random.dart';

/// A question with a short answer, printed today and answered in tomorrow's edition.
/// Quiz questions also carry their choices (A–D) and their source, for the credits.
class Riddle {
  const Riddle(this.question, this.answer, {this.choices = const [], this.source});
  final String question;
  final String answer;
  final List<String> choices;
  final String? source;
}

/// Where the riddle of the day comes from.
enum RiddleSource {
  /// Riddles and questions written for the app (Italian and English).
  riddles,

  /// Multiple-choice quiz from the Open Trivia Database (English).
  quiz,

  /// One day each.
  mixed,
}

/// The riddle of the day: the same for everybody on the same day (no salt), in a
/// fixed shuffled order so that none repeats before the list is over.
abstract final class Riddles {
  static Riddle forDay(DateTime day, {String language = 'it', RiddleSource source = RiddleSource.riddles}) {
    final index = DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(2026)).inDays;
    final quiz = source == RiddleSource.quiz || (source == RiddleSource.mixed && index.isOdd);
    if (quiz) return _quiz(source == RiddleSource.mixed ? index ~/ 2 : index);
    final list = language == 'it' ? _it : _en;
    final cycle = index ~/ list.length;
    final order = List<int>.generate(list.length, (i) => i);
    SeededRandom.fromString('chronicles-riddles-$language-$cycle').shuffle(order);
    return list[order[index % list.length]];
  }

  /// The [n]-th question of a shuffled cycle through the quiz database, with its
  /// choices in a fixed shuffled order.
  static Riddle _quiz(int n) {
    final all = openTriviaQuestions;
    final cycle = n ~/ all.length;
    final order = List<int>.generate(all.length, (i) => i);
    SeededRandom.fromString('chronicles-quiz-$cycle').shuffle(order);
    final q = all[order[n % all.length]];
    final choices = [q.answer, ...q.wrong];
    SeededRandom.fromString('chronicles-quiz-choices-$n').shuffle(choices);
    final letter = String.fromCharCode(65 + choices.indexOf(q.answer));
    return Riddle(q.question, '$letter, ${q.answer}.', choices: choices, source: 'Open Trivia DB');
  }

  static const _it = [
    Riddle('Quali sono gli unici due Paesi al mondo doppiamente senza sbocco sul mare (circondati solo da Paesi senza sbocco sul mare)?', 'Liechtenstein e Uzbekistan.'),
    Riddle('Qual è l\'unico numero primo pari?', '2.'),
    Riddle('Quale pianeta del sistema solare ruota su se stesso in senso opposto alla maggior parte degli altri?', 'Venere (anche Urano è molto inclinato).'),
    Riddle('Quanti lati ha un ettagono?', 'Sette.'),
    Riddle('Qual è l\'elemento chimico più abbondante nell\'universo?', 'L\'idrogeno.'),
    Riddle('In che anno è stato pubblicato l\'articolo di Einstein sulla relatività ristretta?', 'Nel 1905.'),
    Riddle('Qual è la capitale dell\'Australia?', 'Canberra.'),
    Riddle('Più lo togli, più diventa grande. Che cos\'è?', 'Un buco.'),
    Riddle('Quale lingua ha il maggior numero di parlanti madrelingua al mondo?', 'Il cinese mandarino.'),
    Riddle('Quanti fusi orari ha ufficialmente la Cina?', 'Uno solo.'),
    Riddle('Qual è l\'unico mammifero capace di volo attivo?', 'Il pipistrello.'),
    Riddle('Quale numero viene dopo 1, 1, 2, 3, 5, 8, 13?', '21 (successione di Fibonacci).'),
    Riddle('Quale Paese ha più laghi al mondo?', 'Il Canada.'),
    Riddle('Ha le chiavi ma non apre porte, ha lo spazio ma non c\'è posto. Che cos\'è?', 'Una tastiera.'),
    Riddle('Quale scienziata ha vinto due premi Nobel in due discipline scientifiche diverse?', 'Marie Curie (fisica 1903, chimica 1911).'),
    Riddle('Quanti sono i numeri primi minori di 20?', 'Otto: 2, 3, 5, 7, 11, 13, 17, 19.'),
    Riddle('Qual è il fiume più lungo d\'Italia?', 'Il Po.'),
    Riddle('Che cosa misura l\'unità di misura "candela"?', 'L\'intensità luminosa.'),
    Riddle('Quale stato è attraversato sia dall\'Equatore sia dal Tropico del Capricorno?', 'Il Brasile.'),
    Riddle('Un mattone pesa un chilo più mezzo mattone. Quanto pesa il mattone?', 'Due chili.'),
    Riddle('Qual è l\'osso più lungo del corpo umano?', 'Il femore.'),
    Riddle('Quale linguaggio di programmazione prende il nome da un gruppo comico britannico?', 'Python (dai Monty Python).'),
    Riddle('Quanti zeri ha un googol?', 'Cento.'),
  ];

  static const _en = [
    Riddle('Which are the only two doubly landlocked countries (surrounded only by landlocked countries)?', 'Liechtenstein and Uzbekistan.'),
    Riddle('What is the only even prime number?', '2.'),
    Riddle('Which planet of the solar system spins in the opposite direction to most of the others?', 'Venus.'),
    Riddle('What is the most abundant chemical element in the universe?', 'Hydrogen.'),
    Riddle('In which year did Einstein publish special relativity?', '1905.'),
    Riddle('What is the capital of Australia?', 'Canberra.'),
    Riddle('The more you take away, the bigger it gets. What is it?', 'A hole.'),
    Riddle('How many time zones does China officially have?', 'One.'),
    Riddle('What is the only mammal capable of true flight?', 'The bat.'),
    Riddle('What comes next: 1, 1, 2, 3, 5, 8, 13?', '21 (Fibonacci).'),
    Riddle('Which country has the most lakes?', 'Canada.'),
    Riddle('It has keys but opens no doors, it has space but no room. What is it?', 'A keyboard.'),
    Riddle('Who won Nobel prizes in two different sciences?', 'Marie Curie (physics 1903, chemistry 1911).'),
    Riddle('A brick weighs one kilo plus half a brick. How much does the brick weigh?', 'Two kilos.'),
    Riddle('What is the longest bone in the human body?', 'The femur.'),
    Riddle('Which programming language is named after a British comedy group?', 'Python (Monty Python).'),
    Riddle('How many zeros does a googol have?', 'One hundred.'),
  ];
}
