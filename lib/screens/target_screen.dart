import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/transaction_provider.dart';

class TargetScreen extends StatefulWidget {
  const TargetScreen({super.key});

  @override
  State<TargetScreen> createState() => _TargetScreenState();
}

class _TargetScreenState extends State<TargetScreen> {
  final _targetController = TextEditingController();
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  double _target = 0;
  String _targetName = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTarget();
  }

  @override
  void dispose() {
    _targetController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  String rupiah(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  Future<void> _loadTarget() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      setState(() {
        _target = prefs.getDouble('target_amount') ?? 0;
        _targetName = prefs.getString('target_name') ?? '';
        _targetController.text =
            _target > 0 ? _target.toStringAsFixed(0) : '';
        _nameController.text = _targetName;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memuat target tabungan'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveTarget() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_targetController.text);
    final name = _nameController.text.trim();

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setDouble('target_amount', amount);
      await prefs.setString('target_name', name);

      if (!mounted) return;

      setState(() {
        _target = amount;
        _targetName = name;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Target tabungan berhasil disimpan'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan target'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();

    final balance = provider.balance;

    final progress = _target > 0
        ? (balance / _target).clamp(0.0, 1.0).toDouble()
        : 0.0;

    final remaining = (_target - balance)
        .clamp(0.0, double.infinity)
        .toDouble();

    return Scaffold(
      backgroundColor: const Color(0xFF805570),
      appBar: AppBar(
        title: const Text('Target Tabungan'),
        backgroundColor: const Color(0xFFB784A7),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Wujudkan Impianmu!',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Tentukan target dan mulai menabung.',
                    style: TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 25),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF2563EB),
                          Color(0xFF60A5FA),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.savings,
                          color: Colors.white,
                          size: 60,
                        ),

                        const SizedBox(height: 15),

                        Text(
                          _targetName.isEmpty
                              ? 'Belum Ada Target'
                              : _targetName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 15),

                        Text(
                          rupiah(balance),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Text(
                          'dari ${rupiah(_target)}',
                          style: const TextStyle(
                            color: Colors.white70,
                          ),
                        ),

                        const SizedBox(height: 20),

                        LinearProgressIndicator(
                          value: progress,
                          minHeight: 12,
                          backgroundColor: Colors.white30,
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          '${(progress * 100).toStringAsFixed(1)}% Tercapai',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          _target <= 0
                              ? 'Atur target terlebih dahulu'
                              : progress >= 1
                                  ? 'Selamat! Target tercapai!'
                                  : 'Sisa target: ${rupiah(remaining)}',
                          style: const TextStyle(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  const Text(
                    'Atur Target Tabungan',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Nama Target',
                            hintText: 'Contoh: Beli Laptop',
                            prefixIcon: Icon(Icons.flag),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Nama target wajib diisi';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        TextFormField(
                          controller: _targetController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Nominal Target',
                            prefixText: 'Rp ',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final amount =
                                double.tryParse(value ?? '');

                            if (amount == null ||
                                !amount.isFinite ||
                                amount <= 0) {
                              return 'Masukkan nominal yang valid';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 25),

                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFF2563EB),
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _saveTarget,
                            child: const Text(
                              'Simpan Target',
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}