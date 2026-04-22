import 'package:flutter/material.dart';
import 'package:barcode_widget/barcode_widget.dart';

class BookingScreen extends StatelessWidget {
  final String title;
  final DateTime? selectedDate;
  final TimeOfDay? selectedTime;

  const BookingScreen(this.title, {Key? key, this.selectedDate, this.selectedTime}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: selectedDate != null && selectedTime != null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Movie: $title', style: const TextStyle(fontSize: 20)),
                  const SizedBox(height: 12),
                  Text(
                      'Booked for: ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year} ${selectedTime!.format(context)}',
                      style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 12),
                  BarcodeWidget(
                    barcode: Barcode.code128(),
                    data: '$title-${selectedDate!.toIso8601String()}-${selectedTime!.format(context)}',
                  ),
                ],
              )
            : const Center(child: Text('No booking data provided.')),
      ),
    );
  }
}
