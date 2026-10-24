import 'package:flutter/material.dart';
import 'package:nzcu_user/screens/popup_screens/popup_screen.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/favourite_controller.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';

import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  final FavouriteController favouriteController = Get.put(
    FavouriteController(),
  );
  final RefreshController _refreshController = RefreshController(
    initialRefresh: false,
  );
  String imagePath = "assets/images/building_fav.png";

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppFonts.textPoppins(
              context,
              "Favourites",
              w * .05,
              FontWeight.w600,
              AppColors.black,
              TextAlign.center,
              TextOverflow.ellipsis,
            ),
            AppButtons.solid(
              context: context,
              text: "Add",
              onClicked: () {
                PopupScreen().addToFavouritesPopup(context);
              },
              prefixIcon: Icon(
                Icons.add,
                size: w * .05,
                color: AppColors.black,
              ),
              width: w * .2,
              height: w * .08,
              fontSize: w * .04,
              fontWeight: FontWeight.w500,
              textColor: AppColors.black,
              padding: EdgeInsets.only(right: w * .01),
            ),
          ],
        ),
      ),
      //? favourite locations list===============================
      body: Obx(() {
        if (favouriteController.isLoading.value &&
            favouriteController.favList.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return SmartRefresher(
          controller: _refreshController,
          enablePullDown: true,
          onRefresh: () async {
            await favouriteController.fetchFavourites();
            _refreshController.refreshCompleted();
          },
          child: favouriteController.favList.isEmpty
              ? LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: SizedBox(
                        height: constraints.maxHeight,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                "assets/images/nofav.png",
                                width: w * 0.5,
                              ),
                              SizedBox(height: w * 0.05),
                              AppFonts.textPoppins(
                                context,
                                "No Favourite Added Yet",
                                w * .045,
                                FontWeight.w600,
                                AppColors.black,
                                TextAlign.center,
                                TextOverflow.visible,
                              ),
                              SizedBox(height: w * 0.02),
                              AppFonts.textPoppins(
                                context,
                                "Save your frequent places like Home or\nWork for faster booking.",
                                w * .035,
                                FontWeight.w400,
                                AppColors.mediumGray,
                                TextAlign.center,
                                TextOverflow.visible,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                )
              : ListView.builder(
                  itemCount: favouriteController.favList.length,
                  itemBuilder: (context, index) {
                    final favourite = favouriteController.favList[index];
                    return Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: w * .03,
                        vertical: w * .02,
                      ),
                      child: Container(
                        width: double.infinity,
                        //  height: w * .2,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(w * .02),
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 1,
                              spreadRadius: 0.5,
                              color: Colors.grey.shade200,
                            ),
                          ],
                          color: AppColors.white,
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: w * .035,
                            vertical: w * .03,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: w * .046,
                                backgroundColor: Colors.grey.shade300,
                                backgroundImage: imagePath.isNotEmpty
                                    ? AssetImage(imagePath)
                                    : null,
                                child: imagePath.isEmpty
                                    ? Image.asset(
                                        "assets/images/building_fav.png",
                                        width: w * .08,
                                        height: w * .08,
                                      )
                                    : null,
                              ),
                              SizedBox(width: w * .02),
                              SizedBox(
                                width: w * .62,
                                // color: Colors.amber,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppFonts.textPoppins(
                                      context,
                                      favourite.label ?? "Favourite",
                                      w * .04,
                                      FontWeight.w500,
                                      AppColors.black,
                                      TextAlign.start,
                                      TextOverflow.ellipsis,
                                    ),
                                    AppFonts.textPoppins(
                                      context,
                                      favourite.fullAddress ?? "",
                                      w * .028,
                                      FontWeight.w500,
                                      AppColors.mediumGray,
                                      TextAlign.start,
                                      TextOverflow.ellipsis,
                                      maxLines: 2,
                                    ),
                                  ],
                                ),
                              ),

                              GestureDetector(
                                onTap: () {
                                  PopupScreen().addToFavouritesPopup(
                                    context,
                                    existingData: favourite,
                                  );
                                },
                                child: Icon(Icons.edit, size: w * .04),
                              ),
                              SizedBox(width: w * .03),
                              GestureDetector(
                                onTap: () {
                                  if (favourite.sId != null) {
                                    favouriteController.deleteFavourite(
                                      favourite.sId!,
                                    );
                                  }
                                },
                                child: Icon(
                                  Icons.delete_rounded,
                                  size: w * .042,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        );
      }),
    );
  }
}
