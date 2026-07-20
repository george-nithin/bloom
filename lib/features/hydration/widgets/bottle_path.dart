import 'package:flutter/material.dart';

class BottlePathProvider {
  static Path getPath(Size size) {
    // Defines a premium flat bottle shape with a small cap
    // Similar to a sleek, modern reusable water bottle
    final path = Path();
    
    final width = size.width;
    final height = size.height;
    final radius = width * 0.1;
    
    // Cap dimensions
    final capWidth = width * 0.35;
    final capHeight = height * 0.08;
    final capX = (width - capWidth) / 2;
    
    // Body starts after cap
    final bodyStartY = capHeight;
    
    // Draw Cap
    path.moveTo(capX + radius/2, 0);
    path.lineTo(capX + capWidth - radius/2, 0);
    path.arcToPoint(Offset(capX + capWidth, radius/2), radius: Radius.circular(radius/2));
    path.lineTo(capX + capWidth, bodyStartY);
    
    // Draw Right Shoulder
    path.lineTo(width - radius, bodyStartY);
    path.arcToPoint(Offset(width, bodyStartY + radius), radius: Radius.circular(radius));
    
    // Draw Right Side
    path.lineTo(width, height - radius);
    path.arcToPoint(Offset(width - radius, height), radius: Radius.circular(radius));
    
    // Draw Bottom
    path.lineTo(radius, height);
    path.arcToPoint(Offset(0, height - radius), radius: Radius.circular(radius));
    
    // Draw Left Side
    path.lineTo(0, bodyStartY + radius);
    path.arcToPoint(Offset(radius, bodyStartY), radius: Radius.circular(radius));
    
    // Draw Left Shoulder
    path.lineTo(capX, bodyStartY);
    path.lineTo(capX, radius/2);
    path.arcToPoint(Offset(capX + radius/2, 0), radius: Radius.circular(radius/2));
    
    path.close();
    return path;
  }
}
