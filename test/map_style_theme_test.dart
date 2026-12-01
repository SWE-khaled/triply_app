import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:triply/core/theme/app_colors.dart';
import 'package:triply/features/tourist/map/view/map_view.dart';
import 'package:triply/features/tourist/map/widget/map_place_marker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('map style follows the app brightness', () {
    expect(
      mapStyleUrlForBrightness(Brightness.light),
      'https://tiles.openfreemap.org/styles/liberty',
    );
    expect(
      mapStyleUrlForBrightness(Brightness.dark),
      'asset://assets/maps/triply_dark_style.json',
    );
  });

  test('custom dark map palette differentiates map features', () async {
    final style =
        jsonDecode(
              await rootBundle.loadString('assets/maps/triply_dark_style.json'),
            )
            as Map<String, dynamic>;
    final layers = (style['layers'] as List).cast<Map<String, dynamic>>();

    Object? colorFor(String layerId, String property) {
      final layer = layers.singleWhere((layer) => layer['id'] == layerId);
      return (layer['paint'] as Map<String, dynamic>)[property];
    }

    expect(colorFor('background', 'background-color'), '#142B3F');
    expect(colorFor('water', 'fill-color'), '#0B3445');
    expect(colorFor('highway_minor', 'line-color'), '#334B61');
    expect(colorFor('place_city', 'text-color'), '#D9E5EE');
    expect(
      style['metadata']['triply:palette-attribution'],
      contains('OpenFreeMap Dark'),
    );
  });

  testWidgets('map marker uses coral in dark mode only', (tester) async {
    Future<void> pumpMarker(Brightness brightness) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: const Scaffold(body: MapPlaceMarker(onTap: _noop)),
        ),
      );
    }

    await pumpMarker(Brightness.dark);
    await tester.pumpAndSettle();
    expect(
      tester.widget<Icon>(find.byIcon(Icons.location_on)).color,
      const Color(0xFFFF6B6B),
    );

    await pumpMarker(Brightness.light);
    await tester.pumpAndSettle();
    expect(
      tester.widget<Icon>(find.byIcon(Icons.location_on)).color,
      AppColors.primaryTeal,
    );
  });
}

void _noop() {}
