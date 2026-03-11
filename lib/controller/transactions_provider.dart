import 'package:flutter/material.dart';
import 'package:money_tracker/model/transaction.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TransactionsProvider extends ChangeNotifier {
  final List<Transaction> _transactions = [];
  bool _loadedData = false;

  List<Transaction> getTransactions() {
    return [..._transactions];
  }

  void saveTransactions() async {
    SharedPreferences saver =
        await SharedPreferences.getInstance();

    await saver.clear();

    int index = 0;
    for (Transaction transaction in _transactions) {
      List<String> datos = [];
      datos.add(transaction.type.toString());
      datos.add(transaction.amount.toString());
      datos.add(transaction.description);

      await saver.setStringList("Transaction$index", datos);

      index++;
    }

    await saver.setInt("nTransactions", index);
  }

  void loadTransactions() async {
    if (_loadedData) return;

    SharedPreferences loader =
        await SharedPreferences.getInstance();

    int iteraciones = loader.getInt("nTransactions") ?? 0;

    for (int i = 0; i < iteraciones; i++) {
      List valores = loader.getStringList("Transaction$i")!;

      TransactionType tipo;
      if (valores[0] == "TransactionType.income") {
        tipo = TransactionType.income;
      } else if (valores[0] == "TransactionType.expense") {
        tipo = TransactionType.expense;
      } else {
        tipo = TransactionType.invariable;
      }

      addTransaction(
        Transaction(
          type: tipo,
          amount: double.parse(valores[1]),
          description: valores[2],
        ),
      );
    }

    _loadedData = true;
  }

  void addTransaction(Transaction transaction) {
    _transactions.add(transaction);
    notifyListeners();
    saveTransactions();
  }

  Transaction removeTransaction(Transaction transaction) {
    _transactions.remove(transaction);
    notifyListeners();
    saveTransactions();
    return transaction;
  }

  double getIncomes() {
    double totalIncomes = 0;
    for (var transaccion in _transactions) {
      if (transaccion.type == TransactionType.income) {
        totalIncomes += transaccion.amount;
      }
    }
    return totalIncomes;
  }

  double getExpenses() {
    double totalExpenses = 0;
    for (var transaccion in _transactions) {
      if (transaccion.type == TransactionType.expense) {
        totalExpenses += transaccion.amount;
      }
    }
    return totalExpenses;
  }

  double getBalance() {
    return getIncomes() - getExpenses();
  }
}
