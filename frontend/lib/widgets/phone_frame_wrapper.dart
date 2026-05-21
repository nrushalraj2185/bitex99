import 'package:flutter/material.dart';

class PhoneFrameWrapper extends StatelessWidget {
  final Widget child;
  const PhoneFrameWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // body background is #ffffff
      body: LayoutBuilder(
        builder: (context, constraints) {
          const double targetWidth = 390;
          const double targetHeight = 844;

          // Scale down if viewport is smaller than target phone frame size
          double scale = 1.0;
          if (constraints.maxHeight < targetHeight) {
            scale = constraints.maxHeight / targetHeight;
          }
          if (constraints.maxWidth < targetWidth * scale) {
            scale = constraints.maxWidth / targetWidth;
          }

          // Cap scale at 1.0
          if (scale > 1.0) scale = 1.0;

          final double scaledWidth = targetWidth * scale;
          final double scaledHeight = targetHeight * scale;

          return Center(
            child: SizedBox(
              width: scaledWidth,
              height: scaledHeight,
              child: Transform.scale(
                scale: scale,
                alignment: Alignment.center,
                child: Container(
                  // .mobile-screen CSS: width: 390px; height: 844px; background: #ffffff;
                  // overflow: hidden; margin: 0 auto; border-radius: 0; box-shadow: none; border: none;
                  width: targetWidth,
                  height: targetHeight,
                  decoration: const BoxDecoration(
                    color: Colors.white, // background: #ffffff
                  ),
                  child: ClipRect(
                    child: MediaQuery(
                      data: const MediaQueryData(
                        size: Size(targetWidth, targetHeight),
                        padding: EdgeInsets.zero, // no status bar or system padding overlay
                        devicePixelRatio: 1.0,
                      ),
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
