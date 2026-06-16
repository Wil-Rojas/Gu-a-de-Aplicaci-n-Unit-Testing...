import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';

import 'package:artesanias_andinas/core/errors/failures.dart';
import 'package:artesanias_andinas/features/products/domain/usecases/get_products_usecase.dart';
import 'package:artesanias_andinas/features/camera/domain/usecases/take_photo_usecase.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/usecases/send_message_usecase.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/usecases/analyze_image_usecase.dart';
import '../../helpers/test_helpers.dart';
import '../../helpers/mock_classes.dart';

void main() {
  setUpAll(() {
    registerFallbackValue(NoParams());
    registerFallbackValue(tImageBytes);
    registerFallbackValue(AnalysisMode.quick);
  });

  group('Use Cases - con Mocktail', () {
    late MockProductRepository mockProductRepo;
    late MockCameraRepository mockCameraRepo;
    late MockAiChatRepository mockChatRepo;
    late MockImageAnalysisRepository mockVisionRepo;

    setUp(() {
      mockProductRepo = MockProductRepository();
      mockCameraRepo = MockCameraRepository();
      mockChatRepo = MockAiChatRepository();
      mockVisionRepo = MockImageAnalysisRepository();
    });

    test('G3-T1: GetProductsUseCase retorna lista de productos en éxito', () async {
      when(() => mockProductRepo.getProducts()).thenAnswer((_) async => Right(tProducts));
      final useCase = GetProductsUseCase(repository: mockProductRepo);
      final result = await useCase(NoParams());
      expect(result, Right(tProducts));
      verify(() => mockProductRepo.getProducts()).called(1);
    });

    test('G3-T2: GetProductsUseCase retorna Failure cuando repositorio falla', () async {
      const failure = ServerFailure(message: 'Sin conexión');
      when(() => mockProductRepo.getProducts()).thenAnswer((_) async => const Left(failure));
      final useCase = GetProductsUseCase(repository: mockProductRepo);
      final result = await useCase(NoParams());
      expect(result.isLeft(), isTrue);
    });

    test('G3-T3: TakePhotoUseCase retorna CapturedPhotoEntity en éxito', () async {
      when(() => mockCameraRepo.takePhoto()).thenAnswer((_) async => Right(tPhoto));
      final useCase = TakePhotoUseCase(repository: mockCameraRepo);
      final result = await useCase(NoParams());
      expect(result, Right(tPhoto));
    });

    test('G3-T4: TakePhotoUseCase retorna CameraFailure si usuario cancela', () async {
      const failure = CameraFailure(message: 'cancelled');
      when(() => mockCameraRepo.takePhoto()).thenAnswer((_) async => const Left(failure));
      final useCase = TakePhotoUseCase(repository: mockCameraRepo);
      final result = await useCase(NoParams());
      expect(result.isLeft(), isTrue);
    });

    test('G3-T5: SendMessageStreamingUseCase emite 3 tokens correctamente', () async {
      final tokens = ['La chuspa ', 'es una bolsa ', 'ceremonial.'];
      when(() => mockChatRepo.sendMessageStreaming(
        message: any(named: 'message'),
        productContext: any(named: 'productContext'),
      )).thenAnswer((_) => Stream.fromIterable(tokens.map((t) => Right<Failure, String>(t))));
      final useCase = SendMessageStreamingUseCase(mockChatRepo);
      final result = useCase(const SendMessageParams(message: '¿Qué es una chuspa?'));
      final chunks = await result.toList();
      expect(chunks.length, 3);
      expect(chunks[0].getOrElse(() => ''), 'La chuspa ');
    });

    test('G3-T6: SendMessageStreamingUseCase emite Left en caso de error', () async {
      const failure = AiChatFailure(message: 'API error');
      when(() => mockChatRepo.sendMessageStreaming(
        message: any(named: 'message'),
        productContext: any(named: 'productContext'),
      )).thenAnswer((_) => Stream.value(const Left(failure)));
      final useCase = SendMessageStreamingUseCase(mockChatRepo);
      final result = useCase(const SendMessageParams(message: 'test'));
      final chunks = await result.toList();
      expect(chunks.first.isLeft(), isTrue);
    });

    test('G3-T7: AnalyzeImageUseCase emite tokens en modo quick', () async {
      when(() => mockVisionRepo.analyzeImage(
        imageBytes: any(named: 'imageBytes'),
        mode: any(named: 'mode'),
        productContext: any(named: 'productContext'),
      )).thenAnswer((_) => Stream.fromIterable([const Right('Textil '), const Right('andino.')]));
      final useCase = AnalyzeImageUseCase(mockVisionRepo);
      final result = useCase(AnalyzeImageParams(
        imageBytes: tImageBytes,
        mode: AnalysisMode.quick,
      ));
      final chunks = await result.toList();
      expect(chunks.length, 2);
    });

    test('G3-T8: AnalyzeImageUseCase emite Left cuando la imagen es inválida', () async {
      when(() => mockVisionRepo.analyzeImage(
        imageBytes: any(named: 'imageBytes'),
        mode: any(named: 'mode'),
        productContext: any(named: 'productContext'),
      )).thenAnswer((_) => Stream.value(const Left(VisionAnalysisFailure(message: 'Invalid image'))));
      final useCase = AnalyzeImageUseCase(mockVisionRepo);
      final result = useCase(AnalyzeImageParams(
        imageBytes: tImageBytes,
        mode: AnalysisMode.detailed,
      ));
      final chunks = await result.toList();
      expect(chunks.first.isLeft(), isTrue);
    });
  });
}