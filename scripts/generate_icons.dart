import 'dart:io';
import 'package:image/image.dart' as img;

void main() async {
  print('🎨 Generating app icons...');
  
  // Read the source image
  final sourceFile = File('assets/icon/app_icon.png');
  if (!await sourceFile.exists()) {
    print('❌ Error: assets/icon/app_icon.png not found!');
    exit(1);
  }
  
  final sourceBytes = await sourceFile.readAsBytes();
  final sourceImage = img.decodeImage(sourceBytes);
  
  if (sourceImage == null) {
    print('❌ Error: Could not decode image!');
    exit(1);
  }
  
  print('✅ Source image loaded: ${sourceImage.width}x${sourceImage.height}');
  
  // Android icon sizes
  final androidSizes = {
    'mipmap-mdpi': 48,
    'mipmap-hdpi': 72,
    'mipmap-xhdpi': 96,
    'mipmap-xxhdpi': 144,
    'mipmap-xxxhdpi': 192,
  };
  
  // Generate Android icons
  for (final entry in androidSizes.entries) {
    final folder = entry.key;
    final size = entry.value;
    
    final resized = img.copyResize(sourceImage, width: size, height: size);
    final outputPath = 'android/app/src/main/res/$folder/ic_launcher.png';
    
    await File(outputPath).writeAsBytes(img.encodePng(resized));
    print('✅ Generated: $outputPath ($size x $size)');
  }
  
  print('🎉 All icons generated successfully!');
}

