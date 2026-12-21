import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moonfin/ui/screens/home/home_backdrop.dart';
import 'package:moonfin/ui/widgets/bounded_network_image.dart';
import 'package:moonfin/ui/widgets/baked_gradient.dart';
import 'package:moonfin_design/moonfin_design.dart';

void main() {
  testWidgets('full-screen Home backdrop decodes up to 1920px on 4K TVs', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(1920, 1080), devicePixelRatio: 2),
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: HomeBackdrop(
            url: 'https://example.com/backdrop.jpg',
            blurAmount: 0,
          ),
        ),
      ),
    );

    final image = tester.widget<BoundedNetworkImage>(
      find.byType(BoundedNetworkImage),
    );
    expect(image.maxWidth, 1920);
    expect(image.scale, 1.0);
  });

  testWidgets('blurred Home backdrops retain reduced decode scale', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(1920, 1080), devicePixelRatio: 2),
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: HomeBackdrop(
            url: 'https://example.com/backdrop.jpg',
            blurAmount: 12,
          ),
        ),
      ),
    );

    final image = tester.widget<BoundedNetworkImage>(
      find.byType(BoundedNetworkImage),
    );
    expect(image.scale, 0.3);
    expect(image.maxWidth, 1920);
  });

  testWidgets('Top fades the top half and covers the bottom half across the '
      'whole width', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 800,
            height: 600,
            child: HomeBackdrop.topLayout(const SizedBox.expand()),
          ),
        ),
      ),
    );

    final halves = find.descendant(
      of: find.byType(Column),
      matching: find.byType(Expanded),
    );
    expect(tester.getRect(halves.at(0)), const Rect.fromLTWH(0, 0, 800, 300));
    expect(tester.getRect(halves.at(1)), const Rect.fromLTWH(0, 300, 800, 300));
  });

  testWidgets("a see-through theme background still hides the picture's edge", (
    tester,
  ) async {
    addTearDown(() => ThemeRegistry.setActiveById(ThemeRegistry.moonfinId));
    ThemeRegistry.setActiveById(ThemeRegistry.glassId);
    expect(AppColorScheme.background.a, lessThan(1));

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: HomeBackdrop.topLayout(const SizedBox.expand()),
      ),
    );
    final fade = tester.widget<BakedGradient>(find.byType(BakedGradient));
    expect((fade.gradient as LinearGradient).colors.first.a, 1);
    final cover = tester.widget<ColoredBox>(find.byType(ColoredBox));
    expect(cover.color.a, 1);
  });
}
