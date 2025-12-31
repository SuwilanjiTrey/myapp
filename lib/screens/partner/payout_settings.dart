import 'package:flutter/material.dart';
import 'package:myapp/services/mock_property.dart';

class PayoutSettingsScreen extends StatefulWidget {
  final String token;
  const PayoutSettingsScreen({super.key, required this.token});

  @override
  State<PayoutSettingsScreen> createState() => _PayoutSettingsScreenState();
}

class _PayoutSettingsScreenState extends State<PayoutSettingsScreen> {
  late Future<PayoutSettings> _settingsFuture;
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _bankController;
  late TextEditingController _holderController;
  late TextEditingController _accountController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _settingsFuture = Properties.getPayoutSettings(widget.token);
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await _settingsFuture;
    setState(() {
      _bankController = TextEditingController(text: settings.bankName);
      _holderController = TextEditingController(text: settings.accountHolderName);
      _accountController = TextEditingController(text: settings.accountNumber);
    });
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await Properties.updatePayoutSettings(widget.token, PayoutSettings(
        bankName: _bankController.text,
        accountHolderName: _holderController.text,
        accountNumber: _accountController.text,
      ));
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings Saved!'), backgroundColor: Colors.green));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payout Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(controller: _bankController, decoration: const InputDecoration(labelText: 'Bank Name'), validator: (v) => v!.isEmpty ? 'Required' : null),
              TextFormField(controller: _holderController, decoration: const InputDecoration(labelText: 'Account Holder Name'), validator: (v) => v!.isEmpty ? 'Required' : null),
              TextFormField(controller: _accountController, decoration: const InputDecoration(labelText: 'Account Number'), validator: (v) => v!.isEmpty ? 'Required' : null),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveSettings,
                child: _isLoading ? const CircularProgressIndicator() : const Text('Save Settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}