import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Plan {
  final String id;
  final String name;
  final double price;
  final int durationInMonths;
  final List<String> features;
  final bool isPopular;

  Plan({
    required this.id,
    required this.name,
    required this.price,
    required this.durationInMonths,
    required this.features,
    this.isPopular = false,
  });
}

class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  final List<Plan> _plans = [
    Plan(
      id: '1',
      name: 'Monthly Plan',
      price: 1999,
      durationInMonths: 1,
      features: [
        'Access to all gym equipment',
        'Locker facility',
        'Free Wi-Fi',
      ],
    ),
    Plan(
      id: '2',
      name: '3-Month Plan',
      price: 4999,
      durationInMonths: 3,
      features: [
        'All Monthly benefits',
        '1 Free Personal Training Session',
        '10% off on supplements',
      ],
      isPopular: true,
    ),
    Plan(
      id: '3',
      name: '6-Month Plan',
      price: 8999,
      durationInMonths: 6,
      features: [
        'All 3-Month benefits',
        '3 Free Personal Training Sessions',
        '15% off on supplements',
        'Free Body Analysis',
      ],
    ),
    Plan(
      id: '4',
      name: 'Annual Plan',
      price: 15999,
      durationInMonths: 12,
      features: [
        'All 6-Month benefits',
        '6 Free Personal Training Sessions',
        '20% off on supplements',
        'Free Gym Merchandise',
        'Priority Booking',
      ],
    ),
  ];

  final bool _isAdmin = true; // This should come from your auth state

  void _editPlan(Plan plan, {bool isNew = false}) {
    final nameController = TextEditingController(text: isNew ? '' : plan.name);
    final priceController = TextEditingController(
        text: isNew ? '' : plan.price.toStringAsFixed(0));
    final durationController = TextEditingController(
        text: isNew ? '' : plan.durationInMonths.toString());
    final featuresController = TextEditingController(
        text: isNew ? '' : plan.features.join('\n'));
    var isPopularController = isNew ? false : plan.isPopular;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(isNew ? 'Add New Plan' : 'Edit Plan'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Plan Name'),
                ),
                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(
                      labelText: 'Price', prefixText: '₹ '),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: durationController,
                  decoration: const InputDecoration(
                      labelText: 'Duration (in months)'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                const Text('Features (one per line)'),
                const SizedBox(height: 8),
                TextField(
                  controller: featuresController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Enter one feature per line',
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Checkbox(
                      value: isPopularController,
                      onChanged: (value) {
                        setState(() {
                          isPopularController = value ?? false;
                        });
                      },
                    ),
                    const Text('Mark as Popular'),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final features = featuresController.text
                    .split('\n')
                    .where((f) => f.trim().isNotEmpty)
                    .toList();

                if (nameController.text.isEmpty ||
                    priceController.text.isEmpty ||
                    durationController.text.isEmpty ||
                    features.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Please fill all fields')),
                  );
                  return;
                }

                final updatedPlan = Plan(
                  id: isNew ? DateTime.now().toString() : plan.id,
                  name: nameController.text,
                  price: double.tryParse(priceController.text) ?? 0,
                  durationInMonths: int.tryParse(durationController.text) ?? 1,
                  features: features,
                  isPopular: isPopularController,
                );

                setState(() {
                  if (isNew) {
                    _plans.add(updatedPlan);
                  } else {
                    final index = _plans.indexWhere((p) => p.id == plan.id);
                    if (index != -1) {
                      _plans[index] = updatedPlan;
                    }
                  }
                });

                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(
                          'Plan ${isNew ? 'added' : 'updated'} successfully')),
                );
              },
              child: Text(isNew ? 'Add' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _deletePlan(String planId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Plan'),
        content: const Text('Are you sure you want to delete this plan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _plans.removeWhere((plan) => plan.id == planId);
              });
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Plan deleted')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      symbol: '₹',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black,
              Color(0xFF1A0000), // Deep red
              Colors.black,
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Column(
          children: [
            AppBar(
              title: const Text(
                'Membership Plans',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.white),
              actions: [
                if (_isAdmin)
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => _editPlan(
                      Plan(
                        id: '',
                        name: '',
                        price: 0,
                        durationInMonths: 1,
                        features: [],
                      ),
                      isNew: true,
                    ),
                    tooltip: 'Add New Plan',
                  ),
              ],
            ),
            Expanded(
              child: _plans.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'No plans available',
                            style: TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 16),
                          if (_isAdmin)
                            ElevatedButton.icon(
                              onPressed: () => _editPlan(
                                Plan(
                                  id: '',
                                  name: '',
                                  price: 0,
                                  durationInMonths: 1,
                                  features: [],
                                ),
                                isNew: true,
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red[900],
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.add),
                              label: const Text('Add Your First Plan'),
                            ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _plans.length,
                      itemBuilder: (ctx, index) {
                        final plan = _plans[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.red[900]!.withOpacity(0.3),
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.5),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.red[900]!.withOpacity(0.3),
                                    width: 1,
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                    if (plan.isPopular)
                                      Positioned(
                                        top: 16,
                                        right: 16,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.red[900],
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: const Text(
                                            'POPULAR',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    Padding(
                                      padding: const EdgeInsets.all(20),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                plan.name,
                                                style: const TextStyle(
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              Text(
                                                '${plan.durationInMonths} ${plan.durationInMonths > 1 ? 'Months' : 'Month'}',
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  color: Colors.grey[400],
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            currencyFormat.format(plan.price),
                                            style: TextStyle(
                                              fontSize: 28,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.red[400],
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          Divider(
                                            color: Colors.grey[800],
                                            height: 1,
                                          ),
                                          const SizedBox(height: 16),
                                          ...plan.features.map((feature) => Padding(
                                                padding: const EdgeInsets.only(bottom: 8.0),
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Icon(
                                                      Icons.check_circle,
                                                      size: 18,
                                                      color: Colors.red[400],
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Expanded(
                                                      child: Text(
                                                        feature,
                                                        style: const TextStyle(
                                                          color: Colors.white70,
                                                          fontSize: 15,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              )),
                                          const SizedBox(height: 16),
                                          SizedBox(
                                            width: double.infinity,
                                            child: ElevatedButton(
                                              onPressed: () {
                                                // Handle plan selection
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.red[900],
                                                padding: const EdgeInsets.symmetric(vertical: 16),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                              ),
                                              child: const Text(
                                                'Choose Plan',
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                          if (_isAdmin) ...[
                                            const SizedBox(height: 12),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: OutlinedButton.icon(
                                                    onPressed: () => _editPlan(plan),
                                                    icon: const Icon(Icons.edit, size: 18),
                                                    label: const Text('Edit'),
                                                    style: OutlinedButton.styleFrom(
                                                      foregroundColor: Colors.white,
                                                      side: BorderSide(color: Colors.grey[700]!),
                                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: OutlinedButton.icon(
                                                    onPressed: () => _deletePlan(plan.id),
                                                    icon: const Icon(Icons.delete, size: 18),
                                                    label: const Text('Delete'),
                                                    style: OutlinedButton.styleFrom(
                                                      foregroundColor: Colors.red[400],
                                                      side: BorderSide(color: Colors.red[900]!),
                                                      padding: const EdgeInsets.symmetric(vertical: 12),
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
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
