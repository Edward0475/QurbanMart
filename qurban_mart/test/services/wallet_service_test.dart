import 'package:flutter_test/flutter_test.dart';
import 'package:qurban_mart/services/wallet_service.dart';

void main() {
  test('WalletService.validateTopUpAmount rejects non-positive amounts', () {
    expect(() => WalletService.validateTopUpAmount(0), throwsArgumentError);
    expect(() => WalletService.validateTopUpAmount(-50000), throwsArgumentError);
    expect(() => WalletService.validateTopUpAmount(100000), returnsNormally);
  });
}
