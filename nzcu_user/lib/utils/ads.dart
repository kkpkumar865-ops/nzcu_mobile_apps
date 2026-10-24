import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

class KeepAliveWrapper extends StatefulWidget {
  final Widget child;
  const KeepAliveWrapper({super.key, required this.child});

  @override
  State<KeepAliveWrapper> createState() => _KeepAliveWrapperState();
}

class _KeepAliveWrapperState extends State<KeepAliveWrapper>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

class Ads extends StatelessWidget {
  final List<Widget> bannerWidgets;
  const Ads({super.key, required this.bannerWidgets});

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    return Center(
      child: CarouselSlider(
        options: CarouselOptions(
          height: w * .3, // Adjusted height to match HomeScreen usage
          autoPlay: true,
          viewportFraction: 1.0,
          enlargeCenterPage: false,
        ),
        items: bannerWidgets.map((widget) {
          return Builder(
            builder: (BuildContext context) {
              return KeepAliveWrapper(
                child: Container(
                  width: double.infinity,
                  margin: EdgeInsets.symmetric(
                    horizontal: w * 0.02,
                  ), // Add some spacing if needed
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(w * .05),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(w * .05),
                    child: widget,
                  ),
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }
}
