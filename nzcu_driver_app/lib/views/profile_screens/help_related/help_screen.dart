import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nzcu_driver/controllers/profile_controllers/faqs_categories_controler.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/widgets/custom_images.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';
import 'package:nzcu_driver/views/profile_screens/help_related/F_a_qs.dart';
import 'package:nzcu_driver/views/support_screens/support_home_screen.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final FaqsCategoriesControler faqsCategoriesControler = Get.put(
    FaqsCategoriesControler(),
  );

  final List<Map<String, String?>> fallbackTopics = [
    {
      'icon': 'assets/images/drive_image.png',
      'title': 'Ride Issues',
      'id': null,
    },
    {
      'icon': 'assets/images/earnimage.png',
      'title': 'Earning Issues',
      'id': null,
    },
    {
      'icon': 'assets/images/steering-wheel.png',
      'title': 'Account Issues',
      'id': null,
    },
    {
      'icon': 'assets/images/steering-wheel2.png',
      'title': 'Safety Issues',
      'id': null,
    },
  ];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        faqsCategoriesControler.faqscategorimethod();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: ColorsList.scaffoldColor,
      appBar: _buildAppBar(width),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: width * 0.04),
        child: Container(
          color: Colors.white,
          padding: EdgeInsets.all(width * 0.04),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                text: 'Common Topics',
                textColor: ColorsList.titleTextColor,
                textFontSize: width * 0.045,
                textFontWeight: FontWeight.w600,
              ),
              SizedBox(height: width * 0.04),
              Expanded(
                child: Obx(() {
                  if (faqsCategoriesControler.isLoading.value) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: ColorsList.buttonBlueColor,
                      ),
                    );
                  }

                  if (faqsCategoriesControler.errorMessage.value.isNotEmpty) {
                    return Center(
                      child: Padding(
                        padding: EdgeInsets.all(width * 0.04),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CustomText(
                              text: 'Failed to load categories',
                              textColor: Colors.red,
                              textFontSize: width * 0.04,
                            ),
                            SizedBox(height: width * 0.02),
                            ElevatedButton(
                              onPressed: () {
                                faqsCategoriesControler.faqscategorimethod();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ColorsList.buttonBlueColor,
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final categories =
                      faqsCategoriesControler
                          .faqsCategoriesResponse
                          .value
                          ?.categories ??
                      [];

                  // Fallback topics are shown when the API returns no categories.
                  final List<Map<String, String?>> displayItems =
                      categories.isNotEmpty
                      ? categories.map((category) {
                          return {
                            'icon':
                                category.image ??
                                'assets/images/drive_image.png',
                            'title': category.name ?? 'Category',
                            'id': category.id,
                          };
                        }).toList()
                      : fallbackTopics;

                  if (displayItems.isEmpty) {
                    return Center(
                      child: CustomText(
                        text: 'No categories available',
                        textColor: ColorsList.subtitleTextColor,
                        textFontSize: width * 0.04,
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: displayItems.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: width * 0.04,
                        mainAxisSpacing: width * 0.04,
                        childAspectRatio: 1.2,
                      ),
                      itemBuilder: (context, index) {
                        final item = displayItems[index];

                        return _commonTopicItem(
                          icon: item['icon'] ?? 'assets/images/drive_image.png',
                          title: item['title'] ?? 'Category',
                          categoryId: item['id'],
                        );
                      },
                    ),
                  );
                }),
              ),
              SizedBox(height: width * 0.06),
              Center(
                child: Image.asset(
                  'assets/images/image5.png',
                  width: width * 0.55,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: width * 0.55,
                      height: width * 0.3,
                      color: Colors.grey[200],
                      child: Center(
                        child: Icon(
                          Icons.support_agent,
                          size: width * 0.15,
                          color: ColorsList.buttonBlueColor,
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: width * 0.04),
              Center(
                child: CustomText(
                  text: "Need help? We're just a message away!",
                  textAlign: TextAlign.center,
                  textColor: ColorsList.subtitleTextColor,
                  textFontSize: width * 0.04,
                  textFontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: width * 0.05),
              Center(
                child: SizedBox(
                  width: width * 0.6,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      CustomNavigator.push(
                        context,
                        const SupportHomeScreen(),
                        transition: TransitionType.slideLeft,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0088FF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Contact Live Support',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: width * 0.02),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(double width) {
    return AppBar(
      backgroundColor: ColorsList.scaffoldColor,
      elevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: width * 0.03,
      title: Row(
        children: [
          GestureDetector(
            onTap: () => CustomNavigator.pop(context),
            child: Icon(
              Icons.arrow_back,
              size: width * 0.07,
              color: ColorsList.iconColor,
            ),
          ),
          SizedBox(width: width * 0.02),
          CustomText(
            text: 'Help',
            textColor: ColorsList.titleTextColor,
            textFontSize: width * 0.05,
            textFontWeight: FontWeight.w500,
          ),
        ],
      ),
    );
  }

  Widget _commonTopicItem({
    required String icon,
    required String title,
    String? categoryId,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        CustomNavigator.push(
          context,
          FAQs(categoryId: categoryId, categoryName: title),
          transition: TransitionType.slideLeft,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF7F7F7),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: ColorsList.textfieldBorderColorSe),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon.startsWith('http')
                ? CustomNetworkImage(
                    imageUrl: icon,
                    width: 40,
                    height: 40,
                    errorWidget: Image.asset(
                      'assets/images/drive_image.png',
                      width: 40,
                      height: 40,
                    ),
                  )
                : Image.asset(
                    icon,
                    width: 40,
                    height: 40,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.help_outline,
                          color: ColorsList.buttonBlueColor,
                          size: 24,
                        ),
                      );
                    },
                  ),
            const SizedBox(height: 8),
            CustomText(
              text: title,
              textAlign: TextAlign.center,
              textColor: ColorsList.titleTextColor,
              textFontSize: 13,
              textFontWeight: FontWeight.w500,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
