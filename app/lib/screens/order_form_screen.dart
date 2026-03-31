import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order_model.dart';
import '../providers/order_provider.dart';
import '../utils/theme.dart';

class OrderFormScreen extends StatefulWidget {
  final Order? orderToEdit;

  const OrderFormScreen({Key? key, this.orderToEdit}) : super(key: key);

  @override
  State<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends State<OrderFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _notesController;

  String _selectedCoffee = 'Espresso';
  int _quantity = 1;
  String _selectedStatus = 'Pending';

  final List<String> _coffeeOptions = [
    'Espresso',
    'Americano',
    'Latte',
    'Cappuccino',
    'Macchiato',
    'Mocha',
  ];

  final List<String> _statusOptions = ['Pending', 'Brewing', 'Completed'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.orderToEdit?.customerName ?? '',
    );
    _notesController = TextEditingController(
      text: widget.orderToEdit?.notes ?? '',
    );

    if (widget.orderToEdit != null) {
      _selectedCoffee = widget.orderToEdit!.coffeeType;
      _quantity = widget.orderToEdit!.quantity;
      _selectedStatus = widget.orderToEdit!.status;

      if (!_coffeeOptions.contains(_selectedCoffee)) {
        _coffeeOptions.add(_selectedCoffee);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final order = Order(
        id: widget.orderToEdit?.id,
        customerName: _nameController.text.trim(),
        coffeeType: _selectedCoffee,
        quantity: _quantity,
        notes: _notesController.text.trim(),
        status: _selectedStatus,
      );

      try {
        if (widget.orderToEdit == null) {
          await context.read<OrderProvider>().addOrder(order);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Order placed successfully! ☕')),
            );
          }
        } else {
          await context.read<OrderProvider>().updateOrder(order);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Order updated successfully! ✨')),
            );
          }
        }
        if (mounted)
          Navigator.pop(context, true); // Return true indicating success
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: \$e'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.orderToEdit != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Order' : 'New Order')),
      body: Consumer<OrderProvider>(
        builder: (context, provider, child) {
          return Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Customer Details',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Customer Name',
                          hintText: 'E.g., Budi',
                          prefixIcon: Icon(
                            Icons.person_outline,
                            color: AppTheme.espresso,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a name';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 32),
                      Text(
                        'Order Info',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),

                      DropdownButtonFormField<String>(
                        value: _selectedCoffee,
                        decoration: const InputDecoration(
                          labelText: 'Coffee Type',
                          prefixIcon: Icon(
                            Icons.coffee,
                            color: AppTheme.espresso,
                          ),
                        ),
                        items: _coffeeOptions.map((coffee) {
                          return DropdownMenuItem(
                            value: coffee,
                            child: Text(coffee),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null)
                            setState(() => _selectedCoffee = val);
                        },
                      ),

                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Quantity',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: AppTheme.cream,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  onPressed: () {
                                    if (_quantity > 1)
                                      setState(() => _quantity--);
                                  },
                                  icon: const Icon(
                                    Icons.remove,
                                    color: AppTheme.espresso,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0,
                                  ),
                                  child: Text(
                                    '\$_quantity',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    if (_quantity < 99)
                                      setState(() => _quantity++);
                                  },
                                  icon: const Icon(
                                    Icons.add,
                                    color: AppTheme.espresso,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _notesController,
                        decoration: const InputDecoration(
                          labelText: 'Special Notes (Optional)',
                          hintText: 'Less sugar, extra hot, etc.',
                          prefixIcon: Icon(
                            Icons.edit_note,
                            color: AppTheme.espresso,
                          ),
                        ),
                        maxLines: 2,
                      ),

                      if (isEditing) ...[
                        const SizedBox(height: 32),
                        Text(
                          'Order Status',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _selectedStatus,
                          decoration: const InputDecoration(
                            labelText: 'Status',
                            prefixIcon: Icon(
                              Icons.local_shipping_outlined,
                              color: AppTheme.espresso,
                            ),
                          ),
                          items: _statusOptions.map((status) {
                            return DropdownMenuItem(
                              value: status,
                              child: Text(status),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null)
                              setState(() => _selectedStatus = val);
                          },
                        ),
                      ],

                      const SizedBox(height: 48),
                      ElevatedButton(
                        onPressed: provider.isLoading ? null : _submitForm,
                        child: Text(isEditing ? 'Update Order' : 'Place Order'),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
              if (provider.isLoading)
                Container(
                  color: Colors.black.withOpacity(0.3),
                  child: const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppTheme.caramel,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
