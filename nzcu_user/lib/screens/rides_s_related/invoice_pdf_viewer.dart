import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:share_plus/share_plus.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';
import 'package:nzcu_user/utils/talker_service.dart';

class InvoicePdfViewer extends StatelessWidget {
  final String filePath;
  final String title;

  const InvoicePdfViewer({
    super.key,
    required this.filePath,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        automaticallyImplyLeading: false,
        titleSpacing: w * .03,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                CustomNavigator.pop(context);
              },
              child: Icon(
                Icons.arrow_back,
                size: w * .06,
                color: AppColors.black,
              ),
            ),
            SizedBox(width: w * .02),
            Expanded(
              child: AppFonts.textPoppins(
                context,
                title,
                w * .045,
                FontWeight.w600,
                AppColors.black,
                TextAlign.start,
                TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: AppColors.black),
            onPressed: () {
              Share.shareXFiles([XFile(filePath)], text: 'Ride Invoice');
            },
          ),
        ],
      ),
      body: PDFView(
        filePath: filePath,
        enableSwipe: true,
        swipeHorizontal: true,
        autoSpacing: false,
        pageFling: false,
        onRender: (pages) {
          // View rendered
        },
        onError: (error) {
          TalkerService.instance.error(error.toString());
        },
        onPageError: (page, error) {
          TalkerService.instance.error('Page $page: ${error.toString()}');
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryblue,
        onPressed: () {
          Share.shareXFiles([XFile(filePath)], text: 'Ride Invoice');
        },
        label: const Text(
          "Share Invoice",
          style: TextStyle(color: Colors.white),
        ),
        icon: const Icon(Icons.share, color: Colors.white),
      ),
    );
  }
}
