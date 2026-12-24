import 'package:flutter/material.dart';
import '../services/subscription_service.dart';
import 'calculator_view.dart';

class PaymentSuccessView extends StatefulWidget {
  const PaymentSuccessView({super.key});
  @override State<PaymentSuccessView> createState() => _PaymentSuccessViewState();
}
class _PaymentSuccessViewState extends State<PaymentSuccessView> {
  final service = SubscriptionService();
  String plan = 'basic';
  bool loading = true;
  @override void initState() { super.initState(); load(); }
  Future<void> load() async {
    try { final data = await service.getSubscription(); if (mounted) setState(() { plan = data['plan']?.toString() ?? 'basic'; loading = false; }); }
    catch (_) { if (mounted) setState(() => loading = false); }
  }
  @override Widget build(BuildContext context) => Scaffold(body: Center(child: Padding(padding: const EdgeInsets.all(24), child: loading ? const CircularProgressIndicator() : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    const Icon(Icons.check_circle, color: Colors.green, size: 90),
    const SizedBox(height: 20),
    const Text('Subscription Successful!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
    const SizedBox(height: 12),
    Text(plan[0].toUpperCase() + plan.substring(1) + ' Plan is active.', style: const TextStyle(fontSize: 18)),
    const SizedBox(height: 24),
    ElevatedButton(onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const CalculatorView()), (_) => false), child: const Text('Go to Home')),
  ]))));
}
