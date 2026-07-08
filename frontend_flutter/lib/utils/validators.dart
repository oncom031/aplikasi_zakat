class Validators {
  // Name validator
  static String? name(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nama wajib diisi';
    }
    if (value.length < 3) {
      return 'Nama minimal 3 karakter';
    }
    return null;
  }

  // Phone validator
  static String? phone(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    
    // Remove spaces and dashes
    final cleaned = value.replaceAll(RegExp(r'[\s-]'), '');
    
    if (!cleaned.startsWith('08')) {
      return 'No. HP harus dimulai dengan 08';
    }
    
    if (cleaned.length < 10 || cleaned.length > 15) {
      return 'No. HP harus 10-15 digit';
    }
    
    if (!RegExp(r'^[0-9]+$').hasMatch(cleaned)) {
      return 'No. HP hanya boleh angka';
    }
    
    return null;
  }

  // NIK validator (optional)
  static String? nik(String? value) {
    if (value == null || value.isEmpty) {
      return null; // NIK is optional
    }
    
    if (value.length != 16) {
      return 'NIK harus 16 digit';
    }
    
    if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
      return 'NIK hanya boleh angka';
    }
    
    return null;
  }

  // Address validator
  static String? address(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    if (value.length < 10) {
      return 'Alamat minimal 10 karakter';
    }
    return null;
  }

  // Number of people validator
  static String? numberOfPeople(String? value) {
    if (value == null || value.isEmpty) {
      return 'Jumlah jiwa wajib diisi';
    }
    
    final number = int.tryParse(value);
    if (number == null) {
      return 'Harus berupa angka';
    }
    
    if (number < 1) {
      return 'Minimal 1 jiwa';
    }
    
    if (number > 100) {
      return 'Maksimal 100 jiwa';
    }
    
    return null;
  }

  // Amount rice validator
  static String? amountRice(String? value, {required bool isRequired}) {
    if (!isRequired && (value == null || value.isEmpty)) {
      return null;
    }
    
    if (isRequired && (value == null || value.isEmpty)) {
      return 'Jumlah beras wajib diisi';
    }
    
    final number = double.tryParse(value!);
    if (number == null) {
      return 'Harus berupa angka';
    }
    
    if (number < 0.1) {
      return 'Minimal 0.1 kg';
    }
    
    return null;
  }

  // Amount money validator
  static String? amountMoney(String? value, {required bool isRequired}) {
    if (!isRequired && (value == null || value.isEmpty)) {
      return null;
    }
    
    if (isRequired && (value == null || value.isEmpty)) {
      return 'Jumlah uang wajib diisi';
    }
    
    final number = double.tryParse(value!);
    if (number == null) {
      return 'Harus berupa angka';
    }
    
    if (number < 1000) {
      return 'Minimal Rp 1,000';
    }
    
    return null;
  }

  // Notes validator (optional)
  static String? notes(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Notes is optional
    }
    
    if (value.length > 500) {
      return 'Keterangan maksimal 500 karakter';
    }
    
    return null;
  }

  // Generic required validator
  static String? required(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName wajib diisi';
    }
    return null;
  }
}
