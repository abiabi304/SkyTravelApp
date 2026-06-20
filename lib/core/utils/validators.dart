class AppValidators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final _phone = RegExp(r'^(\+62|62|0)8\d{7,12}$');

  static String? requiredText(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label wajib diisi';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email wajib diisi';
    if (!_email.hasMatch(value.trim())) return 'Format email tidak valid';
    return null;
  }

  static String? indonesianPhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nomor telepon wajib diisi';
    }
    final cleaned = value.replaceAll(RegExp(r'[\s\-()]'), '');
    if (!_phone.hasMatch(cleaned)) {
      return 'Gunakan nomor Indonesia, contoh 081234567890';
    }
    return null;
  }

  static String? passengerName(String? value) {
    final text = value?.trim() ?? '';
    if (text.length < 3) return 'Nama minimal 3 karakter';
    if (text.length > 100) return 'Nama maksimal 100 karakter';
    return null;
  }

  static String? idNumber(String? value) {
    final text = value?.trim() ?? '';
    if (text.length < 6) return 'Nomor identitas minimal 6 karakter';
    if (text.length > 20) return 'Nomor identitas maksimal 20 karakter';
    return null;
  }

  static String? profileName(String? value) {
    if ((value?.trim().length ?? 0) < 2) return 'Nama minimal 2 karakter';
    return null;
  }

  static String? airportCode(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Kode bandara wajib diisi';
    if (text.length != 3) return 'Kode bandara harus 3 karakter';
    return null;
  }

  static String? positivePrice(String? value) {
    final price = num.tryParse(value ?? '');
    if (price == null || price <= 0) return 'Harga harus lebih dari 0';
    return null;
  }
}
