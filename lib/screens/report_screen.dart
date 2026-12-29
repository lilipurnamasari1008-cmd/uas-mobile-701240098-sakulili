import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  String rupiah(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();

    final income = provider.totalIncome;
    final expense = provider.totalExpense;
    final balance = provider.balance;
    final total = income + expense;

    final incomePercent = total > 0 ? income / total : 0.0;
    final expensePercent = total > 0 ? expense / total : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF7EFF5),
      appBar: AppBar(
        title: const Text('Laporan Keuangan'),
        backgroundColor: const Color(0xFF805570),
        foregroundColor: Colors.white,
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.error != null
              ? Center(
                  child: TextButton(
                    onPressed: provider.loadTransactions,
                    child: const Text('Gagal memuat. Coba lagi'),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ringkasan Keuangan',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Pantau kondisi keuanganmu bersama SakuLili.',
                        style: TextStyle(color: Colors.grey),
                      ),

                      const SizedBox(height: 25),

                      reportCard(
                        'Total Pemasukan',
                        rupiah(income),
                        Icons.arrow_downward,
                        Colors.green,
                      ),

                      reportCard(
                        'Total Pengeluaran',
                        rupiah(expense),
                        Icons.arrow_upward,
                        Colors.red,
                      ),

                      reportCard(
                        'Saldo Tabungan',
                        rupiah(balance),
                        Icons.account_balance_wallet,
                        Colors.blue,
                      ),

                      reportCard(
                        'Jumlah Transaksi',
                        '${provider.transactions.length} Transaksi',
                        Icons.receipt_long,
                        Colors.purple,
                      ),

                      const SizedBox(height: 25),

                      const Text(
                        'Grafik Keuangan',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      Card(
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              if (total == 0)
                                const Padding(
                                  padding: EdgeInsets.only(bottom: 15),
                                  child: Text('Belum ada transaksi'),
                                ),

                              Text(
                                'Pemasukan: ${(incomePercent * 100).toStringAsFixed(1)}%',
                              ),

                              const SizedBox(height: 10),

                              LinearProgressIndicator(
                                value: incomePercent,
                                minHeight: 15,
                                color: Colors.green,
                                backgroundColor: Colors.green.shade100,
                              ),

                              const SizedBox(height: 25),

                              Text(
                                'Pengeluaran: ${(expensePercent * 100).toStringAsFixed(1)}%',
                              ),

                              const SizedBox(height: 10),

                              LinearProgressIndicator(
                                value: expensePercent,
                                minHeight: 15,
                                color: Colors.red,
                                backgroundColor: Colors.red.shade100,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      Card(
                        color: const Color(0xFFB784A7),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.lightbulb,
                                color: Colors.orange,
                                size: 35,
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Text(
                                  total == 0
                                      ? 'Mulai catat transaksi pertamamu!'
                                      : balance > 0
                                          ? 'Pertahankan kebiasaan menabungmu!'
                                          : balance == 0
                                              ? 'Pemasukan dan pengeluaranmu seimbang.'
                                              : 'Yuk, kurangi pengeluaranmu!',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget reportCard(
    String title,
    String amount,
    IconData icon,
    Color color,
  ) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(15),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: color.withAlpha(30),
          child: Icon(icon, color: color),
        ),
        title: Text(title),
        subtitle: Text(
          amount,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}