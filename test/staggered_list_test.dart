import 'package:flutter/widgets.dart';
import 'package:flutter_staggered_list/staggered_list.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) =>
    Directionality(textDirection: TextDirection.ltr, child: child);

Widget _list(StaggeredListController controller) => _host(
      StaggeredList(
        controller: controller,
        itemCount: 3,
        itemBuilder: (BuildContext context, int index) => Text('row $index'),
      ),
    );

void main() {
  testWidgets('rows start hidden and settle at full opacity', (tester) async {
    await tester.pumpWidget(_list(StaggeredListController()));

    final first = tester.widget<FadeTransition>(
      find.byType(FadeTransition).first,
    );
    expect(first.opacity.value, 0);

    await tester.pumpAndSettle();
    for (final element in find.byType(FadeTransition).evaluate()) {
      expect((element.widget as FadeTransition).opacity.value, 1);
    }
    expect(find.text('row 2'), findsOneWidget);
  });

  testWidgets('controller replays a finished entrance', (tester) async {
    final controller = StaggeredListController();
    await tester.pumpWidget(_list(controller));
    await tester.pumpAndSettle();

    controller.replay();
    await tester.pump(const Duration(milliseconds: 16));

    final first = tester.widget<FadeTransition>(
      find.byType(FadeTransition).first,
    );
    expect(first.opacity.value, lessThan(0.2));

    await tester.pumpAndSettle();
    expect(controller.isAttached, isTrue);
  });

  testWidgets('reduced motion renders rows without transitions', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _list(StaggeredListController()),
      ),
    );

    expect(find.byType(FadeTransition), findsNothing);
    expect(find.text('row 0'), findsOneWidget);
  });
}
