import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';

import 'package:artesanias_andinas/features/products/presentation/controllers/product_controller.dart';
import 'package:artesanias_andinas/features/ai_chat/presentation/controllers/chat_controller.dart';
import 'package:artesanias_andinas/features/vision_analysis/presentation/controllers/vision_controller.dart';
import '../../helpers/mock_classes.dart';

ProviderContainer makeContainer({List<Override> overrides = const []}) {
  final container = ProviderContainer(overrides: overrides);
  addTearDown(container.dispose);
  return container;
}

void main() {
  late MockProductRepository mockProductRepo;
  late MockAiChatRepository mockChatRepo;

  setUpAll(() {
    registerFallbackValue(NoParams());
    registerFallbackValue(const SendMessageParams(message: ''));
  });

  setUp(() {
    mockProductRepo = MockProductRepository();
    mockChatRepo = MockAiChatRepository();
  });

  group('selectedCategoryProvider - StateProvider<String?>', () {
    test('G4-T1: valor inicial es null', () {
      final container = makeContainer();
      expect(container.read(selectedCategoryProvider), isNull);
    });

    test('G4-T2: actualiza correctamente a Textiles', () {
      final container = makeContainer();
      container.read(selectedCategoryProvider.notifier).state = 'Textiles';
      expect(container.read(selectedCategoryProvider), 'Textiles');
    });

    test('G4-T3: limpiar filtro asignando null', () {
      final container = makeContainer();
      container.read(selectedCategoryProvider.notifier).state = 'Cerámica';
      container.read(selectedCategoryProvider.notifier).state = null;
      expect(container.read(selectedCategoryProvider), isNull);
    });
  });

  group('chatProvider - ChatNotifier', () {
    test('G4-T4: estado inicial tiene lista vacía y no está cargando', () {
      final container = makeContainer(overrides: [
        aiChatRepositoryProvider.overrideWithValue(mockChatRepo),
      ]);
      final state = container.read(chatProvider);
      expect(state.messages, isEmpty);
      expect(state.isLoading, false);
    });

    test('G4-T5: sendMessage añade 2 mensajes (user + model)', () async {
      when(() => mockChatRepo.sendMessageStreaming(
        message: any(named: 'message'),
        productContext: any(named: 'productContext'),
      )).thenAnswer((_) => Stream.value(const Right('Respuesta')));
      final container = makeContainer(overrides: [
        aiChatRepositoryProvider.overrideWithValue(mockChatRepo),
      ]);
      await container.read(chatProvider.notifier).sendMessage(text: 'Pregunta');
      final state = container.read(chatProvider);
      expect(state.messages.length, 2);
      expect(state.messages.first.role, MessageRole.user);
      expect(state.messages.last.role, MessageRole.model);
    });

    test('G4-T6: error en streaming actualiza errorMessage', () async {
      when(() => mockChatRepo.sendMessageStreaming(
        message: any(named: 'message'),
        productContext: any(named: 'productContext'),
      )).thenAnswer((_) => Stream.value(const Left(AiChatFailure(message: 'Error de API'))));
      final container = makeContainer(overrides: [
        aiChatRepositoryProvider.overrideWithValue(mockChatRepo),
      ]);
      await container.read(chatProvider.notifier).sendMessage(text: 'test');
      final state = container.read(chatProvider);
      expect(state.error, isNotNull);
    });
  });

  group('visionProvider - VisionNotifier', () {
    test('G4-T7: estado inicial no está analizando y analysis es null', () {
      final container = makeContainer();
      final state = container.read(visionProvider);
      expect(state.isAnalyzing, isFalse);
      expect(state.analysis, isNull);
    });
  });
}