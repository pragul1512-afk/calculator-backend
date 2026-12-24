import 'package:flutter/material.dart';
import '../services/payment_service.dart';

class PlansView extends StatefulWidget {
  const PlansView({super.key});
  @override
  State<PlansView> createState() => _PlansViewState();
}

class _PlansViewState extends State<PlansView> {
  String? loadingPlan;

  Future<void> subscribe(String plan) async {
    if (plan == 'free') {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Free Plan is already available to you.')),
        );
      }
      return;
    }

    setState(() => loadingPlan = plan);
    try {
      await PaymentService.createCheckoutSession(plan: plan);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => loadingPlan = null);
    }
  }

  Widget planCard({
    required String name,
    required String price,
    required String description,
    required List<String> features,
    required IconData icon,
    required String plan,
    required bool enabled,
    bool popular = false,
  }) {
    final loading = loadingPlan == plan;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, size: 32, color: Colors.deepPurple),
              const SizedBox(width: 12),
              Expanded(child: Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
              if (popular) const Chip(label: Text('POPULAR')),
            ]),
            const SizedBox(height: 12),
            Text(price, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(description),
            const SizedBox(height: 12),
            ...features.map((feature) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                const Icon(Icons.check_circle, size: 19, color: Colors.green),
                const SizedBox(width: 8),
                Expanded(child: Text(feature)),
              ]),
            )),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: enabled && !loading ? () => subscribe(plan) : null,
                child: Text(
                  loading ? 'Opening Stripe...' : plan == 'free' ? 'Current Free Plan' : 'Subscribe to $name',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Subscription Plans')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          planCard(
            name: 'Free Plan',
            price: r'$0 / month',
            description: 'Free access for every user.',
            icon: Icons.person_outline,
            plan: 'free',
            enabled: true,
            features: const ['Calculator', 'Calculation history', 'User account'],
          ),
          planCard(
            name: 'Basic Plan',
            price: r'$0 / month',
            description: 'Free Stripe subscription for testing.',
            icon: Icons.workspace_premium,
            plan: 'basic',
            enabled: true,
            popular: true,
            features: const ['Everything in Free', 'Active subscription status', 'Stripe subscription'],
          ),
          planCard(
            name: 'Pro Plan',
            price: r'$0 / month',
            description: 'Free Stripe subscription for testing.',
            icon: Icons.star,
            plan: 'pro',
            enabled: true,
            features: const ['Everything in Basic', 'Advanced calculator features', 'Premium tools', 'Priority features'],
          ),
        ],
      ),
    );
  }
}
