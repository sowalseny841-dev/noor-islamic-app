import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import '../../../../core/i18n/app_lang.dart';
import '../../../../shared/services/storage_service.dart';
import '../../domain/quran_text.dart';

/// Un récitateur et son identifiant d'édition audio sur AlQuran.cloud.
class Reciter {
  final String name;
  final String edition;

  const Reciter(this.name, this.edition);
}

/// Un verset affiché à l'écran.
class Ayah {
  final int surah;
  final int numberInSurah;
  final int globalNumber;
  final int juz;
  final String arabic;
  final String translation;

  const Ayah({
    required this.surah,
    required this.numberInSurah,
    required this.globalNumber,
    required this.juz,
    required this.arabic,
    required this.translation,
  });

  String get key => '$surah:$numberInSurah';

  Map<String, dynamic> toJson() => {
        'surah': surah,
        'n': numberInSurah,
        'g': globalNumber,
        'juz': juz,
        'ar': arabic,
        'fr': translation,
      };

  factory Ayah.fromJson(Map<String, dynamic> j) => Ayah(
        surah: j['surah'] as int,
        numberInSurah: j['n'] as int,
        globalNumber: j['g'] as int,
        juz: j['juz'] as int,
        arabic: j['ar'] as String,
        translation: j['fr'] as String,
      );
}

class QuranController extends GetxController {
  /// Version du format de cache : à incrémenter si [Ayah.toJson] change.
  static const int _cacheVersion = 2;

  final _dio = Dio(BaseOptions(
    baseUrl: 'https://api.alquran.cloud/v1',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
  ));

  final StorageService _storage = Get.find<StorageService>();
  final AudioPlayer _player = AudioPlayer();
  final List<StreamSubscription> _subs = [];

  static const List<Reciter> reciters = [
    Reciter('Mishary Rashid Alafasy', 'ar.alafasy'),
    Reciter('Abdul Basit Abdul Samad (Murattal)', 'ar.abdulbasitmurattal'),
    Reciter('Mahmoud Khalil Al-Husary', 'ar.husary'),
    Reciter('Mohamed Siddiq Al-Minshawi', 'ar.minshawi'),
    Reciter('Maher Al-Muaiqly', 'ar.mahermuaiqly'),
    Reciter('Abu Bakr Al-Shatri', 'ar.shaatree'),
    Reciter('Saud Al-Shuraim', 'ar.saoodshuraym'),
  ];

  // --- Affichage ---
  final RxBool showTranslation = true.obs;
  final RxDouble fontSize = 26.0.obs;

  // --- Signets & reprise ---
  final RxList<String> bookmarks = <String>[].obs;
  final RxnString lastRead = RxnString();

  // --- Liste des sourates ---
  final RxList<Map<String, dynamic>> surahs = <Map<String, dynamic>>[].obs;
  final RxBool isLoadingSurahs = true.obs;
  final RxString surahsError = ''.obs;

  // --- Versets ---
  final RxList<Ayah> currentAyahs = <Ayah>[].obs;
  final RxBool isLoadingAyahs = false.obs;
  final RxString ayahsError = ''.obs;
  final RxInt loadedSurahNumber = 0.obs;

  /// Édition de traduction affichée sous chaque verset, selon la langue de
  /// l'interface ; aucune en arabe (le texte original suffit).
  static String translationEditionFor(String lang) {
    switch (lang) {
      case 'en':
        return 'en.sahih';
      case 'ar':
        return '';
      default:
        return 'fr.hamidullah';
    }
  }

  String get translationEdition => translationEditionFor(AppLang.code);

  bool get hasTranslation => translationEdition.isNotEmpty;

  /// Édition des versets actuellement chargés.
  String _loadedEdition = '';

  // --- Audio ---
  final RxString selectedReciter = 'ar.alafasy'.obs;
  final RxBool isPlaying = false.obs;
  final RxBool isAudioLoading = false.obs;
  final RxInt playingSurah = 0.obs;

  /// Numéro (dans la sourate) du verset en cours de récitation, 0 si aucun.
  final RxInt playingAyah = 0.obs;

  @override
  void onInit() {
    super.onInit();
    bookmarks.value = _storage.quranBookmarks;
    lastRead.value = _storage.lastRead;
    selectedReciter.value = _storage.quranReciter;
    _subs.add(_player.playerStateStream.listen((state) {
      isPlaying.value =
          state.playing && state.processingState != ProcessingState.completed;
      if (state.processingState == ProcessingState.completed) {
        playingAyah.value = 0;
      }
    }));
    _subs.add(_player.currentIndexStream.listen((index) {
      if (index != null && playingSurah.value != 0) {
        playingAyah.value = index + 1;
      }
    }));
    _loadSurahs();
    AppLang.addListener(onLanguageChanged);
  }

  @override
  void onClose() {
    AppLang.removeListener(onLanguageChanged);
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.onClose();
  }

  Reciter get reciter =>
      reciters.firstWhere((r) => r.edition == selectedReciter.value,
          orElse: () => reciters.first);

  // ================= Sourates =================

  Future<File> _file(String name) async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$name');
  }

  Future<void> _loadSurahs() async {
    isLoadingSurahs.value = true;
    surahsError.value = '';
    final cache = await _file('quran_surahs_v$_cacheVersion.json');
    try {
      if (await cache.exists()) {
        surahs.value = (jsonDecode(await cache.readAsString()) as List)
            .cast<Map<String, dynamic>>();
        return;
      }
      final response = await _dio.get('/surah');
      if (response.statusCode == 200 && response.data['code'] == 200) {
        final list = response.data['data'] as List;
        surahs.value = list
            .map<Map<String, dynamic>>((s) => {
                  'number': s['number'] as int,
                  'name': s['englishName'] as String,
                  'nameAr': s['name'] as String,
                  'verses': s['numberOfAyahs'] as int,
                  'type': (s['revelationType'] as String) == 'Meccan'
                      ? 'Mecquoise'
                      : 'Médinoise',
                })
            .toList();
        await cache.writeAsString(jsonEncode(surahs.toList()));
      }
    } on DioException {
      surahsError.value =
          'Connexion impossible. Vérifiez votre réseau puis réessayez.'.tr;
    } catch (_) {
      surahsError.value = 'Erreur inattendue.'.tr;
    } finally {
      isLoadingSurahs.value = false;
    }
  }

  Future<void> retrySurahs() => _loadSurahs();

  Map<String, dynamic>? surahInfo(int number) =>
      surahs.firstWhereOrNull((s) => s['number'] == number);

  /// Nom d'une sourate dans la langue de l'interface : nom arabe en arabe,
  /// translittération sinon.
  static String nameOf(Map<String, dynamic> info) =>
      AppLang.isArabic ? info['nameAr'] as String : info['name'] as String;

  String surahName(int number) {
    final info = surahInfo(number);
    if (info == null) return 'Sourate @n'.trParams({'n': '$number'});
    return nameOf(info);
  }

  /// « Mecquoise • 7 versets », traduit.
  static String surahDetails(Map<String, dynamic> info) =>
      '@type • @n versets'.trParams({
        'type': (info['type'] as String).tr,
        'n': '${info['verses']}',
      });

  // ================= Versets =================

  Future<void> fetchSurahAyahs(int surahNumber) async {
    final edition = translationEdition;
    if (loadedSurahNumber.value == surahNumber &&
        currentAyahs.isNotEmpty &&
        _loadedEdition == edition) {
      return;
    }
    isLoadingAyahs.value = true;
    ayahsError.value = '';
    currentAyahs.clear();

    try {
      // Le nom historique (sans suffixe) correspond à la traduction française :
      // on le garde pour ne pas invalider les caches hors-ligne existants.
      final suffix = edition == 'fr.hamidullah'
          ? ''
          : '_${edition.isEmpty ? 'ar' : edition}';
      final cache =
          await _file('quran_v${_cacheVersion}_surah_$surahNumber$suffix.json');
      try {
        if (await cache.exists()) {
          currentAyahs.value = (jsonDecode(await cache.readAsString()) as List)
              .map((e) => Ayah.fromJson(e as Map<String, dynamic>))
              .toList();
          loadedSurahNumber.value = surahNumber;
          _loadedEdition = edition;
          return;
        }
      } catch (_) {
        // Cache illisible : on recharge depuis le réseau.
      }

      try {
        final response = await _dio.get(
          edition.isEmpty
              ? '/surah/$surahNumber/editions/quran-uthmani'
              : '/surah/$surahNumber/editions/quran-uthmani,$edition',
        );
        if (response.statusCode == 200 && response.data['code'] == 200) {
          final editions = response.data['data'] as List;
          final arabicAyahs = editions[0]['ayahs'] as List;
          final translated =
              edition.isEmpty ? null : editions[1]['ayahs'] as List;
          currentAyahs.value = List.generate(arabicAyahs.length, (i) {
            final a = arabicAyahs[i];
            final n = a['numberInSurah'] as int;
            return Ayah(
              surah: surahNumber,
              numberInSurah: n,
              globalNumber: a['number'] as int,
              juz: a['juz'] as int,
              // L'édition uthmani inclut la basmala dans le verset 1 de chaque
              // sourate (sauf Al-Fatiha, où elle est le verset 1) : on l'affiche
              // à part, en en-tête, pour ne pas la dupliquer.
              arabic: QuranText.stripLeadingBasmala(
                  a['text'] as String, surahNumber, n),
              translation:
                  translated == null ? '' : translated[i]['text'] as String,
            );
          });
          loadedSurahNumber.value = surahNumber;
          _loadedEdition = edition;
          // Mise en cache automatique pour la lecture hors-ligne.
          await cache.writeAsString(
              jsonEncode(currentAyahs.map((a) => a.toJson()).toList()));
        }
      } on DioException {
        ayahsError.value =
            'Impossible de charger les versets. Vérifiez votre connexion.'.tr;
      } catch (_) {
        ayahsError.value = 'Erreur inattendue lors du chargement.'.tr;
      }
    } finally {
      // Un retour anticipé depuis le cache doit aussi lever le chargement,
      // sinon l'écran de sourate reste bloqué sur l'indicateur.
      isLoadingAyahs.value = false;
    }
  }

  /// Appelé après un changement de langue : recharge la sourate ouverte avec
  /// la traduction correspondant à la nouvelle langue.
  Future<void> onLanguageChanged() async {
    if (_loadedEdition == translationEdition) return;
    final open = loadedSurahNumber.value;
    if (open != 0) await fetchSurahAyahs(open);
  }

  // ================= Signets & reprise =================

  bool isBookmarked(Ayah ayah) => bookmarks.contains(ayah.key);

  Future<void> toggleBookmark(Ayah ayah) async {
    await _storage.toggleQuranBookmark(ayah.key);
    bookmarks.value = _storage.quranBookmarks;
  }

  Future<void> removeBookmark(String key) async {
    await _storage.toggleQuranBookmark(key);
    bookmarks.value = _storage.quranBookmarks;
  }

  Future<void> markLastRead(Ayah ayah) async {
    await _storage.setLastRead(ayah.key);
    lastRead.value = ayah.key;
  }

  // ================= Audio =================

  Future<void> selectReciter(String edition) async {
    selectedReciter.value = edition;
    await _storage.setQuranReciter(edition);
    if (playingSurah.value != 0) await stopAudio();
  }

  /// Lance la récitation de la sourate à partir du verset [fromAyah].
  Future<void> playSurah(int surahNumber, {int fromAyah = 1}) async {
    // Même sourate déjà chargée : on se contente de sauter au verset.
    if (playingSurah.value == surahNumber && _player.audioSource != null) {
      await _player.seek(Duration.zero, index: fromAyah - 1);
      await _player.play();
      return;
    }
    isAudioLoading.value = true;
    try {
      final response = await _dio.get('/surah/$surahNumber/${reciter.edition}');
      final ayahs = response.data['data']['ayahs'] as List;
      final source = ConcatenatingAudioSource(
        children: [
          for (final a in ayahs)
            AudioSource.uri(Uri.parse(a['audio'] as String)),
        ],
      );
      await _player.setAudioSource(source, initialIndex: fromAyah - 1);
      playingSurah.value = surahNumber;
      playingAyah.value = fromAyah;
      unawaited(_player.play());
    } catch (_) {
      Get.snackbar('Récitation indisponible'.tr,
          'Vérifiez votre connexion internet puis réessayez.'.tr);
    } finally {
      isAudioLoading.value = false;
    }
  }

  Future<void> togglePlayPause(int surahNumber) async {
    if (playingSurah.value != surahNumber) {
      await playSurah(surahNumber);
    } else if (_player.playing) {
      await _player.pause();
    } else {
      if (_player.processingState == ProcessingState.completed) {
        await _player.seek(Duration.zero, index: 0);
      }
      await _player.play();
    }
  }

  Future<void> nextAyah() => _player.seekToNext();

  Future<void> previousAyah() => _player.seekToPrevious();

  Future<void> stopAudio() async {
    await _player.stop();
    playingSurah.value = 0;
    playingAyah.value = 0;
  }

  // ================= Affichage =================

  void toggleTranslation() => showTranslation.value = !showTranslation.value;

  void increaseFontSize() {
    if (fontSize.value < 40) fontSize.value += 2;
  }

  void decreaseFontSize() {
    if (fontSize.value > 18) fontSize.value -= 2;
  }
}
