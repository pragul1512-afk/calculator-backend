import 'package:flutter/material.dart';
import 'calculator_view.dart';
class PaymentCancelView extends StatelessWidget {
  const PaymentCancelView({super.key});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Payment Cancelled')), body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    const Icon(Icons.cancel, color: Colors.red, size: 80), const SizedBox(height: 20),
    const Text('Subscription Cancelled', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)), const SizedBox(height: 20),
    ElevatedButton(onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const CalculatorView()), (_) => false), child: const Text('Go to Home')),
  ])));
}
