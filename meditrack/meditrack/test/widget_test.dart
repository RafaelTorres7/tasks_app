import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meditrack/main.dart';

void main() {
  testWidgets('Teste da tela inicial do MediTrack', (WidgetTester tester) async {
    // Construa nosso aplicativo e acione um frame
    await tester.pumpWidget(const MediTrackApp());

    // Verifique se o título do aplicativo está presente
    expect(find.text('MediTrack - Seus Remédios'), findsOneWidget);

    // Verifique se a mensagem de lista vazia está presente inicialmente
    expect(find.text('Nenhum medicamento cadastrado.'), findsOneWidget);
    expect(find.text('Clique no + para adicionar.'), findsOneWidget);

    // Verifique se o botão de adicionar está presente
    expect(find.byIcon(Icons.add), findsOneWidget);
  });

  testWidgets('Teste de adição de medicamento', (WidgetTester tester) async {
    await tester.pumpWidget(const MediTrackApp());

    // Toque no botão de adicionar
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    // Verifique se a tela de adição foi aberta
    expect(find.text('Adicionar Medicamento'), findsOneWidget);

    // Preencha o formulário
    await tester.enterText(find.byType(TextFormField).at(0), 'Paracetamol');
    await tester.enterText(find.byType(TextFormField).at(1), '500mg');
    
    // Toque no campo de horário para abrir o seletor
    await tester.tap(find.text('Horário'));
    await tester.pumpAndSettle();
    
    // Selecione um horário (opcional - pode variar dependendo do emulador)
    // await tester.tap(find.text('OK'));
    // await tester.pumpAndSettle();

    // Selecione uma frequência
    await tester.tap(find.text('Diariamente'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Semanalmente').last);
    await tester.pumpAndSettle();

    // Toque no botão de salvar
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    // Verifique se o medicamento foi adicionado à lista
    expect(find.text('Paracetamol'), findsOneWidget);
    expect(find.text('500mg'), findsOneWidget);
    expect(find.text('Semanalmente'), findsOneWidget);
  });
}