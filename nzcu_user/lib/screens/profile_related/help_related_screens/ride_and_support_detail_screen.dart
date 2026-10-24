import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RideAndSupportDetailScreen extends StatefulWidget {
  final String question;
  final String answer;

  const RideAndSupportDetailScreen({
    super.key,
    required this.question,
    required this.answer,
  });

  @override
  State<RideAndSupportDetailScreen> createState() =>
      _RideAndSupportDetailScreenState();
}

class _RideAndSupportDetailScreenState
    extends State<RideAndSupportDetailScreen> {
  double w = Get.width;
  double h = Get.height;
  bool? isHelpful; // null = none, true = Yes, false = No

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: GestureDetector(
          onTap: () {
            Get.back();
          },
          child: Icon(Icons.arrow_back, color: Colors.black, size: w * .07),
        ),
        title: Text(
          "Back",
          style: TextStyle(
            color: Colors.black,
            fontSize: w * .05,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Question
            Text(
              widget.question,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),

            /// Answer
            Text(
              widget.answer,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 32),

            /// Helpful Text
            const Text(
              "WAS THIS INFORMATION USEFUL ?",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),

            const SizedBox(height: 20),

            /// Yes / No Row
            Row(
              children: [
                /// YES
                Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        isHelpful = true;
                      });
                    },
                    child: Column(
                      children: [
                        Image.asset(
                          isHelpful == true
                              ? "assets/images/Thumb_Like_enable.png"
                              : "assets/images/Thumb_Like.png",
                          height: 28,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Yes",
                          style: TextStyle(
                            fontSize: 14,
                            color: isHelpful == true
                                ? Colors.blue
                                : Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                /// Divider
                Container(height: 40, width: 1, color: Colors.grey.shade300),

                /// NO
                Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        isHelpful = false;
                      });
                    },
                    child: Column(
                      children: [
                        Image.asset(
                          isHelpful == false
                              ? "assets/images/Thumb_Dislike_enable.png"
                              : "assets/images/Thumb_Dislike.png",
                          height: 28,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "No",
                          style: TextStyle(
                            fontSize: 14,
                            color: isHelpful == false
                                ? Colors.red
                                : Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
