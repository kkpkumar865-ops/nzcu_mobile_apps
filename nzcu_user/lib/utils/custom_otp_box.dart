import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';

class CustomOtpBox extends StatefulWidget {
  final Function(String) onOtpChanged;
  const CustomOtpBox({super.key, required this.onOtpChanged});

  @override
  State<CustomOtpBox> createState() => _CustomOtpBoxState();
}

class _CustomOtpBoxState extends State<CustomOtpBox> {
  // Auth authController = Get.find<Auth>();
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());
  final List<TextEditingController> _controllers = List.generate(
    4,
    (_) => TextEditingController(),
  );

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < _focusNodes.length; i++) {
      _focusNodes[i].addListener(() {
        setState(() {});
      });

      // Listen for backspace to handle empty field navigation
      _focusNodes[i].onKey = (FocusNode node, RawKeyEvent event) {
        if (event is RawKeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.backspace) {
          if (_controllers[i].text.isEmpty && i > 0) {
            FocusScope.of(context).requestFocus(_focusNodes[i - 1]);
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      };
    }
  }

  @override
  void dispose() {
    for (var node in _focusNodes) {
      node.dispose();
    }
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(4, (index) {
        return SizedBox(
          width: w * .175,
          height: w * .22,
          child: TextFormField(
            controller: _controllers[index],
            focusNode: _focusNodes[index],
            textInputAction: index < 3
                ? TextInputAction.next
                : TextInputAction.done,
            onFieldSubmitted: (value) {
              if (index == 3) {
                String otp = _controllers.map((c) => c.text).join();
                if (otp.length == 4) {
                  //!  CustomNavigation.push(context, CustomBottomNavBar());
                }
              }
            },
            onChanged: (value) {
              if (value.length > 1) {
                // Handle overwrite: take the last char (new input)
                String newChar = value.substring(value.length - 1);
                _controllers[index].text = newChar;
                // Maintain cursor at end
                _controllers[index].selection = TextSelection.fromPosition(
                  TextPosition(offset: 1),
                );

                // Move next if not last box
                if (index < 3) {
                  FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
                }
              } else if (value.length == 1 && index < 3) {
                FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
              }
              // Removed aggressive back-nav on empty.
              // onKey handles "backspace on empty" now.

              // Combine all 4 boxes into a single OTP string
              String currentOtp = _controllers.map((c) => c.text).join();

              // Pass OTP to parent
              widget.onOtpChanged(currentOtp);
            },

            style: TextStyle(fontSize: w * .08, fontWeight: FontWeight.w500),
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              contentPadding: EdgeInsets.symmetric(vertical: w * .04),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(w * .04),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.primaryblue, width: 1),
                borderRadius: BorderRadius.circular(w * .04),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: _controllers[index].text.isNotEmpty
                      ? AppColors.primaryblue
                      : Colors.grey,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(w * .04),
              ),
            ),
            cursorHeight: w * .08,
            inputFormatters: [
              LengthLimitingTextInputFormatter(2),
              FilteringTextInputFormatter.digitsOnly,
            ],
          ),
        );
      }),
    );
  }
}
