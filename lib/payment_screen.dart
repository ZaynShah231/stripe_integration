import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'package:hive/hive.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final TextEditingController amountController = TextEditingController();
  final Box paymentsBox = Hive.box('payments');
  bool loading = false;

  Future<void> payNow() async {
    try {
      setState(() => loading = true);

      final int amount = int.parse(amountController.text) * 100;

      final response = await http.post(
        Uri.parse("http://192.168.0.146:4242/create-payment-intent"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"amount": amount}),
      );

      final data = jsonDecode(response.body);

      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: data['clientSecret'],
          merchantDisplayName: "Hive Stripe Test",
        ),
      );

      await Stripe.instance.presentPaymentSheet();

      paymentsBox.add({
        "amount": amount / 100,
        "status": "success",
        "time": DateTime.now().toIso8601String(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Payment Successful")),
      );
    } catch (e) {
      paymentsBox.add({
        "amount": amountController.text,
        "status": "failed",
        "time": DateTime.now().toIso8601String(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Payment Failed: $e")),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Stripe Test Payment")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Amount (USD)",
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : payNow,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text("Pay Now"),
            ),
          ],
        ),
      ),
    );
  }
}
