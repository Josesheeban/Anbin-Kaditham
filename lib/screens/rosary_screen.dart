import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../services/liturgical_theme_service.dart';
import 'prayer_list_screen.dart'; // ✅ Imports dailyPrayersData & rosaryData

class RosaryScreen extends StatefulWidget {
  final bool isTamil;
  final Color? liturgicalColor;

  const RosaryScreen({
    super.key,
    required this.isTamil,
    this.liturgicalColor,
  });

  @override
  State<RosaryScreen> createState() => _RosaryScreenState();
}

class _RosaryScreenState extends State<RosaryScreen> {
  int _currentIndex = 0;
  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;
  bool _isCardPressed = false;
  bool _isGoingForward = true;

  late String _selectedMystery;
  late String _mysterySetTa;
  late String _mysterySetEn;
  final List _rosarySteps = [];

  @override
  void initState() {
    super.initState();
    _initTts();
    _selectedMystery = _getTodayMysteryKey();
    _loadMystery(_selectedMystery);
  }

  // Helper to fetch full prayer text from prayer_list_screen.dart by English title
  Map<String, String> _getPrayer(Map<String, dynamic> source, String titleEn) {
    final List prayers = source['prayers'] ?? [];
    for (final p in prayers) {
      if (p['title_en'] == titleEn) {
        return {
          'titleTa': p['title_ta'] ?? titleEn,
          'titleEn': p['title_en'] ?? titleEn,
          'bodyTa': p['body_ta'] ?? '',
          'bodyEn': p['body_en'] ?? '',
        };
      }
    }
    return {'titleTa': titleEn, 'titleEn': titleEn, 'bodyTa': '', 'bodyEn': ''};
  }

  String _getTodayMysteryKey() {
    int weekday = DateTime.now().weekday;
    if (weekday == DateTime.monday || weekday == DateTime.saturday) {
      return 'joyful';
    } else if (weekday == DateTime.tuesday || weekday == DateTime.friday) {
      return 'sorrowful';
    } else if (weekday == DateTime.thursday) {
      return 'luminous';
    } else {
      return 'glorious';
    }
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage(widget.isTamil ? "ta-IN" : "en-US");
    await _flutterTts.setSpeechRate(0.45);
    _flutterTts.setCompletionHandler(() {
      if (mounted) setState(() => _isSpeaking = false);
    });
  }

  Future<void> _toggleSpeak() async {
    if (_isSpeaking) {
      await _flutterTts.stop();
      setState(() => _isSpeaking = false);
    } else {
      final step = _rosarySteps[_currentIndex];
      String textToRead = widget.isTamil
          ? "${step['titleTa']}. ${step['prayerTa']}"
          : "${step['titleEn']}. ${step['prayerEn']}";
      setState(() => _isSpeaking = true);
      await _flutterTts.speak(textToRead);
    }
  }

  void _loadMystery(String mysteryKey) {
    _flutterTts.stop();
    _isSpeaking = false;
    _currentIndex = 0;
    _isGoingForward = true;
    _rosarySteps.clear();

    // Pull full prayers dynamically from prayer_list_screen.dart
    final creed = _getPrayer(dailyPrayersData, "Apostles' Creed");
    final ourFather = _getPrayer(dailyPrayersData, 'Our Father');
    final hailMary = _getPrayer(dailyPrayersData, 'Hail Mary');
    final gloryBe = _getPrayer(dailyPrayersData, 'Glory Be');
    final hailHolyQueen = _getPrayer(rosaryData, 'Hail Holy Queen (Salve Regina)');

    List mysteriesTa = [];
    List mysteriesEn = [];

    if (mysteryKey == 'joyful') {
      _mysterySetTa = "மகிழ்ச்சி மறைபொருள்கள்";
      _mysterySetEn = "Joyful Mysteries";
      mysteriesTa = ["1. மங்கள வார்த்தை", "2. எலிசபெத்தை சந்தித்தல்", "3. இயேசுவின் பிறப்பு", "4. இயேசுவை காணிக்கையாக ஒப்புக்கொடுத்தல்", "5. இயேசுவை கோவிலில் கண்டடைதல்"];
      mysteriesEn = ["1. The Annunciation", "2. The Visitation", "3. The Nativity", "4. The Presentation", "5. Finding in the Temple"];
    } else if (mysteryKey == 'sorrowful') {
      _mysterySetTa = "துயர மறைபொருள்கள்";
      _mysterySetEn = "Sorrowful Mysteries";
      mysteriesTa = ["1. கெத்சமனி தோட்டத்தில் இயேசுவின் வேதனை", "2. கற்றூணில் கட்டி அடிக்கப்படுதல்", "3. முள்முடி சூட்டப்படுதல்", "4. சிலுவை சுமத்தல்", "5. சிலுவையில் உயிர் துறத்தல்"];
      mysteriesEn = ["1. Agony in the Garden", "2. Scourging at the Pillar", "3. Crowning with Thorns", "4. Carrying of the Cross", "5. The Crucifixion"];
    } else if (mysteryKey == 'luminous') {
      _mysterySetTa = "ஒளி மறைபொருள்கள்";
      _mysterySetEn = "Luminous Mysteries";
      mysteriesTa = ["1. யோர்தான் நதியில் திருமுழுக்கு", "2. கானா ஊர் திருமணம்", "3. இறையாட்சியை அறிவித்தல்", "4. இயேசுவின் உருமாற்றம்", "5. நற்கருணை ஏற்படுத்தல்"];
      mysteriesEn = ["1. Baptism in the Jordan", "2. Wedding at Cana", "3. Proclamation of the Kingdom", "4. The Transfiguration", "5. Institution of the Eucharist"];
    } else {
      _mysterySetTa = "மகிமை மறைபொருள்கள்";
      _mysterySetEn = "Glorious Mysteries";
      mysteriesTa = ["1. இயேசுவின் உயிர்ப்பு", "2. இயேசுவின் விண்ணேற்றம்", "3. தூய ஆவியாரின் வருகை", "4. அன்னையின் விண்ணேற்பு", "5. அன்னைக்கு முடிசூட்டல்"];
      mysteriesEn = ["1. The Resurrection", "2. The Ascension", "3. Descent of the Holy Spirit", "4. The Assumption", "5. Coronation of Mary"];
    }

    // Opening Prayers
    _rosarySteps.addAll([
      {
        "titleTa": "சிலுவை அடையாளம்",
        "titleEn": "Sign of the Cross",
        "prayerTa": "தந்தை, மகன், தூய ஆவியாரின் பெயரால். ஆமென்.",
        "prayerEn": "In the name of the Father, and of the Son, and of the Holy Spirit. Amen.",
        "bead": 0
      },
      {
        "titleTa": creed['titleTa'],
        "titleEn": creed['titleEn'],
        "prayerTa": creed['bodyTa'],
        "prayerEn": creed['bodyEn'],
        "bead": 0
      },
      {
        "titleTa": ourFather['titleTa'],
        "titleEn": ourFather['titleEn'],
        "prayerTa": ourFather['bodyTa'],
        "prayerEn": ourFather['bodyEn'],
        "bead": 0
      },
    ]);

    // 3 Introductory Hail Marys
    for (int i = 1; i <= 3; i++) {
      _rosarySteps.add({
        "titleTa": "${hailMary['titleTa']} ($i/3)",
        "titleEn": "${hailMary['titleEn']} ($i/3)",
        "prayerTa": hailMary['bodyTa'],
        "prayerEn": hailMary['bodyEn'],
        "bead": 0
      });
    }

    _rosarySteps.add({
      "titleTa": gloryBe['titleTa'],
      "titleEn": gloryBe['titleEn'],
      "prayerTa": gloryBe['bodyTa'],
      "prayerEn": gloryBe['bodyEn'],
      "bead": 0
    });

    // 5 Decades
    for (int decade = 0; decade < 5; decade++) {
      _rosarySteps.add({
        "titleTa": "${mysteriesTa[decade]} - ${ourFather['titleTa']}",
        "titleEn": "${mysteriesEn[decade]} - ${ourFather['titleEn']}",
        "prayerTa": ourFather['bodyTa'],
        "prayerEn": ourFather['bodyEn'],
        "bead": 0
      });
      for (int h = 1; h <= 10; h++) {
        _rosarySteps.add({
          "titleTa": "${mysteriesTa[decade]} ($h/10)",
          "titleEn": "${mysteriesEn[decade]} ($h/10)",
          "prayerTa": hailMary['bodyTa'],
          "prayerEn": hailMary['bodyEn'],
          "bead": h
        });
      }
      _rosarySteps.add({
        "titleTa": "${gloryBe['titleTa']}",
        "titleEn": "${gloryBe['titleEn']}",
        "prayerTa": gloryBe['bodyTa'],
        "prayerEn": gloryBe['bodyEn'],
        "bead": 0
      });
    }

    // Closing Prayer (Hail Holy Queen)
    _rosarySteps.add({
      "titleTa": hailHolyQueen['titleTa'],
      "titleEn": hailHolyQueen['titleEn'],
      "prayerTa": hailHolyQueen['bodyTa'],
      "prayerEn": hailHolyQueen['bodyEn'],
      "bead": 0
    });
  }

  void _selectMystery(String key) {
    if (_selectedMystery != key) {
      HapticFeedback.selectionClick();
      setState(() {
        _selectedMystery = key;
        _loadMystery(key);
      });
    }
  }

  void _nextStep() {
    if (_currentIndex < _rosarySteps.length - 1) {
      _flutterTts.stop();
      int currentBead = _rosarySteps[_currentIndex]["bead"] ?? 0;

      // Stronger haptic pulse when finishing bead 10 or moving into a new decade
      if (currentBead == 10 || currentBead == 0) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.lightImpact();
      }

      setState(() {
        _isSpeaking = false;
        _isGoingForward = true;
        _currentIndex++;
      });
    } else {
      HapticFeedback.heavyImpact();
    }
  }

  void _prevStep() {
    if (_currentIndex > 0) {
      _flutterTts.stop();
      HapticFeedback.selectionClick();
      setState(() {
        _isSpeaking = false;
        _isGoingForward = false;
        _currentIndex--;
      });
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  Widget _buildMysteryChip(
    String key,
    String labelTa,
    String labelEn,
    Color mainColor,
    Color onMainColor,
    bool isDark,
  ) {
    final bool isSelected = _selectedMystery == key;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(
          widget.isTamil ? labelTa : labelEn,
          style: GoogleFonts.hindMadurai(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isSelected
                ? onMainColor
                : (isDark ? Colors.white : Colors.black87),
          ),
        ),
        selected: isSelected,
        selectedColor: mainColor,
        checkmarkColor: onMainColor,
        backgroundColor: mainColor.withValues(alpha: isDark ? 0.2 : 0.12),
        side: BorderSide(color: mainColor.withValues(alpha: 0.35)),
        onSelected: (_) => _selectMystery(key),
      ),
    );
  }

  Widget _buildInteractiveBeadBar(
    int activeBead,
    Color mainColor,
    Color onMainColor,
    bool isDark,
  ) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      child: activeBead > 0
          ? Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                decoration: BoxDecoration(
                  color: mainColor.withValues(alpha: isDark ? 0.15 : 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: mainColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(10, (index) {
                    int beadNumber = index + 1;
                    bool isDone = beadNumber < activeBead;
                    bool isCurrent = beadNumber == activeBead;

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      width: isCurrent ? 26 : 18,
                      height: isCurrent ? 26 : 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isCurrent
                            ? mainColor
                            : isDone
                                ? mainColor.withValues(alpha: 0.55)
                                : mainColor.withValues(alpha: 0.18),
                        border: isCurrent
                            ? Border.all(
                                color: onMainColor.withValues(alpha: 0.7),
                                width: 1.8,
                              )
                            : null,
                        boxShadow: isCurrent
                            ? [
                                BoxShadow(
                                  color: mainColor.withValues(alpha: 0.45),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                )
                              ]
                            : [],
                      ),
                      child: Center(
                        child: Text(
                          '$beadNumber',
                          style: TextStyle(
                            fontSize: isCurrent ? 11 : 9,
                            fontWeight: FontWeight.bold,
                            color: (isCurrent || isDone)
                                ? onMainColor
                                : (isDark ? Colors.white70 : Colors.black54),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF5F6FA);
    final Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black87;
    final Color subTextColor = isDark ? Colors.grey[400]! : Colors.grey.shade600;

    final currentStepData = _rosarySteps[_currentIndex];
    int activeBead = currentStepData["bead"] ?? 0;
    double progress = (_currentIndex + 1) / _rosarySteps.length;
    String stepKey = "${_selectedMystery}_$_currentIndex";

    return ValueListenableBuilder<Color>(
      valueListenable: LiturgicalThemeService.instance.activeColorNotifier,
      builder: (context, activeThemeColor, _) {
        final Color mainColor = widget.liturgicalColor ?? activeThemeColor;
        final Color onMainColor =
            LiturgicalThemeService.instance.getContrastTextColor(mainColor);

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            title: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: Text(
                widget.isTamil ? _mysterySetTa : _mysterySetEn,
                key: ValueKey<String>(_selectedMystery),
                style: GoogleFonts.hindMadurai(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: onMainColor,
                ),
              ),
            ),
            backgroundColor: mainColor,
            foregroundColor: onMainColor,
            iconTheme: IconThemeData(color: onMainColor),
            actions: [
              IconButton(
                icon: Icon(
                  _isSpeaking ? Icons.stop_circle : Icons.volume_up,
                  color: onMainColor,
                ),
                tooltip: widget.isTamil ? "ஒலி ஜெபம்" : "Audio Prayer",
                onPressed: _toggleSpeak,
              ),
            ],
          ),
          body: Column(
            children: [
              // Smooth animated progress bar
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                builder: (context, animatedValue, _) {
                  return LinearProgressIndicator(
                    value: animatedValue,
                    backgroundColor: mainColor.withValues(alpha: 0.2),
                    color: mainColor,
                    minHeight: 6,
                  );
                },
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    _buildMysteryChip('joyful', 'மகிழ்ச்சி', 'Joyful', mainColor, onMainColor, isDark),
                    _buildMysteryChip('sorrowful', 'துயர', 'Sorrowful', mainColor, onMainColor, isDark),
                    _buildMysteryChip('luminous', 'ஒளி', 'Luminous', mainColor, onMainColor, isDark),
                    _buildMysteryChip('glorious', 'மகிமை', 'Glorious', mainColor, onMainColor, isDark),
                  ],
                ),
              ),
              _buildInteractiveBeadBar(activeBead, mainColor, onMainColor, isDark),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        child: Text(
                          widget.isTamil
                              ? (currentStepData["titleTa"] ?? "")
                              : (currentStepData["titleEn"] ?? ""),
                          key: ValueKey<String>("title_$stepKey"),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.hindMadurai(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.brown.shade900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: GestureDetector(
                          onTapDown: (_) => setState(() => _isCardPressed = true),
                          onTapUp: (_) {
                            setState(() => _isCardPressed = false);
                            _nextStep();
                          },
                          onTapCancel: () => setState(() => _isCardPressed = false),
                          child: AnimatedScale(
                            scale: _isCardPressed ? 0.97 : 1.0,
                            duration: const Duration(milliseconds: 110),
                            curve: Curves.easeOut,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                      alpha: _isCardPressed ? 0.03 : 0.06,
                                    ),
                                    blurRadius: _isCardPressed ? 6 : 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 280),
                                  switchInCurve: Curves.easeOutCubic,
                                  switchOutCurve: Curves.easeIn,
                                  transitionBuilder: (Widget child, Animation<double> animation) {
                                    final double offsetX = _isGoingForward ? 0.04 : -0.04;
                                    final slideAnimation = Tween<Offset>(
                                      begin: Offset(offsetX, 0),
                                      end: Offset.zero,
                                    ).animate(animation);
                                    return FadeTransition(
                                      opacity: animation,
                                      child: SlideTransition(position: slideAnimation, child: child),
                                    );
                                  },
                                  child: SingleChildScrollView(
                                    key: ValueKey<String>("prayer_$stepKey"),
                                    child: Text(
                                      widget.isTamil
                                          ? (currentStepData["prayerTa"] ?? "")
                                          : (currentStepData["prayerEn"] ?? ""),
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.hindMadurai(
                                        fontSize: 19,
                                        height: 1.6,
                                        color: textColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.isTamil
                            ? "அடுத்த மணிக்கு திரையைத் தொடவும்"
                            : "Tap card to advance bead",
                        style: TextStyle(fontSize: 12, color: subTextColor),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _currentIndex > 0 ? _prevStep : null,
                            icon: const Icon(Icons.arrow_back),
                            label: Text(
                              widget.isTamil ? "முந்தையது" : "Previous",
                              style: GoogleFonts.hindMadurai(),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                              foregroundColor: textColor,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: _currentIndex < _rosarySteps.length - 1 ? _nextStep : null,
                            icon: const Icon(Icons.arrow_forward),
                            label: Text(
                              widget.isTamil ? "அடுத்தது" : "Next",
                              style: GoogleFonts.hindMadurai(),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: mainColor,
                              foregroundColor: onMainColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}