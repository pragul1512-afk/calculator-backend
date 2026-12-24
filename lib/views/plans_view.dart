import 'package:flutter/material.dart';
import '../services/payment_service.dart';

class PlansView extends StatefulWidget {
  const PlansView({super.key});
  @override
  State<PlansView> createState() => _PlansViewState();
}
class _PlansViewState extends State<PlansView> {
  bool loading = false;
  Future<void> subscribeBasic() async {
    setState(() => loading = true);
    try { await PaymentService.createCheckoutSession(); }
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', '')))); }
    finally { if (mounted) setState(() => loading = false); }
  }
  Widget planCard({required String name, required String price, required String description, required List<String> features, required IconData icon, required bool enabled, bool popular = false}) {
    return Card(margin: const EdgeInsets.only(bottom: 16), elevation: 3, child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, size: 32, color: Colors.deepPurple), const SizedBox(width: 12), Expanded(child: Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))), if (popular) const Chip(label: Text('POPULAR'))]),
      const SizedBox(height: 12), Text(price, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)), const SizedBox(height: 6), Text(description), const SizedBox(height: 12),
      ...features.map((f) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [const Icon(Icons.check_circle, size: 19, color: Colors.green), const SizedBox(width: 8), Expanded(child: Text(f))]))),
      const SizedBox(height: 16), SizedBox(width: double.infinity, child: ElevatedButton(onPressed: enabled && !loading ? subscribeBasic : null, child: Text(loading && enabled ? 'Opening Stripe...' : enabled ? 'Subscribe' : 'Coming Soon'))),
    ])));
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Subscription Plans')), body: ListView(padding: const EdgeInsets.all(16), children: [
    planCard(name: 'Free Plan', price: '\$0 / month', description: 'Basic calculator access.', icon: Icons.person_outline, enabled: false, features: const ['Calculator', 'Calculation history', 'User account']),
    planCard(name: 'Basic Plan', price: '\$0 / month', description: 'Current Stripe test subscription.', icon: Icons.workspace_premium, enabled: true, popular: true, features: const ['Everything in Free', 'Active subscription status', 'Stripe subscription']),
    planCard(name: 'Pro Plan', price: 'Coming soon', description: 'Premium features will be added later.', icon: Icons.star, enabled: false, features: const ['Advanced calculator features', 'Premium tools', 'Priority features']),
  ]));
}
