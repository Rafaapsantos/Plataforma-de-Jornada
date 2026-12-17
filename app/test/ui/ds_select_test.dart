import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jornada/design_system/design_system.dart';

void main() {
  testWidgets('o campo de seleção abre as opções e devolve a escolhida', (
    tester,
  ) async {
    String? chosen;
    await tester.pumpWidget(
      MaterialApp(
        theme: DsTheme.build(Brightness.light),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return DsSelect<String>(
                label: 'O que ajustar?',
                hint: 'Selecione uma opção',
                value: chosen,
                items: const ['Entrada', 'Saída'],
                itemLabel: (item) => item,
                onChanged: (item) => setState(() => chosen = item),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Selecione uma opção'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saída').last);
    await tester.pumpAndSettle();

    expect(chosen, 'Saída');
    expect(find.text('Saída'), findsOneWidget);
  });
}
