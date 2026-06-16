import 'dart:typed_data';

import 'package:artesanias_andinas/features/products/domain/entities/product_entity.dart';
import 'package:artesanias_andinas/features/camera/domain/entities/captured_photo_entity.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/entities/chat_message_entity.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/entities/craft_analysis_entity.dart';

// Productos de ejemplo
final tProduct1 = ProductEntity(
  id: 1,
  name: 'Chuspa Inca',
  description: 'Bolsa ceremonial tejida',
  price: 45.0,
  category: ProductCategory.textiles,
  imageUrl: 'https://example.com/chuspa.jpg',
  stock: 10,
  artisan: 'María Quispe',
  origin: 'Cusco',
);

final tProduct2 = ProductEntity(
  id: 2,
  name: 'Mate Burilado',
  description: 'Arte en calabaza',
  price: 30.0,
  category: ProductCategory.ceramica,
  imageUrl: '',
  stock: 5,
  artisan: 'Juan Ccori',
  origin: 'Huancayo',
);

final tProducts = [tProduct1, tProduct2];

// Foto capturada (Lab 18)
final tPhoto = CapturedPhotoEntity(
  localPath: '/tmp/artesania_test.jpg',
  fileSizeBytes: 512 * 1024,
  capturedAt: DateTime(2026, 6, 1),
  source: PhotoSource.camera,
);

// Mensajes de chat (Lab 19)
final tUserMessage = ChatMessageEntity(
  id: 'msg-001',
  text: '¿Qué es una chuspa?',
  role: MessageRole.user,
  timestamp: DateTime(2026, 6, 1),
);

final tModelMessage = ChatMessageEntity(
  id: 'msg-002',
  text: 'La chuspa es una bolsa ceremonial andina...',
  role: MessageRole.model,
  timestamp: DateTime(2026, 6, 1),
);

// Análisis visual (Lab 20)
final tAnalysis = CraftAnalysisEntity(
  id: 'ana-001',
  imagePath: '/tmp/artesania.jpg',
  analysisText: 'Textil andino con técnica inca. Lana de alpaca.',
  mode: AnalysisMode.quick,
  analyzedAt: DateTime(2026, 6, 1),
);

// Bytes de imagen de prueba
final tImageBytes = Uint8List(100);