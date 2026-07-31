import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../main.dart';

class AddressState {
  final String selectedAddress;
  final List<String> savedAddresses;

  AddressState({
    required this.selectedAddress,
    required this.savedAddresses,
  });

  AddressState copyWith({
    String? selectedAddress,
    List<String>? savedAddresses,
  }) {
    return AddressState(
      selectedAddress: selectedAddress ?? this.selectedAddress,
      savedAddresses: savedAddresses ?? this.savedAddresses,
    );
  }
}

class AddressNotifier extends Notifier<AddressState> {
  static const _selectedAddressKey = 'selectedAddress';
  static const _savedAddressesKey = 'savedAddresses';

  @override
  AddressState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final saved = prefs.getStringList(_savedAddressesKey) ?? ['123 Main St, Springfield'];
    final selected = prefs.getString(_selectedAddressKey) ?? saved.first;

    return AddressState(
      selectedAddress: selected,
      savedAddresses: saved,
    );
  }

  Future<void> addAddress(String address) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final newAddresses = [...state.savedAddresses, address];
    await prefs.setStringList(_savedAddressesKey, newAddresses);
    
    // Automatically select the newly added address
    await prefs.setString(_selectedAddressKey, address);
    
    state = state.copyWith(
      savedAddresses: newAddresses,
      selectedAddress: address,
    );
  }

  Future<void> removeAddress(String address) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final newAddresses = state.savedAddresses.where((a) => a != address).toList();
    await prefs.setStringList(_savedAddressesKey, newAddresses);
    
    String selected = state.selectedAddress;
    if (selected == address) {
      selected = newAddresses.isNotEmpty ? newAddresses.first : 'No address selected';
      await prefs.setString(_selectedAddressKey, selected);
    }

    state = state.copyWith(
      savedAddresses: newAddresses,
      selectedAddress: selected,
    );
  }

  Future<void> selectAddress(String address) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_selectedAddressKey, address);
    state = state.copyWith(selectedAddress: address);
  }
}

final addressProvider = NotifierProvider<AddressNotifier, AddressState>(() {
  return AddressNotifier();
});
