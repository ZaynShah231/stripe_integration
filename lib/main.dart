import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'payment_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox('payments');

  Stripe.publishableKey = 'pk_test_51SprB3CkHpXgbIlm37wwk2mf0AJT3uFbHk03PN6KjS5EEeReQosspEyZtMg6MnN87X7UPf1WqkE8gPXaPeK1s3Kh00NNR14zFh';

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: PaymentScreen(),
    );
  }
}
