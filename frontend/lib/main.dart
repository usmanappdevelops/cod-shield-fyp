import 'package:flutter/material.dart';
import 'models/order_model.dart';
import 'services/api_service.dart';

void main() {
  runApp(const CODShieldApp());
}

class CODShieldApp extends StatelessWidget {
  const CODShieldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'COD-Shield AI',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3B82F6), // Modern Blue
          primary: const Color(0xFF2563EB),
          secondary: const Color(0xFF10B981), // Emerald Green
          background: const Color(0xFFF1F5F9), // Slate 50
        ),
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
          ),
          labelStyle: TextStyle(color: Colors.grey.shade600),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
        ),
      ),
      home: const ModernOrderFormScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ModernOrderFormScreen extends StatefulWidget {
  const ModernOrderFormScreen({super.key});

  @override
  State<ModernOrderFormScreen> createState() => _ModernOrderFormScreenState();
}

class _ModernOrderFormScreenState extends State<ModernOrderFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Input Controllers
  final _nameController = TextEditingController();
  final _totalOrdersController = TextEditingController();
  final _returnsController = TextEditingController();
  final _amountController = TextEditingController();
  final _addressController = TextEditingController();

  int _cityTier = 1;
  bool _isLoading = false;

  RiskPredictionResponse? _result;
  String? _errorMessage;

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _result = null;
      _errorMessage = null;
    });

    try {
      final request = OrderRequest(
        customerName: _nameController.text.trim(),
        totalPreviousOrders: int.parse(_totalOrdersController.text.trim()),
        previousReturns: int.parse(_returnsController.text.trim()),
        orderAmountPkr: int.parse(_amountController.text.trim()),
        addressText: _addressController.text.trim(),
        cityTier: _cityTier,
      );

      final response = await ApiService.predictOrderRisk(request);

      setState(() {
        _result = response;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shield_moon_rounded,
              color: Colors.white,
              size: 28,
            ),
            const SizedBox(width: 10),
            const Text(
              'COD-Shield Pro',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
                color: Colors.white,
              ),
            ),
          ],
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 600,
            ), // Web کے لیے پرفیکٹ سائز
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ہیڈر سیکشن
                const Text(
                  'AI Parcel Risk Analysis',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E293B),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter customer details to audit address and predict return risk.',
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // فارم کارڈ
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Customer Name',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (value) =>
                              value!.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _totalOrdersController,
                                decoration: const InputDecoration(
                                  labelText: 'Total Orders',
                                  prefixIcon: Icon(Icons.shopping_bag_outlined),
                                ),
                                keyboardType: TextInputType.number,
                                validator: (value) =>
                                    value!.isEmpty ? 'Required' : null,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                controller: _returnsController,
                                decoration: const InputDecoration(
                                  labelText: 'Previous Returns',
                                  prefixIcon: Icon(
                                    Icons.keyboard_return_rounded,
                                  ),
                                ),
                                keyboardType: TextInputType.number,
                                validator: (value) =>
                                    value!.isEmpty ? 'Required' : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _amountController,
                          decoration: const InputDecoration(
                            labelText: 'Order Amount (PKR)',
                            prefixIcon: Icon(Icons.payments_outlined),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) =>
                              value!.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<int>(
                          value: _cityTier,
                          decoration: const InputDecoration(
                            labelText: 'City Tier',
                            prefixIcon: Icon(Icons.location_city_outlined),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 1,
                              child: Text('Tier 1 (Major Cities)'),
                            ),
                            DropdownMenuItem(
                              value: 2,
                              child: Text('Tier 2 (Secondary Cities)'),
                            ),
                            DropdownMenuItem(
                              value: 3,
                              child: Text('Tier 3 (Towns/Villages)'),
                            ),
                          ],
                          onChanged: (value) =>
                              setState(() => _cityTier = value!),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _addressController,
                          decoration: InputDecoration(
                            labelText: 'Delivery Address',
                            prefixIcon: const Icon(Icons.map_outlined),
                            helperText: 'Gemini AI will verify this address',
                            helperStyle: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          maxLines: 2,
                          validator: (value) =>
                              value!.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 32),

                        // خوبصورت سبمٹ بٹن
                        SizedBox(
                          height: 55,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _submitForm,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 3,
                                    ),
                                  )
                                : const Text(
                                    'Analyze Risk & Audit Address',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Error Message
                if (_errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red.shade700),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(color: Colors.red.shade700),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Premium Result Card
                if (_result != null)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _result!.isHighRisk
                            ? Colors.red.shade200
                            : Colors.green.shade200,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _result!.isHighRisk
                              ? Colors.red.withOpacity(0.1)
                              : Colors.green.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Order ID: #${_result!.orderId}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // ML Risk Result
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _result!.isHighRisk
                                ? Colors.red.shade50
                                : Colors.green.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _result!.isHighRisk
                                    ? Icons.warning_rounded
                                    : Icons.gpp_good_rounded,
                                color: _result!.isHighRisk
                                    ? Colors.red.shade600
                                    : Colors.green.shade600,
                                size: 32,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'ML Risk Prediction',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: _result!.isHighRisk
                                            ? Colors.red.shade800
                                            : Colors.green.shade800,
                                      ),
                                    ),
                                    Text(
                                      _result!.isHighRisk
                                          ? 'HIGH RETURN RISK'
                                          : 'SAFE FOR DELIVERY',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                        color: _result!.isHighRisk
                                            ? Colors.red.shade700
                                            : Colors.green.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Gemini Address Result
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _result!.isAddressComplete
                                ? Colors.blue.shade50
                                : Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _result!.isAddressComplete
                                    ? Icons.domain_verification_rounded
                                    : Icons.location_off_rounded,
                                color: _result!.isAddressComplete
                                    ? Colors.blue.shade600
                                    : Colors.orange.shade600,
                                size: 32,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Gemini AI Audit',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: _result!.isAddressComplete
                                            ? Colors.blue.shade800
                                            : Colors.orange.shade800,
                                      ),
                                    ),
                                    Text(
                                      _result!.isAddressComplete
                                          ? 'Address is Complete'
                                          : 'Incomplete Address!',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                        color: _result!.isAddressComplete
                                            ? Colors.blue.shade700
                                            : Colors.orange.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
