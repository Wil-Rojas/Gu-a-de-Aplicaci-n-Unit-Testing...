import 'package:flutter_test/flutter_test.dart';
import 'package:artesanias_andinas/features/products/domain/entities/product_entity.dart';
import 'package:artesanias_andinas/features/camera/domain/entities/captured_photo_entity.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/entities/chat_message_entity.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/entities/craft_analysis_entity.dart';
import '../../helpers/test_helpers.dart';

void main() {
  group('ProductEntity - reglas de negocio', () {
    test('G1-T1: precio válido es mayor que cero', () {
      expect(tProduct1.price > 0, isTrue);
    });

    test('G1-T2: producto con stock 0 debe identificarse como agotado', () {
      final outOfStock = ProductEntity(
        id: 1,
        name: 'Test',
        description: 'Test',
        price: 10.0,
        category: ProductCategory.textiles,
        imageUrl: '',
        stock: 0,
        artisan: 'Test',
        origin: 'Test',
      );
      expect(outOfStock.isInStock, isFalse);
    });

    test('G1-T3: producto sin imagen tiene imageUrl vacío', () {
      expect(tProduct2.imageUrl.isEmpty, isTrue);
    });
  });

  group('CapturedPhotoEntity - reglas de negocio', () {
    test('G2-T1: isWithinSizeLimit true para foto de 512 KB', () {
      expect(tPhoto.isWithinSizeLimit, isTrue);
    });

    test('G2-T2: isWithinSizeLimit false para foto de 6 MB', () {
      final bigPhoto = CapturedPhotoEntity(
        localPath: '/tmp/big.jpg',
        fileSizeBytes: 6 * 1024 * 1024,
        capturedAt: DateTime(2026, 6, 1),
        source: PhotoSource.camera,
      );
      expect(bigPhoto.isWithinSizeLimit, isFalse);
    });

    test('G2-T3: isFreshCapture false para foto de hace 15 minutos', () {
      final oldPhoto = CapturedPhotoEntity(
        localPath: '/tmp/old.jpg',
        fileSizeBytes: 1024,
        capturedAt: DateTime.now().subtract(const Duration(minutes: 15)),
        source: PhotoSource.gallery,
      );
      expect(oldPhoto.isFreshCapture, isFalse);
    });

    test('G2-T4: isFreshCapture true para foto recién tomada', () {
      final freshPhoto = CapturedPhotoEntity(
        localPath: '/tmp/fresh.jpg',
        fileSizeBytes: 1024,
        capturedAt: DateTime.now(),
        source: PhotoSource.camera,
      );
      expect(freshPhoto.isFreshCapture, isTrue);
    });
  });

  group('ChatMessageEntity - reglas de negocio', () {
    test('G3-T1: isFromModel true para mensajes del modelo', () {
      expect(tModelMessage.isFromModel, isTrue);
    });

    test('G3-T2: isNotEmpty false para texto vacío', () {
      final emptyMsg = ChatMessageEntity(
        id: 'e1',
        text: '   ',
        role: MessageRole.user,
        timestamp: DateTime.now(),
      );
      expect(emptyMsg.isNotEmpty, isFalse);
    });
  });

  group('CraftAnalysisEntity - reglas de negocio', () {
    test('G4-T1: isComplete true cuando tiene texto y no está streaming', () {
      expect(tAnalysis.isComplete, isTrue);
    });

    test('G4-T2: isComplete false durante streaming', () {
      final streaming = CraftAnalysisEntity(
        id: 's1',
        imagePath: '/tmp/a.jpg',
        analysisText: 'Textil...',
        mode: AnalysisMode.quick,
        analyzedAt: DateTime.now(),
        isStreaming: true,
      );
      expect(streaming.isComplete, isFalse);
    });

    test('G4-T3: hasImage false cuando imagePath está vacío', () {
      final noImage = CraftAnalysisEntity(
        id: 'n1',
        imagePath: '',
        analysisText: '',
        mode: AnalysisMode.quick,
        analyzedAt: DateTime.now(),
      );
      expect(noImage.hasImage, isFalse);
    });
  });
}