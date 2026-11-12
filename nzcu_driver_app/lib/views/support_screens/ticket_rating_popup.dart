import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/widgets/app_buttons.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/core/network/dio_client.dart';
import 'package:nzcu_driver/services/baseurl/api_path.dart';

class TicketRatingPopup extends StatefulWidget {
  final String ticketId;

  const TicketRatingPopup({super.key, required this.ticketId});

  @override
  State<TicketRatingPopup> createState() => _TicketRatingPopupState();
}

class _TicketRatingPopupState extends State<TicketRatingPopup> {
  double _rating = 5.0;

  final TextEditingController _feedbackController = TextEditingController();

  bool _isSubmitting = false;

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: Colors.white,
      child: Padding(
        padding: EdgeInsets.all(width * 0.05),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomText(
              text: 'Rate your support experience',
              textFontSize: width * 0.045,
              textFontWeight: FontWeight.w600,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: width * 0.05),
            RatingBar.builder(
              initialRating: _rating,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: false,
              itemCount: 5,
              itemPadding: const EdgeInsets.symmetric(horizontal: 4),
              itemBuilder: (context, _) =>
                  const Icon(Icons.star, color: Colors.amber),
              onRatingUpdate: (rating) {
                setState(() => _rating = rating);
              },
            ),
            SizedBox(height: width * 0.05),
            TextField(
              controller: _feedbackController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Any optional feedback?',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            SizedBox(height: width * 0.06),
            if (_isSubmitting)
              const CircularProgressIndicator()
            else
              AppButtons.solid(
                context: context,
                text: 'Submit',
                onClicked: _submitRating,
                backgroundColor: ColorsList.mainButtonColor,
                textColor: ColorsList.mainButtonTextColor,
                isFullWidth: true,
              ),
            TextButton(
              onPressed: _isSubmitting ? null : () => Navigator.pop(context),
              child: const Text('Skip', style: TextStyle(color: Colors.grey)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitRating() async {
    if (_isSubmitting) return;

    if (widget.ticketId.trim().isEmpty) {
      CustomToast.showError('Invalid ticket ID.');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final response = await DioClient.instance.post(
        ApiPath.rateSupportTicket(widget.ticketId),
        data: {
          'rating': _rating.toInt(),
          'feedback': _feedbackController.text.trim(),
        },
      );

      final statusCode = response.statusCode ?? 500;

      if (statusCode >= 200 && statusCode < 300) {
        CustomToast.showSuccess('Thank you for your feedback!');

        if (mounted) {
          Navigator.pop(context);
        }
      } else {
        CustomToast.showError('Failed to submit rating.');
      }
    } catch (error) {
      CustomToast.showError('Error submitting rating.');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}
