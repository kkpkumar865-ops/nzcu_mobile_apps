import 'package:flutter/material.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';

class FaqsDetailsScreen extends StatefulWidget {
  final String? question;
  final String? answer;
  final String? categoryName;

  const FaqsDetailsScreen({
    super.key,
    this.question,
    this.answer,
    this.categoryName,
  });

  @override
  State<FaqsDetailsScreen> createState() => _FaqsDetailsScreenState();
}

class _FaqsDetailsScreenState extends State<FaqsDetailsScreen> {
  bool? isHelpful;

  void _submitFeedback(bool value) {
    if (isHelpful == value) return;

    setState(() {
      isHelpful = value;
    });

    CustomToast.showSuccess('Thank you for your feedback!');
  }

  Widget _buildFeedbackOption({
    required bool value,
    required String label,
    required String selectedImage,
    required String unselectedImage,
    required IconData icon,
    required Color selectedColor,
  }) {
    final isSelected = isHelpful == value;

    return Expanded(
      child: InkWell(
        onTap: () => _submitFeedback(value),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Image.asset(
                isSelected ? selectedImage : unselectedImage,
                height: 28,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    icon,
                    color: isSelected ? selectedColor : Colors.grey,
                    size: 28,
                  );
                },
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: isSelected ? selectedColor : Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          onPressed: () => CustomNavigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: Text(
          widget.categoryName ?? 'Back',
          style: const TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              (widget.question?.isNotEmpty ?? false)
                  ? widget.question!.toUpperCase()
                  : 'HOW DO I UPDATE MY PROFILE DETAILS?',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              (widget.answer?.isNotEmpty ?? false)
                  ? widget.answer!
                  : 'Go to Profile > Edit Profile, update your name, photo, or contact, and save changes.',
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'WAS THIS INFORMATION USEFUL?',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildFeedbackOption(
                  value: true,
                  label: 'Yes',
                  selectedImage: 'assets/images/Thumb_Like_enable.png',
                  unselectedImage: 'assets/images/Thumb__Like.png',
                  icon: Icons.thumb_up,
                  selectedColor: Colors.blue,
                ),
                Container(height: 40, width: 1, color: Colors.grey.shade300),
                _buildFeedbackOption(
                  value: false,
                  label: 'No',
                  selectedImage: 'assets/images/Thumb_Dislike_enable.png',
                  unselectedImage: 'assets/images/Thumb_Dislike.png',
                  icon: Icons.thumb_down,
                  selectedColor: Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
