import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pag/pag.dart';
import 'package:ttfluttersdk/common_widget/ai_cache_image.dart';
import 'package:ttfluttersdk/pages/home/controller/home_controller.dart';

class HomeTopBannerView extends StatelessWidget {
  const HomeTopBannerView({super.key, required this.controller});

  final HomeController controller;

  // 素材画布保持原比例；只调整可见高度，收掉底部留白，不压扁图片/PAG。
  static const double _designWidth = 390;
  static const double _artworkHeight = 400;
  static const double _visibleHeight = 336;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = constraints.maxWidth / _designWidth;
        final bannerHeight = _visibleHeight * scale;
        final artworkHeight = _artworkHeight * scale;

        return SizedBox(
          height: bannerHeight,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Obx(() {
                if (controller.bannerList.isEmpty) {
                  return Container(
                    color: Colors.grey[200],
                    child: const Center(child: CircularProgressIndicator()),
                  );
                }
                return CarouselSlider.builder(
                  carouselController: controller.carouselController,
                  itemCount: controller.bannerList.length,
                  options: CarouselOptions(
                    height: bannerHeight,
                    viewportFraction: 1.0,
                    autoPlay: true,
                    autoPlayInterval: const Duration(seconds: 5),
                    autoPlayAnimationDuration: const Duration(
                      milliseconds: 300,
                    ),
                    autoPlayCurve: Curves.easeInOut,
                    enableInfiniteScroll: controller.bannerList.length > 1,
                    onPageChanged: controller.onBannerChanged,
                    pauseAutoPlayOnTouch: true,
                    pauseAutoPlayOnManualNavigate: true,
                  ),
                  itemBuilder: (context, index, realIndex) {
                    final bannerItem = controller.bannerList[index];
                    final imageUrl = (bannerItem.itemCoverImage ?? '')
                        .replaceAll('\\/', '/');
                    final isPagFile =
                        Uri.tryParse(
                          imageUrl,
                        )?.path.toLowerCase().endsWith('.pag') ??
                        false;

                    return GestureDetector(
                      onTap: () => controller.onBannerItemClick(bannerItem),
                      child: ClipRect(
                        child: OverflowBox(
                          alignment: Alignment.topCenter,
                          minWidth: constraints.maxWidth,
                          maxWidth: constraints.maxWidth,
                          minHeight: artworkHeight,
                          maxHeight: artworkHeight,
                          child: isPagFile
                              ? PAGView.network(
                                  imageUrl,
                                  width: constraints.maxWidth,
                                  height: artworkHeight,
                                  repeatCount: PAGView.REPEAT_COUNT_LOOP,
                                  initProgress: 0,
                                  autoPlay: true,
                                )
                              : AICacheImage(
                                  cachedImageUrl: imageUrl,
                                  fit: BoxFit.cover,
                                  alignment: Alignment.topCenter,
                                  imageLoadingPlaceholder: (context, url) {
                                    return Container(
                                      color: Colors.grey[200],
                                      child: const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ),
                    );
                  },
                );
              }),
              Positioned(
                left: 24 * scale,
                bottom: 30 * scale,
                child: IgnorePointer(
                  child: Obx(
                    () => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(controller.bannerList.length, (
                        index,
                      ) {
                        final isActive =
                            controller.currentBanner.value == index;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: EdgeInsets.only(
                            right: index < controller.bannerList.length - 1
                                ? 4 * scale
                                : 0,
                          ),
                          width: (isActive ? 18 : 6) * scale,
                          height: 6 * scale,
                          decoration: BoxDecoration(
                            color: isActive
                                ? const Color(0xFFFF65AC)
                                : const Color(0xFFFFC7E5),
                            borderRadius: BorderRadius.circular(3 * scale),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
