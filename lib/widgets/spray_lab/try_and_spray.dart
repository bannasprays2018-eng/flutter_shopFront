import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/api_client.dart';
import '../../core/constants.dart';
import '../../models/product.dart';
import '../../screens/product_detail_screen.dart';

enum SprayCapType { skinny, universal, fat, soft, calligraphy }

class SprayCapProfile {
  final SprayCapType type;
  final String name;
  final String shortLabel;
  final String description;
  final IconData icon;
  final double particleDensity;
  final double gaussianFalloff;
  final double oversprayHalo;
  final double aspectRatio;
  final double minWidth;
  final double maxWidth;
  final String realName;
  final double price;

  const SprayCapProfile({
    required this.type,
    required this.name,
    required this.shortLabel,
    required this.description,
    required this.icon,
    required this.particleDensity,
    required this.gaussianFalloff,
    required this.oversprayHalo,
    required this.aspectRatio,
    required this.minWidth,
    required this.maxWidth,
    required this.realName,
    required this.price,
  });
}

class SpraySurfaceOption {
  final String id;
  final String slug;
  final String name;
  final String category;
  final Color bgColor;
  final double roughness;

  const SpraySurfaceOption({
    required this.id,
    required this.slug,
    required this.name,
    required this.category,
    required this.bgColor,
    required this.roughness,
  });
}

class SprayLabShade {
  final String id;
  final String code;
  final String name;
  final String hex;
  final String category;
  final double price;
  final String slug;
  final String finish;

  const SprayLabShade({
    required this.id,
    required this.code,
    required this.name,
    required this.hex,
    required this.category,
    required this.price,
    required this.slug,
    this.finish = 'matte',
  });

  Color get color {
    var clean = hex.replaceAll('#', '').trim();
    if (clean.length == 3) {
      clean = clean.split('').map((c) => '$c$c').join();
    }
    final parsed = int.tryParse('FF$clean', radix: 16);
    return parsed != null ? Color(parsed) : const Color(0xFFFBCEB1);
  }
}

class _SprayDab {
  final Offset worldPosition;
  final Color color;
  final SprayCapProfile cap;
  final double width;
  final double flow;
  final int seed;

  const _SprayDab({
    required this.worldPosition,
    required this.color,
    required this.cap,
    required this.width,
    required this.flow,
    required this.seed,
  });
}

class _SprayStroke {
  final List<_SprayDab> dabs;
  ui.Picture? cachedPicture;

  _SprayStroke(this.dabs);

  void invalidateCache() {
    cachedPicture?.dispose();
    cachedPicture = null;
  }

  void ensureBaked() {
    if (cachedPicture != null || dabs.isEmpty) return;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (final dab in dabs) {
      _paintWebsiteAerosolBurst(canvas, dab);
    }
    cachedPicture = recorder.endRecording();
  }
}

/// Procreate-inspired interactive Spray Lab ("spray and try") widget supporting
/// both a clean landscape-proportioned embedded studio and a dedicated
/// fullscreen Landscape Studio mode with vertical brush rails, continuous
/// aerosol stroke interpolation, surface textures, and live palette bag.
class TryAndSpray extends StatefulWidget {
  final ApiClient? apiClient;
  final bool bounded;
  final bool forceLandscapeInFullscreen;
  final ValueChanged<SprayLabShade>? onShadeTried;
  final ValueChanged<List<SprayLabShade>>? onPaletteChanged;
  final SprayLabShade? initialShade;

  const TryAndSpray({
    super.key,
    this.apiClient,
    this.bounded = true,
    this.forceLandscapeInFullscreen = true,
    this.onShadeTried,
    this.onPaletteChanged,
    this.initialShade,
  });

  /// Extracts a clean display name matching `extractCleanColorName` on web.
  static String extractCleanColorName(String rawName, [String? description]) {
    if (rawName.isEmpty) return 'Banna Shade';
    var extracted = '';

    if (description != null && description.isNotEmpty) {
      final htmlMatch = RegExp(
        r'Color Name:\s*<\/strong>\s*([^<]+)',
        caseSensitive: false,
      ).firstMatch(description);
      final plainMatch = RegExp(
        r'Color Name:\s*([^\n<]+)',
        caseSensitive: false,
      ).firstMatch(description);
      final candidate = htmlMatch?.group(1) ?? plainMatch?.group(1);
      if (candidate != null && candidate.trim().isNotEmpty) {
        extracted = candidate.trim();
      }
    }

    if (extracted.isEmpty) {
      final parts = rawName.split(RegExp(r'\s*-\s*'));
      if (parts.length > 1 && parts[0].trim().isNotEmpty) {
        extracted = parts[0].trim();
      } else {
        extracted = rawName
            .replaceAll(RegExp(r'\s*-\s*Art Series.*$', caseSensitive: false), '')
            .replaceAll(RegExp(r'\s*Art Series.*$', caseSensitive: false), '')
            .replaceAll(RegExp(r'\s*-\s*Krayon.*$', caseSensitive: false), '')
            .replaceAll(
              RegExp(r'\s*Acrylic Spray Paint.*$', caseSensitive: false),
              '',
            )
            .replaceAll(RegExp(r'\s*by Banna.*$', caseSensitive: false), '')
            .replaceAll(
              RegExp(r'\s*Graffiti Spray Paint.*$', caseSensitive: false),
              '',
            )
            .trim();
      }
    }

    return extracted
        .replaceAll(
          RegExp(r'\s*650\s*(?:°\s*C|deg(?:ree)?s?\s*C?|c)?', caseSensitive: false),
          '',
        )
        .trim();
  }

  static const Map<SprayCapType, SprayCapProfile> capProfiles = {
    SprayCapType.skinny: SprayCapProfile(
      type: SprayCapType.skinny,
      name: 'Skinny Cap',
      shortLabel: 'Skinny',
      description: 'Fine detail & sharp outline aerosol nozzle (0.64mm)',
      icon: LucideIcons.pencil,
      particleDensity: 1.2,
      gaussianFalloff: 0.3,
      oversprayHalo: 0.15,
      aspectRatio: 1.0,
      minWidth: 5,
      maxWidth: 25,
      realName: 'Banna Skinny Cap',
      price: 28,
    ),
    SprayCapType.universal: SprayCapProfile(
      type: SprayCapType.universal,
      name: 'Universal Cap',
      shortLabel: 'Universal',
      description: 'Medium-width clean spray with balanced mist (3mm-20mm)',
      icon: LucideIcons.circle,
      particleDensity: 1.0,
      gaussianFalloff: 0.6,
      oversprayHalo: 0.35,
      aspectRatio: 1.0,
      minWidth: 15,
      maxWidth: 60,
      realName: 'Nightquill Slim Dart Cap',
      price: 189,
    ),
    SprayCapType.fat: SprayCapProfile(
      type: SprayCapType.fat,
      name: 'Fat Cap',
      shortLabel: 'Fat',
      description: 'Wide coverage for fast fill-ins and large flares (40-60cm)',
      icon: LucideIcons.maximize2,
      particleDensity: 0.8,
      gaussianFalloff: 0.9,
      oversprayHalo: 0.6,
      aspectRatio: 1.0,
      minWidth: 40,
      maxWidth: 140,
      realName: "81 CAP — World's Fattest Spray Cap",
      price: 179,
    ),
    SprayCapType.soft: SprayCapProfile(
      type: SprayCapType.soft,
      name: 'Soft Cap',
      shortLabel: 'Soft',
      description: 'Ultra-feathered mist for smooth gradients and shadows',
      icon: LucideIcons.cloud,
      particleDensity: 0.5,
      gaussianFalloff: 1.4,
      oversprayHalo: 0.85,
      aspectRatio: 1.0,
      minWidth: 20,
      maxWidth: 90,
      realName: 'Nightquill Soft Touch Adapter',
      price: 249,
    ),
    SprayCapType.calligraphy: SprayCapProfile(
      type: SprayCapType.calligraphy,
      name: 'Calligraphy Cap',
      shortLabel: 'Chisel',
      description: 'Elliptical dynamic chisel tip for lettering flares',
      icon: LucideIcons.feather,
      particleDensity: 1.1,
      gaussianFalloff: 0.4,
      oversprayHalo: 0.25,
      aspectRatio: 2.8,
      minWidth: 10,
      maxWidth: 70,
      realName: 'Nightquill Big Shotty Fan Cap',
      price: 199,
    ),
  };

  static const List<SpraySurfaceOption> defaultSurfaces = [
    SpraySurfaceOption(
      id: '1',
      slug: 'white-wall',
      name: 'Studio White Wall',
      category: 'Studio',
      bgColor: Color(0xFFF3F4F6),
      roughness: 0.1,
    ),
    SpraySurfaceOption(
      id: '2',
      slug: 'brick',
      name: 'Red Brick Wall',
      category: 'Street',
      bgColor: Color(0xFF8B3A2B),
      roughness: 0.85,
    ),
    SpraySurfaceOption(
      id: '3',
      slug: 'concrete',
      name: 'Raw Concrete Wall',
      category: 'Street',
      bgColor: Color(0xFF4A4D52),
      roughness: 0.7,
    ),
    SpraySurfaceOption(
      id: '4',
      slug: 'metal',
      name: 'Sheet Metal Panel',
      category: 'Industrial',
      bgColor: Color(0xFF2A2E33),
      roughness: 0.2,
    ),
    SpraySurfaceOption(
      id: '5',
      slug: 'wood',
      name: 'Wooden Board',
      category: 'Natural',
      bgColor: Color(0xFF5C4033),
      roughness: 0.6,
    ),
    SpraySurfaceOption(
      id: '6',
      slug: 'garage-door',
      name: 'Corrugated Garage Door',
      category: 'Street',
      bgColor: Color(0xFF374151),
      roughness: 0.5,
    ),
    SpraySurfaceOption(
      id: '7',
      slug: 'black-wall',
      name: 'Dark Studio Wall',
      category: 'Studio',
      bgColor: Color(0xFF111115),
      roughness: 0.15,
    ),
  ];

  static const List<SprayLabShade> fallbackCatalog = [
    SprayLabShade(
      id: 'bn-apricot',
      code: 'BN-001',
      name: 'Apricot',
      hex: '#FBCEB1',
      category: 'Graffiti',
      price: 349,
      slug: 'apricot-art-series',
    ),
    SprayLabShade(
      id: 'bn-anthracite',
      code: 'BN-002',
      name: 'Anthracite Grey',
      hex: '#3C4146',
      category: 'Graffiti',
      price: 349,
      slug: 'anthracite-grey-art-series',
    ),
    SprayLabShade(
      id: 'bn-middle-violet',
      code: 'BN-003',
      name: 'Middle Violet',
      hex: '#8A2BE2',
      category: 'Graffiti',
      price: 349,
      slug: 'middle-violet-art-series',
    ),
    SprayLabShade(
      id: 'bn-kiwi-dark',
      code: 'BN-004',
      name: 'Kiwi Dark',
      hex: '#1E5631',
      category: 'Graffiti',
      price: 349,
      slug: 'kiwi-dark-art-series',
    ),
    SprayLabShade(
      id: 'bn-dark-babe-pink',
      code: 'BN-005',
      name: 'Dark Babe Pink',
      hex: '#D95B82',
      category: 'Graffiti',
      price: 349,
      slug: 'dark-babe-pink-art-series',
    ),
    SprayLabShade(
      id: 'bn-babe-pink',
      code: 'BN-006',
      name: 'Babe Pink',
      hex: '#F7BAC5',
      category: 'Graffiti',
      price: 349,
      slug: 'babe-pink-art-series',
    ),
    SprayLabShade(
      id: 'bn-turquoise',
      code: 'BN-007',
      name: 'Turquoise',
      hex: '#30D5C8',
      category: 'Graffiti',
      price: 349,
      slug: 'turquoise-art-series',
    ),
    SprayLabShade(
      id: 'bn-sage-dark',
      code: 'BN-008',
      name: 'Sage Dark',
      hex: '#5B6E57',
      category: 'Graffiti',
      price: 349,
      slug: 'sage-dark-art-series',
    ),
    SprayLabShade(
      id: 'bn-erica-light',
      code: 'BN-009',
      name: 'Erica Light',
      hex: '#FFB7C5',
      category: 'Graffiti',
      price: 349,
      slug: 'erica-light-art-series',
    ),
    SprayLabShade(
      id: 'bn-pista-green',
      code: 'BN-010',
      name: 'Pista Green',
      hex: '#93C572',
      category: 'Graffiti',
      price: 349,
      slug: 'pista-green-art-series',
    ),
    SprayLabShade(
      id: 'bn-erica-middle',
      code: 'BN-011',
      name: 'Erica Middle',
      hex: '#FF69B4',
      category: 'Graffiti',
      price: 349,
      slug: 'erica-middle-art-series',
    ),
    SprayLabShade(
      id: 'bn-sage-light',
      code: 'BN-012',
      name: 'Sage Light',
      hex: '#9DC183',
      category: 'Graffiti',
      price: 349,
      slug: 'sage-light-art-series',
    ),
    SprayLabShade(
      id: 'bn-honey-dark',
      code: 'BN-013',
      name: 'Honey Dark',
      hex: '#B8860B',
      category: 'Graffiti',
      price: 349,
      slug: 'honey-dark-art-series',
    ),
  ];

  @override
  State<TryAndSpray> createState() => _TryAndSprayState();
}

class _TryAndSprayState extends State<TryAndSpray> {
  late SprayLabShade _activeShade;
  SprayCapType _activeCap = SprayCapType.universal;
  double _sprayWidth = 45;
  double _flow = 0.6;
  bool _isSpraying = false;
  bool _isPanMode = false;
  late bool _touchPaintActive;
  bool _showWalkthrough = true;

  Offset _pan = Offset.zero;
  double _zoom = 1.0;
  double _baseScaleZoom = 1.0;
  Offset? _lastFocalPoint;
  Offset? _activeWorldPoint;
  bool _multiTouchGesture = false;
  Timer? _holdSprayTimer;

  List<SprayLabShade> _catalog = TryAndSpray.fallbackCatalog;
  List<SpraySurfaceOption> _surfaces = TryAndSpray.defaultSurfaces;
  SpraySurfaceOption _activeSurface =
      TryAndSpray.defaultSurfaces[1]; // Red Brick Wall

  final List<SprayLabShade> _activePalette = [];
  final List<_SprayStroke> _strokes = [];
  final List<_SprayStroke> _redoStrokes = [];
  _SprayStroke? _currentStroke;
  int _seedCounter = 1;

  @override
  void initState() {
    super.initState();
    _activeShade = widget.initialShade ?? TryAndSpray.fallbackCatalog.first;
    _touchPaintActive = !widget.bounded;
    _showWalkthrough = widget.bounded;
    _loadStudioData();
  }

  @override
  void dispose() {
    _holdSprayTimer?.cancel();
    for (final s in _strokes) {
      s.invalidateCache();
    }
    for (final s in _redoStrokes) {
      s.invalidateCache();
    }
    super.dispose();
  }

  Color _parseColor(String? raw, Color fallback) {
    if (raw == null || raw.isEmpty) return fallback;
    var clean = raw.replaceAll('#', '').trim();
    if (clean.length == 3) {
      clean = clean.split('').map((c) => '$c$c').join();
    }
    final value = int.tryParse('FF$clean', radix: 16);
    return value != null ? Color(value) : fallback;
  }

  Future<void> _loadStudioData() async {
    final client = widget.apiClient ?? ApiClient();
    try {
      final results = await Future.wait([
        client
            .get(
              '${AppConstants.catalogProductsEndpoint}?category_slug=graffiti-series-sprays&limit=100',
            )
            .catchError((_) => null),
        client.get('/web/spray-lab/surfaces').catchError((_) => null),
      ]);

      final prodRes = results[0];
      if (prodRes is Map && prodRes['data'] is List) {
        final rawList = prodRes['data'] as List;
        final mapped = <SprayLabShade>[];
        for (int idx = 0; idx < rawList.length; idx++) {
          final item = rawList[idx];
          if (item is! Map) continue;
          final map = Map<String, dynamic>.from(item);
          final catMap = map['category_details'] is Map
              ? Map<String, dynamic>.from(map['category_details'] as Map)
              : const <String, dynamic>{};
          final catSlug = (catMap['slug'] ?? '').toString().toLowerCase();
          final catName =
              (catMap['name'] ?? map['category'] ?? '').toString().toLowerCase();
          final rawTitle = (map['name'] ?? map['title'] ?? '').toString();
          final lowerTitle = rawTitle.toLowerCase();

          if (lowerTitle.contains('krayon') ||
              catSlug.contains('diy') ||
              catName.contains('diy') ||
              catSlug.contains('automotive') ||
              catSlug.contains('actuator-caps') ||
              catSlug.contains('merchandise') ||
              lowerTitle.contains('t-shirt') ||
              lowerTitle.contains('glove') ||
              lowerTitle.contains('cap') ||
              lowerTitle.contains('nozzle') ||
              lowerTitle.contains('declogger')) {
            continue;
          }

          final isGraffiti = catSlug == 'graffiti-series-sprays' ||
              catName.contains('graffiti') ||
              lowerTitle.contains('art series') ||
              lowerTitle.contains('graffiti');
          if (!isGraffiti) continue;

          final media = map['media'] is List ? map['media'] as List : const [];
          final firstMedia = media.isNotEmpty ? media.first.toString() : '';
          final hex = (map['accentHex']?.toString().isNotEmpty == true)
              ? map['accentHex'].toString()
              : (firstMedia.startsWith('#') ? firstMedia : '#FF1E1E');

          final variants =
              map['variants'] is List ? map['variants'] as List : const [];
          final firstSku = (variants.isNotEmpty && variants.first is Map)
              ? (variants.first as Map)['sku']?.toString()
              : null;

          mapped.add(
            SprayLabShade(
              id: map['id']?.toString() ?? 'prod-$idx',
              code: firstSku ??
                  map['sku_code']?.toString() ??
                  map['shade_code']?.toString() ??
                  'BN-${(idx + 1).toString().padLeft(3, '0')}',
              name: TryAndSpray.extractCleanColorName(
                rawTitle,
                map['description']?.toString(),
              ),
              hex: hex,
              category: 'Graffiti Series',
              price: double.tryParse(map['price']?.toString() ?? '') ?? 349,
              slug: map['slug']?.toString() ?? 'shade-$idx',
              finish: map['finish']?.toString() ?? 'matte',
            ),
          );
        }

        if (mapped.isNotEmpty && mounted) {
          setState(() {
            _catalog = mapped;
          });
        }
      }

      final surfRes = results[1];
      if (surfRes is Map && surfRes['items'] is List) {
        final items = surfRes['items'] as List;
        final parsed = <SpraySurfaceOption>[];
        for (int i = 0; i < items.length; i++) {
          final raw = items[i];
          if (raw is! Map) continue;
          final m = Map<String, dynamic>.from(raw);
          parsed.add(
            SpraySurfaceOption(
              id: m['id']?.toString() ?? 'surf-$i',
              slug: m['slug']?.toString() ?? 'concrete',
              name: m['name']?.toString() ?? 'Studio Wall',
              category: m['category']?.toString() ?? 'Studio',
              bgColor: _parseColor(
                m['bg_color']?.toString(),
                const Color(0xFF4A4D52),
              ),
              roughness:
                  double.tryParse(m['roughness']?.toString() ?? '') ?? 0.5,
            ),
          );
        }
        if (parsed.isNotEmpty && mounted) {
          setState(() {
            _surfaces = parsed;
            _activeSurface = parsed.firstWhere(
              (s) => s.slug == _activeSurface.slug,
              orElse: () => parsed.first,
            );
          });
        }
      }
    } catch (_) {}
  }

  void _selectShade(SprayLabShade shade, {bool addToBag = false}) {
    setState(() {
      _activeShade = shade;
      if (addToBag && !_activePalette.any((s) => s.id == shade.id)) {
        _activePalette.add(shade);
        widget.onPaletteChanged?.call(List.unmodifiable(_activePalette));
      }
    });
  }

  void _recordTried(SprayLabShade shade) {
    if (!_activePalette.any((s) => s.id == shade.id)) {
      _activePalette.add(shade);
      widget.onPaletteChanged?.call(List.unmodifiable(_activePalette));
    }
    widget.onShadeTried?.call(shade);
  }

  Offset _screenToWorld(Offset localPos) {
    return Offset(
      localPos.dx / _zoom + _pan.dx,
      localPos.dy / _zoom + _pan.dy,
    );
  }

  void _undo() {
    if (_strokes.isEmpty) return;
    setState(() => _redoStrokes.add(_strokes.removeLast()));
  }

  void _redo() {
    if (_redoStrokes.isEmpty) return;
    setState(() => _strokes.add(_redoStrokes.removeLast()));
  }

  void _clearCanvas() {
    if (_strokes.isEmpty && _redoStrokes.isEmpty) return;
    setState(() {
      for (final s in _strokes) {
        s.invalidateCache();
      }
      for (final s in _redoStrokes) {
        s.invalidateCache();
      }
      _strokes.clear();
      _redoStrokes.clear();
      _currentStroke = null;
    });
  }

  void _startHoldTimer() {
    _holdSprayTimer?.cancel();
    _holdSprayTimer = Timer.periodic(const Duration(milliseconds: 34), (_) {
      if (!mounted || !_isSpraying || _multiTouchGesture || _isPanMode) {
        _holdSprayTimer?.cancel();
        return;
      }
      final worldPos = _activeWorldPoint;
      final stroke = _currentStroke;
      if (worldPos == null || stroke == null) return;
      final cap = TryAndSpray.capProfiles[_activeCap]!;
      setState(() {
        stroke.dabs.add(
          _SprayDab(
            worldPosition: worldPos,
            color: _activeShade.color,
            cap: cap,
            width: _sprayWidth,
            flow: _flow,
            seed: _seedCounter++,
          ),
        );
      });
    });
  }

  void _handleScaleStart(ScaleStartDetails details) {
    _multiTouchGesture = details.pointerCount >= 2;
    _baseScaleZoom = _zoom;
    _lastFocalPoint = details.localFocalPoint;

    if (_isPanMode || _multiTouchGesture) {
      _holdSprayTimer?.cancel();
      _isSpraying = false;
      return;
    }
    if (!_touchPaintActive) return;

    final worldPos = _screenToWorld(details.localFocalPoint);
    _activeWorldPoint = worldPos;
    final cap = TryAndSpray.capProfiles[_activeCap]!;

    for (final s in _redoStrokes) {
      s.invalidateCache();
    }
    _redoStrokes.clear();

    final stroke = _SprayStroke([
      _SprayDab(
        worldPosition: worldPos,
        color: _activeShade.color,
        cap: cap,
        width: _sprayWidth,
        flow: _flow,
        seed: _seedCounter++,
      ),
    ]);
    _currentStroke = stroke;
    _strokes.add(stroke);
    setState(() => _isSpraying = true);
    _recordTried(_activeShade);
    _startHoldTimer();
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    if (details.pointerCount >= 2) {
      _multiTouchGesture = true;
      _holdSprayTimer?.cancel();
      _isSpraying = false;
    }

    if (_isPanMode || _multiTouchGesture) {
      final prev = _lastFocalPoint;
      final newZoom = (_baseScaleZoom * details.scale).clamp(0.25, 3.0);
      if (prev != null) {
        final delta = details.localFocalPoint - prev;
        setState(() {
          _zoom = newZoom;
          _pan = Offset(
            _pan.dx - delta.dx / _zoom,
            _pan.dy - delta.dy / _zoom,
          );
          _lastFocalPoint = details.localFocalPoint;
        });
      }
      return;
    }

    final stroke = _currentStroke;
    if (!_touchPaintActive || !_isSpraying || stroke == null || stroke.dabs.isEmpty) {
      return;
    }

    final worldPos = _screenToWorld(details.localFocalPoint);
    _activeWorldPoint = worldPos;
    final lastWorld = stroke.dabs.last.worldPosition;
    final dist = (worldPos - lastWorld).distance;
    if (dist < 1.2) return;

    // Dense spray interpolation matching particle-system.ts `interpolateSpray`
    final cap = TryAndSpray.capProfiles[_activeCap]!;
    final stepRatio = _activeCap == SprayCapType.calligraphy ? 0.04 : 0.06;
    final maxStep = _activeCap == SprayCapType.calligraphy ? 2.2 : 3.5;
    final stepSize = (_sprayWidth * stepRatio).clamp(1.0, maxStep);
    final steps = (dist / stepSize).floor().clamp(1, 140);

    setState(() {
      for (int i = 1; i <= steps; i++) {
        final t = i / steps;
        stroke.dabs.add(
          _SprayDab(
            worldPosition: Offset.lerp(lastWorld, worldPos, t)!,
            color: _activeShade.color,
            cap: cap,
            width: _sprayWidth,
            flow: _flow,
            seed: _seedCounter++,
          ),
        );
      }
    });
  }

  void _handleScaleEnd(ScaleEndDetails details) {
    _holdSprayTimer?.cancel();
    _lastFocalPoint = null;
    _activeWorldPoint = null;
    _multiTouchGesture = false;
    _currentStroke?.ensureBaked();
    _currentStroke = null;
    if (_isSpraying) {
      setState(() => _isSpraying = false);
    }
  }

  void _openShadesSheet() {
    var query = '';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0A0A0A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: Color(0x26FFFFFF)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (_, setSheetState) {
            final filtered = _catalog.where((s) {
              if (query.trim().isEmpty) return true;
              final q = query.toLowerCase();
              return s.name.toLowerCase().contains(q) ||
                  s.code.toLowerCase().contains(q);
            }).toList();

            final crossAxisCount =
                MediaQuery.sizeOf(sheetCtx).width > 540 ? 5 : 3;

            return SafeArea(
              top: false,
              child: SizedBox(
                height: MediaQuery.sizeOf(sheetCtx).height * 0.72,
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(top: 12, bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 8, 10),
                      child: Row(
                        children: [
                          Text(
                            'Banna Spray Shades',
                            style: GoogleFonts.bricolageGrotesque(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(
                              LucideIcons.x,
                              size: 18,
                              color: Color(0xFFA3A3A3),
                            ),
                            onPressed: () => Navigator.pop(sheetCtx),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        height: 38,
                        decoration: BoxDecoration(
                          color: const Color(0xFF171717),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.12),
                          ),
                        ),
                        child: TextField(
                          onChanged: (val) => setSheetState(() => query = val),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Search shade name or code...',
                            hintStyle: TextStyle(
                              color: Color(0xFF737373),
                              fontSize: 12,
                            ),
                            prefixIcon: Icon(
                              LucideIcons.search,
                              size: 15,
                              color: Color(0xFF737373),
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.94,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (_, idx) {
                          final shade = filtered[idx];
                          final selected = shade.id == _activeShade.id;
                          return InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              _selectShade(shade);
                              Navigator.pop(sheetCtx);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF141416),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primary
                                      : Colors.white.withValues(alpha: 0.10),
                                  width: selected ? 1.8 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Container(
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: shade.color,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.18),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    shade.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    shade.code,
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      color: Color(0xFFA3A3A3),
                                    ),
                                  ),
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
            );
          },
        );
      },
    );
  }

  void _openSurfaceSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0A0A0A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: Color(0x26FFFFFF)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Text(
                  'Select Wall / Surface',
                  style: GoogleFonts.bricolageGrotesque(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _surfaces.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final surf = _surfaces[idx];
                      final isSelected = surf.slug == _activeSurface.slug;
                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          setState(() => _activeSurface = surf);
                          Navigator.pop(sheetCtx);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary.withValues(alpha: 0.14)
                                : const Color(0xFF141416),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : Colors.white.withValues(alpha: 0.10),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: surf.bgColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.35),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      surf.name,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      surf.category,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFFA3A3A3),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  LucideIcons.check,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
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
        );
      },
    );
  }

  void _openBagDrawer() {
    final palette = _activePalette.isNotEmpty ? _activePalette : [_activeShade];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0A0A0A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: Color(0x26FFFFFF)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Text(
                  'Tried Palette (${palette.length})',
                  style: GoogleFonts.bricolageGrotesque(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: palette.length,
                    itemBuilder: (_, idx) {
                      final shade = palette[idx];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141416),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.10),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: shade.color,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    shade.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    '${shade.code} • ₹${shade.price.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFFA3A3A3),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              onPressed: () {
                                Navigator.pop(sheetCtx);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ProductDetailScreen(
                                      product: Product(
                                        id: shade.id,
                                        title: shade.name,
                                        slug: shade.slug,
                                        price: shade.price,
                                        accentHex: shade.hex,
                                        category: shade.category,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              child: const Text(
                                'VIEW',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openLandscapeStudio() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _LandscapeStudioHost(
          apiClient: widget.apiClient,
          initialShade: _activeShade,
          onShadeTried: widget.onShadeTried,
          onPaletteChanged: widget.onPaletteChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quickSwatches = _catalog.take(7).toList();
    final roundedX = _pan.dx.round();
    final roundedY = _pan.dy.round();
    final zoomPct = (_zoom * 100).round();
    final isMovedOrZoomed = roundedX != 0 || roundedY != 0 || zoomPct != 100;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Pro Landscape workspace when in fullscreen OR wide landscape container
        final isLandscapePro =
            !widget.bounded || constraints.maxWidth >= 520;

        return Stack(
          fit: StackFit.expand,
          children: [
            // 1. Full-Bleed Drawing Canvas
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onScaleStart: _handleScaleStart,
              onScaleUpdate: _handleScaleUpdate,
              onScaleEnd: _handleScaleEnd,
              child: ClipRect(
                child: CustomPaint(
                  painter: _SprayLabCanvasPainter(
                    surface: _activeSurface,
                    strokes: _strokes,
                    pan: _pan,
                    zoom: _zoom,
                  ),
                  size: Size.infinite,
                ),
              ),
            ),

            // 2. Top Translucent Floating Drawing-App HUD Bar
            Positioned(
              top: 10,
              left: isLandscapePro ? 68 : 10,
              right: 10,
              child: Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!widget.bounded) ...[
                            _GlassCircleButton(
                              icon: LucideIcons.arrowLeft,
                              tooltip: 'Exit Studio',
                              onTap: () => Navigator.pop(context),
                            ),
                            const SizedBox(width: 8),
                          ],

                          // Wall / Surface pill
                          _GlassPillButton(
                            onTap: _openSurfaceSheet,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 11,
                                  height: 11,
                                  decoration: BoxDecoration(
                                    color: _activeSurface.bgColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.45),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _activeSurface.name.split(' ').first,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                const Icon(
                                  LucideIcons.chevronDown,
                                  size: 12,
                                  color: Colors.white70,
                                ),
                              ],
                            ),
                          ),

                          if (isMovedOrZoomed) ...[
                            const SizedBox(width: 6),
                            _GlassPillButton(
                              onTap: () => setState(() {
                                _pan = Offset.zero;
                                _zoom = 1.0;
                              }),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    LucideIcons.locateFixed,
                                    size: 12,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '$zoomPct%',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          if (isLandscapePro) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xCC0D0D10),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.14),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (final s in quickSwatches)
                                    GestureDetector(
                                      onTap: () => _selectShade(s),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 160),
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 3,
                                        ),
                                        width: s.id == _activeShade.id ? 20 : 16,
                                        height:
                                            s.id == _activeShade.id ? 20 : 16,
                                        decoration: BoxDecoration(
                                          color: s.color,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: s.id == _activeShade.id
                                                ? Colors.white
                                                : Colors.white
                                                    .withValues(alpha: 0.25),
                                            width: s.id == _activeShade.id
                                                ? 2
                                                : 1,
                                          ),
                                        ),
                                      ),
                                    ),
                                  const SizedBox(width: 4),
                                  GestureDetector(
                                    onTap: _openShadesSheet,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            Colors.white.withValues(alpha: 0.10),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: const Text(
                                        'All',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),

                  // Compact Undo / Redo / Clear when not using left rail
                  if (!isLandscapePro) ...[
                    _GlassCircleButton(
                      icon: LucideIcons.undo2,
                      enabled: _strokes.isNotEmpty,
                      onTap: _undo,
                    ),
                    const SizedBox(width: 5),
                    _GlassCircleButton(
                      icon: LucideIcons.redo2,
                      enabled: _redoStrokes.isNotEmpty,
                      onTap: _redo,
                    ),
                    const SizedBox(width: 5),
                  ],

                  _GlassCircleButton(
                    icon: LucideIcons.trash2,
                    iconColor: _strokes.isNotEmpty
                        ? const Color(0xFFF87171)
                        : Colors.white38,
                    enabled: _strokes.isNotEmpty,
                    tooltip: 'Clear Canvas',
                    onTap: _clearCanvas,
                  ),
                  const SizedBox(width: 6),

                  // Bag CTA button
                  GestureDetector(
                    onTap: _openBagDrawer,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.4),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: const Icon(
                            LucideIcons.shoppingBag,
                            size: 15,
                            color: Colors.black,
                          ),
                        ),
                        if (_activePalette.isNotEmpty)
                          Positioned(
                            top: -3,
                            right: -3,
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4.5),
                              height: 15,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(999),
                                border:
                                    Border.all(color: Colors.white, width: 1),
                              ),
                              child: Text(
                                '${_activePalette.length}',
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  if (widget.bounded) ...[
                    const SizedBox(width: 6),
                    _GlassPillButton(
                      onTap: _openLandscapeStudio,
                      accent: true,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.maximize2,
                            size: 12,
                            color: Colors.white,
                          ),
                          if (constraints.maxWidth >= 360) ...[
                            const SizedBox(width: 5),
                            const Text(
                              'Landscape',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // 3. Compact Left Vertical Action Rail in Landscape Pro Mode (no sliders here)
            if (isLandscapePro)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  width: 48,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xD90B0B0E),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.45),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Glowing Active Color Orb
                      GestureDetector(
                        onTap: _openShadesSheet,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: _activeShade.color,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: _activeShade.color.withValues(alpha: 0.5),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Pan / Undo / Redo Stack
                      _RailIconBtn(
                        icon: _isPanMode
                            ? LucideIcons.paintbrush
                            : LucideIcons.hand,
                        active: _isPanMode,
                        onTap: () => setState(() {
                          _isPanMode = !_isPanMode;
                          if (_isPanMode) _touchPaintActive = true;
                        }),
                      ),
                      const SizedBox(height: 6),
                      _RailIconBtn(
                        icon: LucideIcons.undo2,
                        enabled: _strokes.isNotEmpty,
                        onTap: _undo,
                      ),
                      const SizedBox(height: 6),
                      _RailIconBtn(
                        icon: LucideIcons.redo2,
                        enabled: _redoStrokes.isNotEmpty,
                        onTap: _redo,
                      ),
                    ],
                  ),
                ),
              ),

            // 4. First-Time Walkthrough / Landscape Launch Overlay (Bounded Embedded)
            if (widget.bounded && _showWalkthrough)
              Positioned(
                top: 52,
                left: 16,
                right: 16,
                bottom: 14,
                child: Center(
                  child: SingleChildScrollView(
                    child: Container(
                      width: 286,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xEB0A0A0A),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.65),
                            blurRadius: 24,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Quick Spray Lab Guide',
                                style: GoogleFonts.bricolageGrotesque(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const Spacer(),
                              InkWell(
                                onTap: () =>
                                    setState(() => _showWalkthrough = false),
                                child: const Icon(
                                  LucideIcons.x,
                                  size: 15,
                                  color: Color(0xFFA3A3A3),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const _GuideLine(
                            icon: LucideIcons.palette,
                            boldPrefix: 'Pick a shade: ',
                            text: 'Tap Shades (bottom-left) to test any colour.',
                          ),
                          const SizedBox(height: 7),
                          const _GuideLine(
                            icon: LucideIcons.paintbrush,
                            boldPrefix: 'Spray & pinch: ',
                            text: 'Drag with 1 finger to spray, 2 fingers to zoom/pan.',
                          ),
                          const SizedBox(height: 7),
                          const _GuideLine(
                            icon: LucideIcons.maximize2,
                            boldPrefix: 'Landscape Pro: ',
                            text: 'Expand into widescreen studio mode anytime.',
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () {
                                setState(() {
                                  _showWalkthrough = false;
                                  _touchPaintActive = true;
                                });
                              },
                              child: const Text(
                                'Tap to Start Spraying',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // 5. Embedded Touch Scroll Safety Pill (Portrait Bounded)
            if (widget.bounded && !_showWalkthrough)
              Positioned(
                top: 52,
                right: 10,
                child: !_touchPaintActive
                    ? _GlassPillButton(
                        accent: true,
                        onTap: () => setState(() => _touchPaintActive = true),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.paintbrush,
                              size: 12,
                              color: Colors.white,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Tap to Spray',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      )
                    : _GlassPillButton(
                        onTap: () => setState(() {
                          _touchPaintActive = false;
                          _isPanMode = false;
                        }),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.moveVertical,
                              size: 12,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Scroll Page',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),

            // 6. Bottom Floating Nozzle Caps & Controls Dock
            if (!(widget.bounded && _showWalkthrough))
              Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: isLandscapePro ? 6 : 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xDE0B0B0E),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      blurRadius: 16,
                    ),
                  ],
                ),
                child: isLandscapePro
                    ? SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // 1. Cap nozzles
                            for (final cap
                                in TryAndSpray.capProfiles.values) ...[
                              _CapChip(
                                cap: cap,
                                selected: cap.type == _activeCap,
                                onTap: () {
                                  setState(() {
                                    _activeCap = cap.type;
                                    _sprayWidth = _sprayWidth.clamp(
                                      cap.minWidth,
                                      cap.maxWidth,
                                    );
                                  });
                                },
                              ),
                              const SizedBox(width: 6),
                            ],

                            Container(
                              width: 1,
                              height: 22,
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              color: Colors.white.withValues(alpha: 0.14),
                            ),

                            // 2. Size slider right after spray types
                            const Text(
                              'SIZE',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                                color: Colors.white60,
                              ),
                            ),
                            SizedBox(
                              width: 104,
                              child: SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  trackHeight: 3,
                                  thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 6,
                                  ),
                                  overlayShape: const RoundSliderOverlayShape(
                                    overlayRadius: 11,
                                  ),
                                ),
                                child: Slider(
                                  min: 5,
                                  max: 140,
                                  value: _sprayWidth.clamp(5, 140),
                                  activeColor: AppColors.primary,
                                  inactiveColor:
                                      Colors.white.withValues(alpha: 0.18),
                                  onChanged: (v) =>
                                      setState(() => _sprayWidth = v),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 32,
                              child: Text(
                                '${_sprayWidth.round()}px',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white70,
                                ),
                              ),
                            ),

                            Container(
                              width: 1,
                              height: 22,
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              color: Colors.white.withValues(alpha: 0.14),
                            ),

                            // 3. Flow slider right after Size
                            const Text(
                              'FLOW',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                                color: Colors.white60,
                              ),
                            ),
                            SizedBox(
                              width: 96,
                              child: SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  trackHeight: 3,
                                  thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 6,
                                  ),
                                  overlayShape: const RoundSliderOverlayShape(
                                    overlayRadius: 11,
                                  ),
                                ),
                                child: Slider(
                                  min: 0.15,
                                  max: 1.0,
                                  value: _flow.clamp(0.15, 1.0),
                                  activeColor: Colors.white,
                                  inactiveColor:
                                      Colors.white.withValues(alpha: 0.18),
                                  onChanged: (v) => setState(() => _flow = v),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 32,
                              child: Text(
                                '${(_flow * 100).round()}%',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // 4. Live Shade Readout
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: _activeShade.color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _isSpraying
                                        ? 'SPRAYING'
                                        : _activeShade.name,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: _isSpraying
                                          ? AppColors.primary
                                          : Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: 28,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: TryAndSpray.capProfiles.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 6),
                              itemBuilder: (_, idx) {
                                final cap = TryAndSpray.capProfiles.values
                                    .elementAt(idx);
                                return _CapChip(
                                  cap: cap,
                                  selected: cap.type == _activeCap,
                                  onTap: () {
                                    setState(() {
                                      _activeCap = cap.type;
                                      _sprayWidth = _sprayWidth.clamp(
                                        cap.minWidth,
                                        cap.maxWidth,
                                      );
                                    });
                                  },
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              InkWell(
                                onTap: _openShadesSheet,
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.07),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.14),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 11,
                                        height: 11,
                                        decoration: BoxDecoration(
                                          color: _activeShade.color,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.5),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      ConstrainedBox(
                                        constraints:
                                            const BoxConstraints(maxWidth: 70),
                                        child: Text(
                                          _activeShade.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    trackHeight: 3,
                                    thumbShape: const RoundSliderThumbShape(
                                      enabledThumbRadius: 6,
                                    ),
                                    overlayShape: const RoundSliderOverlayShape(
                                      overlayRadius: 11,
                                    ),
                                  ),
                                  child: Slider(
                                    min: 5,
                                    max: 140,
                                    value: _sprayWidth.clamp(5, 140),
                                    activeColor: AppColors.primary,
                                    inactiveColor:
                                        Colors.white.withValues(alpha: 0.2),
                                    onChanged: (val) =>
                                        setState(() => _sprayWidth = val),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 34,
                                child: Text(
                                  '${_sprayWidth.round()}px',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Hosts fullscreen Spray Lab in true Landscape orientation (using both native
/// orientation preference and a `RotatedBox` fallback when rendered in a portrait
/// window such as a mobile browser simulator).
class _LandscapeStudioHost extends StatefulWidget {
  final ApiClient? apiClient;
  final SprayLabShade initialShade;
  final ValueChanged<SprayLabShade>? onShadeTried;
  final ValueChanged<List<SprayLabShade>>? onPaletteChanged;

  const _LandscapeStudioHost({
    required this.apiClient,
    required this.initialShade,
    this.onShadeTried,
    this.onPaletteChanged,
  });

  @override
  State<_LandscapeStudioHost> createState() => _LandscapeStudioHostState();
}

class _LandscapeStudioHostState extends State<_LandscapeStudioHost> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isAlreadyLandscape = size.width >= size.height;

    final studio = TryAndSpray(
      apiClient: widget.apiClient,
      bounded: false,
      initialShade: widget.initialShade,
      onShadeTried: widget.onShadeTried,
      onPaletteChanged: widget.onPaletteChanged,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF020202),
      body: SafeArea(
        child: isAlreadyLandscape
            ? studio
            : RotatedBox(quarterTurns: 1, child: studio),
      ),
    );
  }
}

class _CapChip extends StatelessWidget {
  final SprayCapProfile cap;
  final bool selected;
  final VoidCallback onTap;

  const _CapChip({
    required this.cap,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : Colors.white.withValues(alpha: 0.14),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(cap.icon, size: 12, color: Colors.white),
            const SizedBox(width: 5),
            Text(
              cap.shortLabel,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassCircleButton extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final bool enabled;
  final String? tooltip;
  final VoidCallback onTap;

  const _GlassCircleButton({
    required this.icon,
    this.iconColor,
    this.enabled = true,
    this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final btn = InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: const Color(0xD90B0B0E),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
        ),
        child: Icon(
          icon,
          size: 15,
          color: iconColor ??
              (enabled ? Colors.white : Colors.white.withValues(alpha: 0.32)),
        ),
      ),
    );
    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: btn);
    }
    return btn;
  }
}

class _GlassPillButton extends StatelessWidget {
  final Widget child;
  final bool accent;
  final VoidCallback onTap;

  const _GlassPillButton({
    required this.child,
    this.accent = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: accent ? AppColors.primary : const Color(0xD90B0B0E),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: accent
                ? AppColors.primary
                : Colors.white.withValues(alpha: 0.16),
          ),
        ),
        child: child,
      ),
    );
  }
}

class _RailIconBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final bool active;
  final VoidCallback onTap;

  const _RailIconBtn({
    required this.icon,
    this.enabled = true,
    this.active = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 32,
        height: 30,
        decoration: BoxDecoration(
          color: active
              ? AppColors.primary
              : Colors.white.withValues(alpha: enabled ? 0.08 : 0.03),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 15,
          color: enabled ? Colors.white : Colors.white.withValues(alpha: 0.30),
        ),
      ),
    );
  }
}

class _GuideLine extends StatelessWidget {
  final IconData icon;
  final String boldPrefix;
  final String text;

  const _GuideLine({
    required this.icon,
    required this.boldPrefix,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 12, color: AppColors.primary),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.35,
                color: Color(0xCCFFFFFF),
              ),
              children: [
                TextSpan(
                  text: boldPrefix,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                TextSpan(text: text),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Mirrors `sprayBurst` from `banna-sprays/lib/spray-engine/particle-system.ts`.
void _paintWebsiteAerosolBurst(Canvas canvas, _SprayDab dab) {
  final flowFactor = dab.flow.clamp(0.0, 1.0);
  if (flowFactor <= 0.0) return;

  // Match default useSprayLab params: distance = 2, pressure = 0.8, opacity = 0.9
  const double distScale = 0.7 + 2 * 0.2; // 1.1
  const double pressure = 0.8;
  const double opacity = 0.9;

  final cap = dab.cap;
  final effectiveRadius = math.max(3.0, (dab.width / 2) * distScale * pressure);
  final particleCount =
      (effectiveRadius * 4.5 * cap.particleDensity * flowFactor).floor();
  if (particleCount <= 0) return;

  final densityScale = cap.particleDensity.clamp(0.5, 1.15);
  final isCalligraphy =
      cap.type == SprayCapType.calligraphy || cap.aspectRatio != 1.0;

  const double chiselAngle = -0.663; // -38 deg
  final double scaleMajor = isCalligraphy ? math.sqrt(cap.aspectRatio) : 1.0;
  final double scaleMinor = isCalligraphy ? 1.0 / scaleMajor : 1.0;

  // 1. Smooth core aerosol paint coat + feathered overspray mist
  if (flowFactor > 0.02) {
    canvas.save();
    canvas.translate(dab.worldPosition.dx, dab.worldPosition.dy);
    if (isCalligraphy) {
      canvas.rotate(chiselAngle);
      canvas.scale(scaleMajor, scaleMinor);
    }

    final mistRadius = effectiveRadius *
        (isCalligraphy
            ? 1.0 + cap.oversprayHalo * 0.35
            : 1.05 + cap.oversprayHalo * 0.55);
    final innerFrac =
        ((effectiveRadius * (isCalligraphy ? 0.12 : 0.08)) / mistRadius)
            .clamp(0.0, 0.3);

    final coreAlpha = math.min(
      isCalligraphy ? 0.5 : 0.42,
      opacity *
          (isCalligraphy ? 0.44 : 0.36) *
          densityScale *
          flowFactor *
          pressure,
    );

    final corePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          dab.color.withValues(alpha: coreAlpha),
          dab.color.withValues(alpha: coreAlpha),
          dab.color
              .withValues(alpha: coreAlpha * (isCalligraphy ? 0.72 : 0.62)),
          dab.color.withValues(alpha: coreAlpha * (isCalligraphy ? 0.16 : 0.2)),
          dab.color.withValues(alpha: 0.0),
        ],
        stops: [
          0.0,
          innerFrac,
          isCalligraphy ? 0.52 : 0.45,
          0.8,
          1.0,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: mistRadius));
    canvas.drawCircle(Offset.zero, mistRadius, corePaint);
    canvas.restore();
  }

  // 2. Fine round atomized overspray particles with Box-Muller Gaussian falloff
  final cosA = isCalligraphy ? math.cos(chiselAngle) : 1.0;
  final sinA = isCalligraphy ? math.sin(chiselAngle) : 0.0;
  final fineCount =
      (effectiveRadius * 2.8 * cap.particleDensity * flowFactor)
          .floor()
          .clamp(1, 90);
  final rng = math.Random(dab.seed);

  for (int i = 0; i < fineCount; i++) {
    final u1 = math.max(0.0001, rng.nextDouble());
    final u2 = rng.nextDouble();
    final normRad =
        math.sqrt(-2.0 * math.log(u1)) * math.cos(2.0 * math.pi * u2);

    final angle = rng.nextDouble() * math.pi * 2;
    final radialDistance =
        math.min(1.7, (normRad * 0.45 * cap.gaussianFalloff).abs()) *
            effectiveRadius;

    final localX = math.cos(angle) * radialDistance * scaleMajor;
    final localY = math.sin(angle) * radialDistance * scaleMinor;

    final worldX = isCalligraphy ? localX * cosA - localY * sinA : localX;
    final worldY = isCalligraphy ? localX * sinA + localY * cosA : localY;

    final distRatio = radialDistance / (effectiveRadius > 0 ? effectiveRadius : 1.0);
    final particleSize = math.max(
      0.35,
      (0.85 - distRatio * 0.28) * (0.45 + rng.nextDouble() * 0.65),
    );

    final baseAlpha = (1.0 - distRatio * 0.65) *
        opacity *
        (0.04 + rng.nextDouble() * 0.09) *
        pressure;
    final pAlpha = math.max(0.01, baseAlpha * math.min(1.0, flowFactor * 1.1));

    canvas.drawCircle(
      Offset(dab.worldPosition.dx + worldX, dab.worldPosition.dy + worldY),
      particleSize,
      Paint()..color = dab.color.withValues(alpha: pAlpha),
    );
  }
}

class _SprayLabCanvasPainter extends CustomPainter {
  final SpraySurfaceOption surface;
  final List<_SprayStroke> strokes;
  final Offset pan;
  final double zoom;

  const _SprayLabCanvasPainter({
    required this.surface,
    required this.strokes,
    required this.pan,
    required this.zoom,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = surface.bgColor,
    );

    canvas.save();
    canvas.scale(zoom, zoom);
    canvas.translate(-pan.dx, -pan.dy);
    _paintSurfaceTexture(canvas, size);

    for (final stroke in strokes) {
      if (stroke.cachedPicture != null) {
        canvas.drawPicture(stroke.cachedPicture!);
      } else {
        for (final dab in stroke.dabs) {
          _paintWebsiteAerosolBurst(canvas, dab);
        }
      }
    }
    canvas.restore();

    // Directional ambient studio lighting overlay
    final lightGrad = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.12),
          Colors.transparent,
          Colors.black.withValues(alpha: 0.20),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, lightGrad);
  }

  void _paintSurfaceTexture(Canvas canvas, Size size) {
    final visibleLeft = pan.dx - 120;
    final visibleTop = pan.dy - 120;
    final visibleRight = pan.dx + size.width / zoom + 120;
    final visibleBottom = pan.dy + size.height / zoom + 120;
    final slug = surface.slug.toLowerCase();

    if (slug.contains('brick')) {
      const brickH = 40.0;
      const brickW = 90.0;
      final mortar = Paint()
        ..color = const Color(0xFF5C251C)
        ..strokeWidth = 3.0;
      final startRow = (visibleTop / brickH).floor();
      final endRow = (visibleBottom / brickH).ceil();
      for (int row = startRow; row <= endRow; row++) {
        final y = row * brickH;
        canvas.drawLine(
          Offset(visibleLeft, y),
          Offset(visibleRight, y),
          mortar,
        );
        final offsetX = (row % 2 == 0) ? 0.0 : brickW / 2;
        final startCol = ((visibleLeft - offsetX) / brickW).floor();
        final endCol = ((visibleRight - offsetX) / brickW).ceil();
        for (int col = startCol; col <= endCol; col++) {
          final x = col * brickW + offsetX;
          canvas.drawLine(Offset(x, y), Offset(x, y + brickH), mortar);
        }
      }
    } else if (slug.contains('garage')) {
      const ridgeH = 50.0;
      final startBand = (visibleTop / ridgeH).floor();
      final endBand = (visibleBottom / ridgeH).ceil();
      for (int i = startBand; i <= endBand; i++) {
        final y = i * ridgeH;
        final rect =
            Rect.fromLTWH(visibleLeft, y, visibleRight - visibleLeft, ridgeH);
        final grad = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: 0.08),
              Colors.black.withValues(alpha: 0.20),
              Colors.white.withValues(alpha: 0.05),
            ],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(rect);
        canvas.drawRect(rect, grad);
      }
    } else if (slug.contains('wood')) {
      final grainPaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      final startLine = (visibleTop / 24).floor();
      final endLine = (visibleBottom / 24).ceil();
      for (int i = startLine; i <= endLine; i++) {
        final y = i * 24.0;
        final path = Path()..moveTo(visibleLeft, y);
        final w = visibleRight - visibleLeft;
        path.cubicTo(
          visibleLeft + w * 0.3,
          y - 14,
          visibleLeft + w * 0.7,
          y + 14,
          visibleRight,
          y,
        );
        canvas.drawPath(path, grainPaint);
      }
    } else if (slug.contains('concrete')) {
      final speckle = Paint()..color = Colors.black.withValues(alpha: 0.14);
      final rng = math.Random(42);
      final w = visibleRight - visibleLeft;
      final h = visibleBottom - visibleTop;
      for (int i = 0; i < 180; i++) {
        canvas.drawCircle(
          Offset(
            visibleLeft + rng.nextDouble() * w,
            visibleTop + rng.nextDouble() * h,
          ),
          rng.nextDouble() * 1.4 + 0.5,
          speckle,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SprayLabCanvasPainter oldDelegate) {
    return oldDelegate.surface.slug != surface.slug ||
        oldDelegate.pan != pan ||
        oldDelegate.zoom != zoom ||
        oldDelegate.strokes != strokes ||
        strokes.isNotEmpty;
  }
}
