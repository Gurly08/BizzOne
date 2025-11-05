class Attendance {
  final String id;
  final String userId;
  final DateTime date;
  final String? checkIn;
  final String? checkOut;
  final String? status;
  final String? notes;
  final bool isManualCheckout;
  final String? manualCheckoutBy;
  final String? manualCheckoutTime;

  Attendance({
    required this.id,
    required this.userId,
    required this.date,
    this.checkIn,
    this.checkOut,
    this.status,
    this.notes,
    this.isManualCheckout = false,
    this.manualCheckoutBy,
    this.manualCheckoutTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'date': date.millisecondsSinceEpoch,
      'checkIn': checkIn,
      'checkOut': checkOut,
      'status': status,
      'notes': notes,
      'isManualCheckout': isManualCheckout,
      'manualCheckoutBy': manualCheckoutBy,
      'manualCheckoutTime': manualCheckoutTime,
    };
  }

  factory Attendance.fromMap(Map<String, dynamic> map) {
    return Attendance(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      date: DateTime.fromMillisecondsSinceEpoch(map['date']),
      checkIn: map['checkIn'],
      checkOut: map['checkOut'],
      status: map['status'],
      notes: map['notes'],
      isManualCheckout: map['isManualCheckout'] ?? false,
      manualCheckoutBy: map['manualCheckoutBy'],
      manualCheckoutTime: map['manualCheckoutTime'],
    );
  }

  Attendance copyWith({
    String? id,
    String? userId,
    DateTime? date,
    String? checkIn,
    String? checkOut,
    String? status,
    String? notes,
    bool? isManualCheckout,
    String? manualCheckoutBy,
    String? manualCheckoutTime,
  }) {
    return Attendance(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      isManualCheckout: isManualCheckout ?? this.isManualCheckout,
      manualCheckoutBy: manualCheckoutBy ?? this.manualCheckoutBy,
      manualCheckoutTime: manualCheckoutTime ?? this.manualCheckoutTime,
    );
  }

  bool get isPresent => status == 'present' && checkIn != null;
  bool get isAbsent => status != null && status != 'present';
  bool get needsCheckout => isPresent && checkOut == null;

  String get statusText {
    switch (status) {
      case 'present':
        return checkOut != null 
          ? (isManualCheckout ? 'Hadir (Manual Checkout)' : 'Hadir')
          : 'Belum Checkout';
      case 'leave':
        return 'Cuti';
      case 'permission':
        return 'Izin';
      case 'sick':
        return 'Sakit';
      default:
        return 'Belum Absen';
    }
  }
  String get displayCheckOut {
    if (checkOut != null) {
      return isManualCheckout ? '$checkOut (Manual)' : checkOut!;
    }
    return '-';
  }
}

class MonthlySummary {
  final int totalDays;
  final int presentDays;
  final int absentDays;
  final int leaveDays;
  final int permissionDays;
  final int sickDays;

  MonthlySummary({
    required this.totalDays,
    required this.presentDays,
    required this.absentDays,
    required this.leaveDays,
    required this.permissionDays,
    required this.sickDays,
  });

  double get attendancePercentage {
    return totalDays > 0 ? (presentDays / totalDays) * 100 : 0;
  }
}
