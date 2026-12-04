import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_client.dart';
import '../models/wallet_model.dart';

class WalletService {
  final SupabaseClient _client;

  WalletService({SupabaseClient? client}) : _client = client ?? supabase;

  String get _userId {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw StateError('Pengguna belum masuk.');
    return uid;
  }

  static void validateTopUpAmount(int amount) {
    if (amount <= 0) {
      throw ArgumentError('Nominal top up harus lebih dari 0.');
    }
  }

  Future<WalletModel> getMyWallet() async {
    final uid = _userId;
    final row = await _client
        .from('wallets')
        .select()
        .eq('user_id', uid)
        .maybeSingle();

    if (row == null) {
      return WalletModel(id: '', userId: uid, balance: 0);
    }
    return WalletModel.fromMap(row);
  }

  Future<List<WalletTransactionModel>> getTransactions() async {
    final uid = _userId;
    final rows = await _client
        .from('wallet_transactions')
        .select()
        .eq('user_id', uid)
        .order('created_at', ascending: false);

    return (rows as List)
        .map(
          (e) => WalletTransactionModel.fromMap(
            Map<String, dynamic>.from(e as Map),
          ),
        )
        .toList();
  }

  Future<void> topUp(int amount) async {
    validateTopUpAmount(amount);
    await _client.rpc(
      'top_up_wallet',
      params: {
        'p_amount': amount,
        'p_description': 'Isi Saldo (Top Up)',
      },
    );
  }
}
