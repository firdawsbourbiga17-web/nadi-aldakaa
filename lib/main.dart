import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color kBg = Color(0xFF0F172A);
const Color kCard = Color(0xFF1E293B);
const Color kGold = Color(0xFFF59E0B);
const Color kGreen = Color(0xFF10B981);
const Color kRed = Color(0xFFEF4444);

void main() => runApp(const NadiAlDakaaApp());

class GameState extends ChangeNotifier {
  int coins = 30;
  final Set<String> claimedLevels = {};

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    coins = p.getInt('coins') ?? 30;
    claimedLevels
      ..clear()
      ..addAll(p.getStringList('claimed') ?? []);
    notifyListeners();
  }

  Future<bool> claimReward(String levelKey, int amount) async {
    if (claimedLevels.contains(levelKey)) return false;
    claimedLevels.add(levelKey);
    coins += amount;
    final p = await SharedPreferences.getInstance();
    await p.setInt('coins', coins);
    await p.setStringList('claimed', claimedLevels.toList());
    notifyListeners();
    return true;
  }

  Future<bool> spendCoins(int amount) async {
    if (coins < amount) return false;
    coins -= amount;
    final p = await SharedPreferences.getInstance();
    await p.setInt('coins', coins);
    notifyListeners();
    return true;
  }

  Future<void> addAdCoins(int amount) async {
    coins += amount;
    final p = await SharedPreferences.getInstance();
    await p.setInt('coins', coins);
    notifyListeners();
  }
}

class NadiAlDakaaApp extends StatefulWidget {
  const NadiAlDakaaApp({super.key});
  @override
  State<NadiAlDakaaApp> createState() => _NadiAlDakaaAppState();
}

class _NadiAlDakaaAppState extends State<NadiAlDakaaApp> {
  final GameState state = GameState();

  @override
  void initState() {
    super.initState();
    state.load();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'نادي الذكاء والكلمات',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: kBg,
        appBarTheme: const AppBarTheme(backgroundColor: kCard, centerTitle: true),
        colorScheme: const ColorScheme.dark(primary: kGold, secondary: kGreen),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child!,
      ),
      home: HubScreen(state: state),
    );
  }
}

class HubScreen extends StatelessWidget {
  final GameState state;
  const HubScreen({super.key, required this.state});

  void _showAdDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCard,
        title: const Text('إعلان المكافأة (تجريبي)'),
        content: const Text('شاهد إعلاناً قصيراً للحصول على +25 عملة ذهبية.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kGold, foregroundColor: Colors.black),
            onPressed: () {
              state.addAdCoins(25);
              Navigator.pop(ctx);
            },
            child: const Text('احصل على +25 🪙'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final games = [
      ('الكلمات الضائعة', '🔎', () => WordSearchGame(state: state)),
      ('سودوكو الكبار 9×9', '🧩', () => Sudoku9x9Game(state: state)),
      ('الحساب السريع', '⚡', () => QuickMathGame(state: state)),
      ('ثقافة عامة', '❓', () => TriviaGame(state: state)),
      ('لعبة الذاكرة', '🃏', () => MemoryGame(state: state)),
      ('تحدي 2048', '🔢', () => Game2048(state: state)),
      ('عجلة الحروف', '🎡', () => WordWheelGame(state: state)),
      ('تخمين الكلمة', '💬', () => WordGuessGame(state: state)),
      ('ترتيب الأرقام', '🧱', () => SlidingPuzzleGame(state: state)),
    ];

    return AnimatedBuilder(
      animation: state,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: const Text('نادي الذكاء والكلمات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          actions: [
            GestureDetector(
              onTap: () => _showAdDialog(context),
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: kGold)),
                child: Row(children: [
                  const Text('🪙 ', style: TextStyle(fontSize: 15)),
                  Text('${state.coins}', style: const TextStyle(fontWeight: FontWeight.bold, color: kGold)),
                  const Text(' +', style: TextStyle(color: kGreen, fontWeight: FontWeight.bold)),
                ]),
              ),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(14)),
                child: const Text(
                  'دخول فوري كزائر • العملات مشتركة بين جميع الألعاب\n(زر + بجانب الرصيد لمحاكاة إعلان المكافأة)',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.white70),
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.35,
                  ),
                  itemCount: games.length,
                  itemBuilder: (context, i) {
                    final g = games[i];
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => g.$3())),
                      child: Container(
                        decoration: BoxDecoration(
                          color: kCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(g.$2, style: const TextStyle(fontSize: 32)),
                            const SizedBox(height: 8),
                            Text(g.$1, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GameShell extends StatelessWidget {
  final GameState state;
  final String title;
  final int seconds;
  final Widget child;
  const GameShell({super.key, required this.state, required this.title, required this.seconds, required this.child});

  String _fmt(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final sec = (s % 60).toString().padLeft(2, '0');
    return '$m:$sec';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text(title, style: const TextStyle(fontSize: 17)),
          actions: [
            Center(child: Text('⏱ ${_fmt(seconds)}  ', style: const TextStyle(fontSize: 14))),
            Center(child: Text('🪙 ${state.coins}  ', style: const TextStyle(fontWeight: FontWeight.bold, color: kGold))),
          ],
        ),
        body: Padding(padding: const EdgeInsets.all(14), child: child),
      ),
    );
  }
}

// 1. Sliding Puzzle (locked on win to prevent coin farming)
class SlidingPuzzleGame extends StatefulWidget {
  final GameState state;
  const SlidingPuzzleGame({super.key, required this.state});
  @override
  State<SlidingPuzzleGame> createState() => _SlidingPuzzleGameState();
}

class _SlidingPuzzleGameState extends State<SlidingPuzzleGame> {
  int level = 1;
  int seconds = 0;
  bool finished = false;
  late List<int> tiles;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    _initLevel();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!finished && mounted) setState(() => seconds++);
    });
  }

  void _initLevel() {
    finished = false;
    seconds = 0;
    tiles = [1, 2, 3, 4, 5, 6, 7, 8, 0];
    final rnd = Random(level * 17);
    int empty = 8;
    for (int i = 0; i < 10 + level * 6; i++) {
      final adj = _neighbors(empty);
      final pick = adj[rnd.nextInt(adj.length)];
      tiles[empty] = tiles[pick];
      tiles[pick] = 0;
      empty = pick;
    }
    if (_isSolved()) {
      tiles[7] = 0;
      tiles[8] = 8;
    }
    setState(() {});
  }

  List<int> _neighbors(int i) {
    final res = <int>[];
    final r = i ~/ 3, c = i % 3;
    if (r > 0) res.add(i - 3);
    if (r < 2) res.add(i + 3);
    if (c > 0) res.add(i - 1);
    if (c < 2) res.add(i + 1);
    return res;
  }

  bool _isSolved() {
    for (int i = 0; i < 8; i++) {
      if (tiles[i] != i + 1) return false;
    }
    return tiles[8] == 0;
  }

  Future<void> _tap(int idx) async {
    if (finished) return;
    final empty = tiles.indexOf(0);
    if (!_neighbors(empty).contains(idx)) return;
    setState(() {
      tiles[empty] = tiles[idx];
      tiles[idx] = 0;
    });
    if (_isSolved()) {
      finished = true;
      final wonNew = await widget.state.claimReward('slide_$level', 5);
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: kCard,
          title: Text('أحسنت! أنهيت المرحلة $level'),
          content: Text(wonNew ? 'ربحت +5 🪙 (اللوحة مقفلة ضد التكرار).' : 'أعدت المرحلة بنجاح (المكافأة صرفت مسبقاً).'),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() => level++);
                _initLevel();
              },
              child: const Text('المرحلة التالية'),
            ),
          ],
        ),
      );
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      state: widget.state,
      title: 'ترتيب الأرقام - م$level',
      seconds: seconds,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: GridView.builder(
            shrinkWrap: true,
            itemCount: 9,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8),
            itemBuilder: (_, i) {
              final v = tiles[i];
              return GestureDetector(
                onTap: () => _tap(i),
                child: Container(
                  decoration: BoxDecoration(
                    color: v == 0 ? kBg : (finished ? kGreen : kCard),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: v == 0 ? Colors.white10 : kGold),
                  ),
                  alignment: Alignment.center,
                  child: v == 0 ? null : Text('$v', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// 2. Word Guess (instant lock + auto next + 5 coins)
class WordGuessGame extends StatefulWidget {
  final GameState state;
  const WordGuessGame({super.key, required this.state});
  @override
  State<WordGuessGame> createState() => _WordGuessGameState();
}

class _WordGuessGameState extends State<WordGuessGame> {
  final qs = const [
    ('جرم سماوي يضيء الليل', 'قمر', ['شمس', 'قمر', 'زحل', 'نجم']),
    ('العاصمة الإدارية للمغرب', 'الرباط', ['فاس', 'مراكش', 'الرباط', 'طنجة']),
    ('يلقب بسفينة الصحراء', 'جمل', ['حصان', 'جمل', 'فهد', 'صقر']),
    ('أقدم جامعة في العالم بفاس', 'القرويين', ['القرويين', 'الأزهر', 'الزيتونة', 'قرطبة']),
    ('مؤسس علم الجبر', 'الخوارزمي', ['ابن سينا', 'الإدريسي', 'الخوارزمي', 'ابن بطوطة']),
  ];
  int idx = 0;
  bool locked = false;
  String msg = '';
  int seconds = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => seconds++);
    });
  }

  Future<void> _answer(String pick) async {
    if (locked) return;
    if (pick == qs[idx].$2) {
      locked = true;
      await widget.state.claimReward('wguess_$idx', 5);
      setState(() => msg = 'صحيح! +5 🪙');
      await Future.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      if (idx + 1 < qs.length) {
        setState(() { idx++; locked = false; msg = ''; });
      } else {
        setState(() => msg = 'أكملت جميع الأسئلة بنجاح! 🎉');
      }
    } else {
      setState(() => msg = 'حاول مرة أخرى (لا يتم خصم العملات)');
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = qs[idx];
    return GameShell(
      state: widget.state,
      title: 'تخمين الكلمة (${idx + 1}/${qs.length})',
      seconds: seconds,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(16)),
            child: Text(q.$1, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: q.$3.map((opt) => SizedBox(
              width: 145,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: kCard, foregroundColor: Colors.white),
                onPressed: locked ? null : () => _answer(opt),
                child: Text(opt, style: const TextStyle(fontSize: 16)),
              ),
            )).toList(),
          ),
          const SizedBox(height: 18),
          Text(msg, style: const TextStyle(fontSize: 16, color: kGreen, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// 3. Quick Math with countdown timer & -5 score penalty
class QuickMathGame extends StatefulWidget {
  final GameState state;
  const QuickMathGame({super.key, required this.state});
  @override
  State<QuickMathGame> createState() => _QuickMathGameState();
}

class _QuickMathGameState extends State<QuickMathGame> {
  final rnd = Random();
  int score = 0;
  int qNum = 1;
  int timeLeft = 10;
  late String expr;
  late int answer;
  late List<int> options;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    _nextQ();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (timeLeft > 1) {
        setState(() => timeLeft--);
      } else {
        setState(() { score -= 5; qNum++; });
        _nextQ();
      }
    });
  }

  void _nextQ() {
    final a = 5 + rnd.nextInt(15 + qNum * 2);
    final b = 2 + rnd.nextInt(12);
    final op = qNum > 5 ? '×' : (rnd.nextBool() ? '+' : '-');
    if (op == '+') {
      answer = a + b;
    } else if (op == '-') {
      answer = a - b;
    } else {
      answer = (a % 12 + 2) * (b % 9 + 2);
    }
    expr = op == '×' ? '${a % 12 + 2} × ${b % 9 + 2}' : '$a $op $b';
    final set = <int>{answer};
    while (set.length < 4) {
      set.add(answer + rnd.nextInt(11) - 5);
    }
    options = set.toList()..shuffle(rnd);
    timeLeft = qNum > 10 ? 7 : (qNum > 5 ? 8 : 10);
    setState(() {});
  }

  Future<void> _pick(int v) async {
    if (v == answer) {
      score += 10;
      await widget.state.claimReward('math_$qNum', 5);
    } else {
      score -= 5;
    }
    qNum++;
    _nextQ();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      state: widget.state,
      title: 'الحساب السريع - س$qNum',
      seconds: timeLeft,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('النقاط: $score  |  الوقت: $timeLeft ث', style: TextStyle(fontSize: 18, color: timeLeft <= 3 ? kRed : kGold, fontWeight: FontWeight.bold)),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 40),
            decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(18)),
            child: Text('$expr = ?', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: options.map((o) => SizedBox(
              width: 135,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: kCard, foregroundColor: Colors.white),
                onPressed: () => _pick(o),
                child: Text('$o', style: const TextStyle(fontSize: 22)),
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }
}

// 4. Full 9x9 Sudoku for Adults
class Sudoku9x9Game extends StatefulWidget {
  final GameState state;
  const Sudoku9x9Game({super.key, required this.state});
  @override
  State<Sudoku9x9Game> createState() => _Sudoku9x9GameState();
}

class _Sudoku9x9GameState extends State<Sudoku9x9Game> {
  static const List<List<int>> baseSol = [
    [5,3,4,6,7,8,9,1,2],
    [6,7,2,1,9,5,3,4,8],
    [1,9,8,3,4,2,5,6,7],
    [8,5,9,7,6,1,4,2,3],
    [4,2,6,8,5,3,7,9,1],
    [7,1,3,9,2,4,8,5,6],
    [9,6,1,5,3,7,2,8,4],
    [2,8,7,4,1,9,6,3,5],
    [3,4,5,2,8,6,1,7,9],
  ];
  int level = 1;
  int seconds = 0;
  bool finished = false;
  int? selR, selC;
  late List<List<int>> board;
  late List<List<bool>> fixed;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    _initBoard();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!finished && mounted) setState(() => seconds++);
    });
  }

  void _initBoard() {
    finished = false;
    seconds = 0;
    selR = selC = null;
    board = baseSol.map((r) => List<int>.from(r)).toList();
    fixed = List.generate(9, (_) => List.filled(9, true));
    final holes = min(54, 13 + level);
    final rnd = Random(level * 31);
    int removed = 0;
    while (removed < holes) {
      final r = rnd.nextInt(9), c = rnd.nextInt(9);
      if (board[r][c] != 0) {
        board[r][c] = 0;
        fixed[r][c] = false;
        removed++;
      }
    }
    setState(() {});
  }

  Future<void> _setNum(int n) async {
    if (finished || selR == null || selC == null || fixed[selR!][selC!]) return;
    setState(() => board[selR!][selC!] = n);
    bool solved = true;
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (board[r][c] != baseSol[r][c]) solved = false;
      }
    }
    if (solved) {
      finished = true;
      await widget.state.claimReward('sudoku_$level', level > 15 ? 8 : 5);
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: kCard,
          title: Text('رائع! أنهيت سودوكو 9×9 (م$level)'),
          actions: [
            ElevatedButton(
              onPressed: () { Navigator.pop(ctx); setState(() => level++); _initBoard(); },
              child: const Text('المرحلة التالية'),
            ),
          ],
        ),
      );
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      state: widget.state,
      title: 'سودوكو 9×9 - م$level',
      seconds: seconds,
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: GridView.builder(
              itemCount: 81,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 9),
              itemBuilder: (_, idx) {
                final r = idx ~/ 9, c = idx % 9;
                final v = board[r][c];
                final isSel = selR == r && selC == c;
                final wrong = !fixed[r][c] && v != 0 && v != baseSol[r][c];
                return GestureDetector(
                  onTap: () => fixed[r][c] ? null : setState(() { selR = r; selC = c; }),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSel ? kGold : (fixed[r][c] ? kCard : kBg),
                      border: Border(
                        top: BorderSide(color: r % 3 == 0 ? kGold : Colors.white24, width: r % 3 == 0 ? 1.8 : 0.5),
                        left: BorderSide(color: c % 3 == 0 ? kGold : Colors.white24, width: c % 3 == 0 ? 1.8 : 0.5),
                        right: BorderSide(color: c == 8 ? kGold : Colors.white24, width: c == 8 ? 1.8 : 0.5),
                        bottom: BorderSide(color: r == 8 ? kGold : Colors.white24, width: r == 8 ? 1.8 : 0.5),
                      ),
                    ),
                    child: Text(
                      v == 0 ? '' : '$v',
                      style: TextStyle(
                        fontWeight: fixed[r][c] ? FontWeight.bold : FontWeight.normal,
                        color: isSel ? Colors.black : (wrong ? kRed : (fixed[r][c] ? Colors.white : kGreen)),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: List.generate(9, (i) => ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kCard, minimumSize: const Size(42, 42), padding: EdgeInsets.zero),
              onPressed: () => _setNum(i + 1),
              child: Text('${i + 1}', style: const TextStyle(fontSize: 18)),
            )),
          ),
        ],
      ),
    );
  }
}

// 5. Memory Match (locked when round completes)
class MemoryGame extends StatefulWidget {
  final GameState state;
  const MemoryGame({super.key, required this.state});
  @override
  State<MemoryGame> createState() => _MemoryGameState();
}

class _MemoryGameState extends State<MemoryGame> {
  final icons = ['🌟', '🔥', '🍀', '💎', '🎯', '🚀'];
  late List<String> cards;
  final Set<int> matched = {};
  final List<int> open = [];
  bool busy = false;
  bool finished = false;
  int seconds = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    _reset();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!finished && mounted) setState(() => seconds++);
    });
  }

  void _reset() {
    cards = [...icons, ...icons]..shuffle();
    matched.clear();
    open.clear();
    busy = false;
    finished = false;
    seconds = 0;
    setState(() {});
  }

  Future<void> _tap(int i) async {
    if (finished || busy || matched.contains(i) || open.contains(i)) return;
    setState(() => open.add(i));
    if (open.length == 2) {
      busy = true;
      if (cards[open[0]] == cards[open[1]]) {
        matched.addAll(open);
        open.clear();
        busy = false;
        if (matched.length == cards.length) {
          finished = true;
          await widget.state.claimReward('mem_1', 5);
        }
        setState(() {});
      } else {
        await Future.delayed(const Duration(milliseconds: 650));
        if (!mounted) return;
        setState(() { open.clear(); busy = false; });
      }
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      state: widget.state,
      title: 'لعبة الذاكرة',
      seconds: seconds,
      child: Column(
        children: [
          Expanded(
            child: GridView.builder(
              itemCount: cards.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10),
              itemBuilder: (_, i) {
                final show = matched.contains(i) || open.contains(i);
                return GestureDetector(
                  onTap: () => _tap(i),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: show ? kCard : kGold,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(show ? cards[i] : '؟', style: const TextStyle(fontSize: 32, color: Colors.black)),
                  ),
                );
              },
            ),
          ),
          if (finished)
            ElevatedButton(onPressed: _reset, child: const Text('جولة جديدة (+5 🪙 صرفت)')),
        ],
      ),
    );
  }
}

// 6. Trivia / Crossword Q&A
class TriviaGame extends StatelessWidget {
  final GameState state;
  const TriviaGame({super.key, required this.state});
  @override
  Widget build(BuildContext context) => WordGuessGame(state: state);
}

// 7. Word Wheel
class WordWheelGame extends StatefulWidget {
  final GameState state;
  const WordWheelGame({super.key, required this.state});
  @override
  State<WordWheelGame> createState() => _WordWheelGameState();
}

class _WordWheelGameState extends State<WordWheelGame> {
  final letters = const ['ب', 'ح', 'ر'];
  final targets = const {'بحر', 'حرب', 'حبر', 'ربح'};
  final found = <String>{};
  String current = '';
  bool finished = false;

  Future<void> _check() async {
    if (finished) return;
    if (targets.contains(current) && !found.contains(current)) {
      found.add(current);
      if (found.length == targets.length) {
        finished = true;
        await widget.state.claimReward('wheel_1', 5);
      }
    }
    setState(() => current = '');
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      state: widget.state,
      title: 'عجلة الحروف (${found.length}/${targets.length})',
      seconds: 0,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Wrap(spacing: 8, children: found.map((w) => Chip(label: Text(w), backgroundColor: kGreen)).toList()),
          const SizedBox(height: 20),
          Text(current.isEmpty ? 'اختر الحروف' : current, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: kGold)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: letters.map((l) => Padding(
              padding: const EdgeInsets.all(8),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: kCard, shape: const CircleBorder(), minimumSize: const Size(68, 68)),
                onPressed: finished ? null : () => setState(() => current += l),
                child: Text(l, style: const TextStyle(fontSize: 24)),
              ),
            )).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(onPressed: finished ? null : _check, child: const Text('تحقق')),
              const SizedBox(width: 12),
              TextButton(onPressed: () => setState(() => current = ''), child: const Text('مسح')),
            ],
          ),
        ],
      ),
    );
  }
}

// 8. Word Search + Riddle
class WordSearchGame extends StatefulWidget {
  final GameState state;
  const WordSearchGame({super.key, required this.state});
  @override
  State<WordSearchGame> createState() => _WordSearchGameState();
}

class _WordSearchGameState extends State<WordSearchGame> {
  final ctrl = TextEditingController();
  bool finished = false;
  String msg = '';

  Future<void> _submit() async {
    if (finished) return;
    if (ctrl.text.trim() == 'الارض' || ctrl.text.trim() == 'الأرض') {
      finished = true;
      await widget.state.claimReward('ws_1', 5);
      setState(() => msg = 'ممتاز! ربحت +5 🪙');
    } else {
      setState(() => msg = 'حاول مرة أخرى!');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      state: widget.state,
      title: 'الكلمات الضائعة واللغز',
      seconds: 0,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('اللغز السري: كوكب نعيش عليه ويدور حول الشمس', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          TextField(
            controller: ctrl,
            enabled: !finished,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(hintText: 'اكتب الإجابة هنا...', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: finished ? null : _submit, child: const Text('تأكيد الإجابة')),
          const SizedBox(height: 12),
          Text(msg, style: const TextStyle(color: kGreen, fontSize: 16)),
        ],
      ),
    );
  }
}

// 9. Game 2048 Starter
class Game2048 extends StatefulWidget {
  final GameState state;
  const Game2048({super.key, required this.state});
  @override
  State<Game2048> createState() => _Game2048State();
}

class _Game2048State extends State<Game2048> {
  List<int> grid = List.filled(16, 0);
  bool finished = false;
  final rnd = Random();

  @override
  void initState() {
    super.initState();
    _spawn();
    _spawn();
  }

  void _spawn() {
    final empty = <int>[];
    for (int i = 0; i < 16; i++) {
      if (grid[i] == 0) empty.add(i);
    }
    if (empty.isNotEmpty) grid[empty[rnd.nextInt(empty.length)]] = 2;
  }

  List<int> _slide(List<int> row) {
    final nz = row.where((x) => x != 0).toList();
    final out = <int>[];
    for (int i = 0; i < nz.length; i++) {
      if (i + 1 < nz.length && nz[i] == nz[i + 1]) {
        out.add(nz[i] * 2);
        i++;
      } else {
        out.add(nz[i]);
      }
    }
    while (out.length < 4) { out.add(0); }
    return out;
  }

  Future<void> _move(String dir) async {
    if (finished) return;
    for (int i = 0; i < 4; i++) {
      List<int> line;
      if (dir == 'R' || dir == 'L') {
        line = [grid[i * 4], grid[i * 4 + 1], grid[i * 4 + 2], grid[i * 4 + 3]];
        if (dir == 'R') line = line.reversed.toList();
        line = _slide(line);
        if (dir == 'R') line = line.reversed.toList();
        for (int j = 0; j < 4; j++) { grid[i * 4 + j] = line[j]; }
      } else {
        line = [grid[i], grid[i + 4], grid[i + 8], grid[i + 12]];
        if (dir == 'D') line = line.reversed.toList();
        line = _slide(line);
        if (dir == 'D') line = line.reversed.toList();
        for (int j = 0; j < 4; j++) { grid[j * 4 + i] = line[j]; }
      }
    }
    _spawn();
    if (grid.contains(64)) {
      finished = true;
      await widget.state.claimReward('g2048_1', 5);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      state: widget.state,
      title: 'تحدي 2048 (الهدف 64)',
      seconds: 0,
      child: Column(
        children: [
          Expanded(
            child: GridView.builder(
              itemCount: 16,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 8, mainAxisSpacing: 8),
              itemBuilder: (_, i) => Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(color: grid[i] == 0 ? kBg : kCard, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white12)),
                child: Text(grid[i] == 0 ? '' : '${grid[i]}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kGold)),
              ),
            ),
          ),
          Wrap(
            spacing: 8,
            children: [
              ElevatedButton(onPressed: () => _move('U'), child: const Text('↑')),
              ElevatedButton(onPressed: () => _move('D'), child: const Text('↓')),
              ElevatedButton(onPressed: () => _move('R'), child: const Text('→')),
              ElevatedButton(onPressed: () => _move('L'), child: const Text('←')),
            ],
          ),
        ],
      ),
    );
  }
}
