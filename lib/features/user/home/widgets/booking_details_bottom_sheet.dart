import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:riderzz_app/features/user/home/data/models/booking_model.dart';
import 'package:riderzz_app/features/user/home/providers/booking_provider.dart';

Future<void> _makePhoneCall(String? phoneNumber) async {
  if (phoneNumber == null || phoneNumber.trim().isEmpty) return;
  final Uri url = Uri(scheme: 'tel', path: phoneNumber.trim());
  try {
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  } catch (_) {}
}

void showBookingDetailsBottomSheet(BuildContext context, BookingModel initialBooking) async {
  final bookingFuture = context.read<BookingProvider>().fetchBookingById(initialBooking.id);

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.5),
    builder: (sheetCtx) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          return FutureBuilder<BookingModel?>(
            future: bookingFuture,
            builder: (context, snapshot) {
              final isLoading = snapshot.connectionState == ConnectionState.waiting;
              final booking = snapshot.data ?? initialBooking;

              final statusUpper = booking.status.toUpperCase();
              final isCompleted = statusUpper == 'DELIVERED' || statusUpper == 'COMPLETED';
              final isCancelled = statusUpper == 'CANCELLED';
              final isPending = statusUpper == 'PENDING';
              final isActive = !isCompleted && !isCancelled && !isPending;

              Color statusColor = const Color(0xFF16A34A); // Green Active
              Color statusBg = const Color(0xFFF0FDF4);
              String userStatusLabel = 'Active';

              if (isCompleted) {
                statusColor = const Color(0xFF16A34A);
                statusBg = const Color(0xFFF0FDF4);
                userStatusLabel = 'Delivered';
              } else if (isCancelled) {
                statusColor = const Color(0xFFDC2626);
                statusBg = const Color(0xFFFEF2F2);
                userStatusLabel = 'Cancelled';
              } else if (isPending) {
                statusColor = const Color(0xFFD97706);
                statusBg = const Color(0xFFFEF3C7);
                userStatusLabel = 'Pending';
              }

              return Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(sheetCtx).size.height * 0.88,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Center(
                              child: Container(
                                width: 36,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFCBD5E1),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          'Booking Details',
                                          style: GoogleFonts.outfit(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 18,
                                            color: const Color(0xFF0F172A),
                                          ),
                                        ),
                                        if (booking.fastDelivery) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFEF3C7),
                                              borderRadius: BorderRadius.circular(8),
                                              border: Border.all(color: const Color(0xFFFDE68A)),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(Icons.flash_on_rounded, color: Color(0xFFD97706), size: 12),
                                                const SizedBox(width: 2),
                                                Text(
                                                  'Fast',
                                                  style: GoogleFonts.outfit(
                                                    color: const Color(0xFFB45309),
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      booking.bookingId,
                                      style: GoogleFonts.outfit(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: statusBg,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: statusColor.withOpacity(0.2)),
                                      ),
                                      child: Text(
                                        userStatusLabel,
                                        style: GoogleFonts.outfit(
                                          color: statusColor,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 11,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    InkWell(
                                      onTap: () => Navigator.pop(sheetCtx),
                                      borderRadius: BorderRadius.circular(20),
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFF1F5F9),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF64748B)),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),

                      // Scrollable Body
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // 1. TOP OTP BANNER (Show at the very TOP if !pickupOtpVerified)
                              if (booking.pickupOtp != null &&
                                  booking.pickupOtp!.isNotEmpty &&
                                  !booking.pickupOtpVerified &&
                                  !isCompleted &&
                                  !isCancelled) ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF0FDF4),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: const Color(0xFF86EFAC), width: 1.2),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'OTP',
                                            style: GoogleFonts.outfit(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              color: const Color(0xFF15803D),
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Share OTP When Driver Arrives!',
                                            style: GoogleFonts.outfit(
                                              fontSize: 11,
                                              color: const Color(0xFF16A34A),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: const Color(0xFF86EFAC)),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFF16A34A).withOpacity(0.08),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          booking.pickupOtp!,
                                          style: GoogleFonts.outfit(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w900,
                                            color: const Color(0xFF15803D),
                                            letterSpacing: 2.0,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                              // 2. DRIVER DETAILS (Only full details + Call when Active; Only Driver Name when Delivered or Cancelled)
                              if (booking.driver != null && isActive) ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(14),
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            'ASSIGNED DRIVER',
                                            style: GoogleFonts.outfit(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              color: const Color(0xFF64748B),
                                              letterSpacing: 0.6,
                                            ),
                                          ),
                                          const Spacer(),
                                          if (booking.vehicleNumber != null && booking.vehicleNumber!.isNotEmpty)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(6),
                                                border: Border.all(color: const Color(0xFFCBD5E1)),
                                              ),
                                              child: Text(
                                                booking.vehicleNumber!,
                                                style: GoogleFonts.outfit(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: const Color(0xFF334155),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          if (booking.driver!.profileImage != null && booking.driver!.profileImage!.trim().isNotEmpty) ...[
                                            ClipOval(
                                              child: Image.network(
                                                booking.driver!.profileImage!,
                                                width: 44,
                                                height: 44,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) => Container(
                                                  width: 44,
                                                  height: 44,
                                                  color: const Color(0xFFE2E8F0),
                                                  child: const Icon(Icons.person_rounded, color: Color(0xFF64748B), size: 24),
                                                ),
                                              ),
                                            ),
                                          ] else ...[
                                            Container(
                                              width: 44,
                                              height: 44,
                                              decoration: const BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Color(0xFFE2E8F0),
                                              ),
                                              child: const Icon(Icons.person_rounded, color: Color(0xFF64748B), size: 24),
                                            ),
                                          ],
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  booking.driver!.fullName,
                                                  style: GoogleFonts.outfit(
                                                    fontSize: 14.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: const Color(0xFF0F172A),
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 2),
                                                Row(
                                                  children: [
                                                    const Icon(Icons.star_rounded, color: Color(0xFFEAB308), size: 14),
                                                    const SizedBox(width: 3),
                                                    Text(
                                                      booking.driver!.rating > 0 ? booking.driver!.rating.toStringAsFixed(1) : 'New',
                                                      style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
                                                    ),
                                                    if (booking.driver!.completedTrips != null && booking.driver!.completedTrips! > 0) ...[
                                                      const SizedBox(width: 6),
                                                      Text(
                                                        '· ${booking.driver!.completedTrips} trips',
                                                        style: GoogleFonts.outfit(fontSize: 11.5, color: const Color(0xFF64748B)),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          // Call Driver Button
                                          ElevatedButton.icon(
                                            onPressed: () => _makePhoneCall(booking.driver!.phone),
                                            icon: const Icon(Icons.phone_rounded, size: 14, color: Colors.white),
                                            label: Text(
                                              'Call',
                                              style: GoogleFonts.outfit(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                              ),
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(0xFF16A34A),
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                              minimumSize: const Size(0, 36),
                                              elevation: 0,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ] else if (booking.driver != null && (isCompleted || isCancelled)) ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Color(0xFFE2E8F0),
                                        ),
                                        child: const Icon(
                                          Icons.person_rounded,
                                          color: Color(0xFF64748B),
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'DRIVER',
                                              style: GoogleFonts.outfit(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w800,
                                                color: const Color(0xFF64748B),
                                                letterSpacing: 0.6,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              booking.driver!.fullName,
                                              style: GoogleFonts.outfit(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF0F172A),
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ] else if (isPending) ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF3C7).withOpacity(0.5),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: const Color(0xFFFDE68A)),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.hourglass_top_rounded, size: 18, color: Color(0xFFD97706)),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          'Searching for a nearby driver...',
                                          style: GoogleFonts.outfit(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFFB45309),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                              // 3. PICKUP & DROP LOCATIONS
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'ROUTE DETAILS',
                                      style: GoogleFonts.outfit(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF64748B),
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    IntrinsicHeight(
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                          SizedBox(
                                            width: 10,
                                            child: Column(
                                              children: [
                                                const SizedBox(height: 2),
                                                Container(
                                                  width: 10,
                                                  height: 10,
                                                  decoration: const BoxDecoration(
                                                    color: Color(0xFF16A34A),
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Expanded(
                                                  child: Container(
                                                    width: 2,
                                                    color: const Color(0xFFCBD5E1),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'PICKUP LOCATION',
                                                  style: GoogleFonts.outfit(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                    color: const Color(0xFF16A34A),
                                                    letterSpacing: 0.5,
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  booking.pickupAddressName,
                                                  style: GoogleFonts.outfit(
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: const Color(0xFF0F172A),
                                                    height: 1.3,
                                                  ),
                                                ),
                                                if (booking.pickupContactName != null && booking.pickupContactName!.isNotEmpty) ...[
                                                  const SizedBox(height: 4),
                                                  Row(
                                                    children: [
                                                      const Icon(Icons.person_outline_rounded, size: 13, color: Color(0xFF64748B)),
                                                      const SizedBox(width: 4),
                                                      Expanded(
                                                        child: Text(
                                                          '${booking.pickupContactName} (${booking.pickupContactPhone ?? 'N/A'})',
                                                          style: GoogleFonts.outfit(
                                                            fontSize: 11.5,
                                                            color: const Color(0xFF475569),
                                                            fontWeight: FontWeight.w600,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                                const SizedBox(height: 14),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Drop Location Row (red dot aligned with DROP LOCATION title, no line below)
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: 10,
                                          child: Padding(
                                            padding: const EdgeInsets.only(top: 2),
                                            child: Container(
                                              width: 10,
                                              height: 10,
                                              decoration: const BoxDecoration(
                                                color: Color(0xFFDC2626),
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'DROP LOCATION',
                                                style: GoogleFonts.outfit(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                  color: const Color(0xFFDC2626),
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                booking.dropAddressName,
                                                style: GoogleFonts.outfit(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(0xFF0F172A),
                                                  height: 1.3,
                                                ),
                                              ),
                                              if (booking.dropContactName != null && booking.dropContactName!.isNotEmpty) ...[
                                                const SizedBox(height: 4),
                                                Row(
                                                  children: [
                                                    const Icon(Icons.person_outline_rounded, size: 13, color: Color(0xFF64748B)),
                                                    const SizedBox(width: 4),
                                                    Expanded(
                                                      child: Text(
                                                        '${booking.dropContactName} (${booking.dropContactPhone ?? 'N/A'})',
                                                        style: GoogleFonts.outfit(
                                                          fontSize: 11.5,
                                                          color: const Color(0xFF475569),
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              // 4. SHIPMENT & PARCEL INFO
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'SHIPMENT INFO',
                                      style: GoogleFonts.outfit(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF64748B),
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildDetailTile(
                                            'Parcel Type',
                                            booking.parcelType,
                                            Icons.inventory_2_outlined,
                                          ),
                                        ),
                                        Expanded(
                                          child: _buildDetailTile(
                                            'Weight',
                                            '${booking.weightKg.toStringAsFixed(1)} KG',
                                            Icons.scale_outlined,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (booking.goodsDescription.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      _buildDetailTile(
                                        'Description',
                                        booking.goodsDescription,
                                        Icons.notes_rounded,
                                      ),
                                    ],
                                  ],
                                ),
                              ),

                              // 5. PAYMENT & FARE BREAKDOWN
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'PAYMENT & FARE',
                                      style: GoogleFonts.outfit(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF64748B),
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildDetailTile(
                                            'Payment Mode',
                                            booking.paymentMode,
                                            Icons.account_balance_wallet_outlined,
                                          ),
                                        ),
                                        Expanded(
                                          child: _buildDetailTile(
                                            'Est. Fare',
                                            '₹${booking.totalFare.toStringAsFixed(2)}',
                                            Icons.receipt_outlined,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if ((booking.fastDelivery && booking.fastDeliveryCharge != null) ||
                                        (booking.tollAmount != null && booking.tollAmount! > 0)) ...[
                                      const SizedBox(height: 10),
                                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                                      const SizedBox(height: 10),
                                      if (booking.fastDelivery && booking.fastDeliveryCharge != null)
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 6),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text('Fast Delivery Charge', style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B))),
                                              Text('₹${booking.fastDeliveryCharge!.toStringAsFixed(2)}', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A))),
                                            ],
                                          ),
                                        ),
                                      if (booking.tollAmount != null && booking.tollAmount! > 0)
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 6),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text('Toll Charge', style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B))),
                                              Text('₹${booking.tollAmount!.toStringAsFixed(2)}', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A))),
                                            ],
                                          ),
                                        ),
                                    ],
                                    const SizedBox(height: 10),
                                    const Divider(height: 1, color: Color(0xFFE2E8F0)),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Total Charged Fare',
                                          style: GoogleFonts.outfit(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF0F172A),
                                          ),
                                        ),
                                        Text(
                                          '₹${booking.totalFare.toStringAsFixed(2)}',
                                          style: GoogleFonts.outfit(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w900,
                                            color: const Color(0xFFE31C2E),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Bottom Action Button
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                        child: SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(sheetCtx),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              foregroundColor: const Color(0xFF334155),
                            ),
                            child: Text(
                              'Close',
                              style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    },
  );
}

Widget _buildDetailTile(String label, String value, IconData icon) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Icon(icon, size: 14, color: const Color(0xFF64748B)),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w600, color: const Color(0xFF64748B)),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: GoogleFonts.outfit(fontSize: 12.5, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    ],
  );
}
