import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nzcu_driver/controllers/home_controllers/ride_request_queue_controller.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';

class RideRequestCard extends StatelessWidget {
  const RideRequestCard({
    super.key,
    required this.item,
    required this.isBusy,
    required this.isAccepting,
    required this.onAccept,
    required this.onDecline,
  });

  final RideRequestItem item;
  final bool isBusy;
  final bool isAccepting;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  static const Color _rentalColor = Color(0xFF7C3AED);
  static const Color _acceptColor = Color(0xFF00BFA6);
  static const Color _pickupColor = Color(0xFF16A34A);
  static const Color _dropColor = Color(0xFFDC2626);

  String _str(dynamic value, {String fallback = ''}) {
    final result = value?.toString().trim();

    if (result == null || result.isEmpty) {
      return fallback;
    }

    return result;
  }

  String _getOrderDisplayId(String orderId) {
    if (orderId.length > 6) {
      return orderId.substring(orderId.length - 6);
    }

    return orderId;
  }

  String? _getScheduledTime(Map<String, dynamic> ride) {
    final scheduledStartTime = ride['scheduledStartTime'];

    if (scheduledStartTime == null) {
      return null;
    }

    try {
      final dateTime = DateTime.parse(scheduledStartTime.toString()).toLocal();

      return DateFormat('hh:mm a, dd MMM').format(dateTime);
    } catch (_) {
      return null;
    }
  }

  Widget _buildRideTypeBadge(Map<String, dynamic> ride) {
    final rideType = _str(ride['rideType'], fallback: 'normal').toLowerCase();

    final isScheduled = ride['isScheduled'] == true;
    final isRental = rideType == 'rental';

    if (!isScheduled && !isRental) {
      return const SizedBox.shrink();
    }

    if (isRental) {
      final rentalHours = ride['rentalDurationHours'];

      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: _rentalColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _rentalColor.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.car_rental, size: 16, color: _rentalColor),
            const SizedBox(width: 6),
            const Text(
              'Rental Ride',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _rentalColor,
              ),
            ),
            if (rentalHours != null) ...[
              const SizedBox(width: 6),
              Text(
                '• $rentalHours hrs',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _rentalColor.withValues(alpha: 0.8),
                ),
              ),
            ],
          ],
        ),
      );
    }

    final timeText = _getScheduledTime(ride);
    final scheduledColor = Colors.orange.shade800;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule, size: 16, color: scheduledColor),
          const SizedBox(width: 6),
          Text(
            'Scheduled',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: scheduledColor,
            ),
          ),
          if (timeText != null) ...[
            const SizedBox(width: 6),
            Text(
              '• $timeText',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.orange.shade700,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLocationRow({
    required IconData icon,
    required Color iconColor,
    required String address,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 10, color: iconColor),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            address,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildAcceptButton() {
    return Obx(() {
      final seconds = item.remainingSeconds.value;
      final disabled = isBusy || isAccepting;

      return ElevatedButton(
        onPressed: disabled ? null : onAccept,
        style: ElevatedButton.styleFrom(
          backgroundColor: _acceptColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          disabledBackgroundColor: isAccepting
              ? _acceptColor
              : AppColors.mediumGray.withValues(alpha: 0.4),
          disabledForegroundColor: isAccepting ? Colors.white : null,
        ),
        child: isAccepting
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Accepting...',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Accept',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '⏱ $seconds s',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final ride = item.rideData;

    final fare = _str(ride['totalFare'] ?? ride['fare'], fallback: '0');

    final pickupAddress = _str(
      ride['startLocation']?['address'] ??
          ride['pickup']?['address'] ??
          ride['pickupLocation'],
      fallback: 'Pickup',
    );

    final dropAddress = _str(
      ride['endLocation']?['address'] ??
          ride['destination']?['address'] ??
          ride['dropoff']?['address'] ??
          ride['dropLocation'],
      fallback: 'Drop',
    );

    final pickupDistance = _str(
      ride['pickupDistance'] ?? ride['distanceToPickup'],
    );

    final tripDistance = _str(ride['distance']);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.currency_rupee,
                color: Color(0xFF22C55E),
                size: 20,
              ),
              const SizedBox(width: 2),
              Text(
                fare,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF22C55E),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '#${_getOrderDisplayId(item.orderId)}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          _buildRideTypeBadge(ride),

          if (pickupDistance.isNotEmpty) ...[
            Row(
              children: [
                const Icon(Icons.near_me, size: 16, color: Colors.black54),
                const SizedBox(width: 6),
                Text(
                  '$pickupDistance km to pickup',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 6),

          _buildLocationRow(
            icon: Icons.circle,
            iconColor: _pickupColor,
            address: pickupAddress,
          ),

          const SizedBox(height: 10),

          if (tripDistance.isNotEmpty) ...[
            Row(
              children: [
                const Icon(Icons.straighten, size: 16, color: Colors.black54),
                const SizedBox(width: 6),
                Text(
                  '$tripDistance km trip',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 6),

          _buildLocationRow(
            icon: Icons.circle,
            iconColor: _dropColor,
            address: dropAddress,
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              GestureDetector(
                onTap: isBusy ? null : onDecline,
                child: Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: const Icon(Icons.close, color: Colors.black87),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(child: _buildAcceptButton()),
            ],
          ),
        ],
      ),
    );
  }
}
