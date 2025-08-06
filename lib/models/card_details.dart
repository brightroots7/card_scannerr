import 'dart:io';

class CardDetails {
  final String cardNumber;
  final String expiryDate;
  final String? cvv;
  final File? frontImage;
  final File? backImage;

  CardDetails({
    required this.cardNumber,
    required this.expiryDate,
    this.cvv,
    this.frontImage,
    this.backImage,
  });

  @override
  String toString() {
    return 'Card Number: $cardNumber\n'
        'Expiry Date: $expiryDate\n'
        'CVV: ${cvv ?? 'Not detected'}';
  }
}