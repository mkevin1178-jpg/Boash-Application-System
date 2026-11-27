import '../../../../core/error/failure.dart';
import '../../../../core/json_parser.dart';
import '../datasources/finance_remote_ds.dart';
import '../models/finance_model.dart';

/// Status izin input KRS dari data Finance.
///
/// [granted] berasal dari field izin eksplisit atau dari pembayaran tidak
/// dihapus pada term aktif. [unverifiable] tidak pernah membuka KRS.
enum KrsAccessStatus { granted, pending, notGranted, unverifiable }

/// Hasil pemeriksaan izin KRS untuk satu NPM.
///
/// Aturan lengkap ada di [FinanceRepositoryImpl.checkKrsAccess]. Pesan
/// [deniedMessage] dipakai bersama oleh badge dan dialog agar tidak ada
/// narasi yang berbeda antarlayar.
class KrsAccess {
  const KrsAccess({required this.status, required this.message});

  KrsAccess.unverifiable(String message)
    : this(status: KrsAccessStatus.unverifiable, message: message);

  static const String deniedMessage =
      'Akses pengisian KRS belum diberikan oleh bagian Finance. Pastikan '
      'pembayaran term aktif sudah tercatat atau hubungi administrasi kampus.';
  static const String pendingMessage =
      'Izin pengisian KRS sedang menunggu persetujuan bagian Finance.';
  static const String missingFieldMessage =
      'API Finance belum menyediakan field status persetujuan/input KRS '
      'maupun term aktif yang dapat dipakai untuk verifikasi.';

  final KrsAccessStatus status;
  final String message;

  bool get canInputKrs => status == KrsAccessStatus.granted;
}

abstract class FinanceRepository {
  Future<List<FinancePayment>> fetchByNpm(String npm);

  /// Memeriksa izin KRS khusus untuk [npm].
  /// Kegagalan API tidak pernah menghasilkan akses granted.
  Future<KrsAccess> checkKrsAccess(String npm);
}

class FinanceRepositoryImpl implements FinanceRepository {
  const FinanceRepositoryImpl(this._remote);

  final FinanceRemoteDataSource _remote;

  static const List<String> _permissionTokens = <String>[
    'izin',
    'setuju',
    'persetujuan',
    'approve',
    'approval',
    'permission',
    'granted',
    'allowed',
    'akses',
  ];

  static const List<String> _grantedValues = <String>[
    '1',
    'true',
    'ya',
    'disetujui',
    'setuju',
    'approved',
    'approval',
    'granted',
    'diizinkan',
    'izin',
    'diberikan',
    'allowed',
  ];

  static const List<String> _pendingValues = <String>[
    'pending',
    'menunggu',
    'diproses',
    'process',
    'waiting',
    'inprogress',
  ];

  static const List<String> _deniedValues = <String>[
    '0',
    'false',
    'tidak',
    'belum',
    'ditolak',
    'denied',
    'rejected',
    'tidakdisetujui',
    'tidakdiizinkan',
  ];

  @override
  Future<List<FinancePayment>> fetchByNpm(String npm) async {
    final trimmed = npm.trim();
    if (trimmed.isEmpty) {
      throw const InvalidRequestFailure(
        message: 'NPM tidak tersedia. Data keuangan tidak dapat dimuat.',
      );
    }

    try {
      final records = await _remote.fetchByNpm(trimmed);
      return List<FinancePayment>.unmodifiable(
        records.where((item) => item.npm.trim() == trimmed),
      );
    } on Failure {
      rethrow;
    } catch (error) {
      throw UnknownFailure(cause: error);
    }
  }

  /// Aturan akses KRS (satu-satunya tempat keputusan diambil):
  ///
  /// a. Field izin eksplisit pada record terbaru milik NPM — bila backend
  ///    menyediakannya — tetap menang dan memakai interpretasi lama.
  /// b. Tanpa field izin, akses granted bila ada minimal satu pembayaran yang
  ///    tidak dihapus (`bdeleted` kosong/`0`/`false`) pada term aktif.
  ///    Term aktif diambil dari record finance terbaru NPM itu
  ///    (`thn_akademik` + `semester`). Data nyata `/fin_mhs_payment` untuk NPM
  ///    12523030 memuat `2026/2027` + `ganjil` dengan `bdeleted: "0"` dan
  ///    tidak memiliki field izin sama sekali.
  /// c. Tidak ada record pembayaran milik NPM → [KrsAccessStatus.notGranted].
  ///    Term tidak dapat dibaca → [KrsAccessStatus.unverifiable] (jujur,
  ///    tidak mengarang status akademik/keuangan).
  /// d. Error jaringan/API → [KrsAccessStatus.unverifiable], tidak pernah
  ///    granted.
  ///
  /// **Asumsi:** endpoint `/krs` belum menyediakan `thn_akademik_now` dan
  /// `semester_now` (respons 404 saat pengambilan contoh), jadi term aktif
  /// dipakai dari record finance terbaru. Format `ganjil`/`genap` dinormalkan
  /// ke `1`/`2` bila suatu hari endpoint lain memakai angka.
  /// TODO: idealnya backend menyediakan status izin KRS eksplisit sehingga
  /// tidak perlu menyimpulkan izin dari pembayaran.
  @override
  Future<KrsAccess> checkKrsAccess(String npm) async {
    final trimmed = npm.trim();
    if (trimmed.isEmpty) {
      return KrsAccess.unverifiable(
        'NPM tidak tersedia. Izin KRS tidak dapat diverifikasi.',
      );
    }

    try {
      final rows = await _remote.fetchRawByNpm(trimmed);
      final ownRows = rows
          .where((row) => ApiJson.text(row['npm']).trim() == trimmed)
          .toList(growable: false);

      if (ownRows.isEmpty) {
        return const KrsAccess(
          status: KrsAccessStatus.notGranted,
          message: KrsAccess.deniedMessage,
        );
      }

      ownRows.sort((a, b) => _entryOrder(a).compareTo(_entryOrder(b)));
      final permission = _findPermissionField(ownRows.last);
      if (permission != null) {
        return _interpret(permission.value);
      }

      final activeTerm = _term(ownRows.last);
      if (activeTerm.isEmpty) {
        return KrsAccess.unverifiable(KrsAccess.missingFieldMessage);
      }

      final paidForActiveTerm = ownRows.any(
        (row) => _term(row) == activeTerm && _isNotDeleted(row),
      );
      if (!paidForActiveTerm) {
        return const KrsAccess(
          status: KrsAccessStatus.notGranted,
          message: KrsAccess.deniedMessage,
        );
      }

      return KrsAccess(
        status: KrsAccessStatus.granted,
        message: 'Terdapat pembayaran tidak dihapus untuk term $activeTerm.',
      );
    } on Failure catch (failure) {
      return KrsAccess.unverifiable(
        'Gagal memverifikasi izin KRS: ${failure.message}',
      );
    } catch (error) {
      return KrsAccess.unverifiable('Gagal memverifikasi izin KRS: $error');
    }
  }

  /// Kunci term: `tahun|semester`. Kosong bila salah satu field tidak ada.
  String _term(Map<String, dynamic> row) {
    final year = ApiJson.text(row['thn_akademik']);
    final semester = ApiJson.text(row['semester'])
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '');
    if (year.isEmpty || semester.isEmpty) return '';
    final normalized = switch (semester) {
      'ganjil' || '1' => '1',
      'genap' || '2' => '2',
      _ => semester,
    };
    return '$year|$normalized';
  }

  /// `bdeleted` kosong/`0`/`false` berarti record tidak dihapus.
  bool _isNotDeleted(Map<String, dynamic> row) {
    final value = row['bdeleted'];
    if (value == null) return true;
    if (value is bool) return !value;
    final text = ApiJson.text(value).toLowerCase();
    return text.isEmpty || text == '0' || text == 'false';
  }

  String _entryOrder(Map<String, dynamic> row) {
    final date = ApiJson.text(row['dentry']);
    final id = ApiJson.integer(row['nid']);
    return '$date|${id.toString().padLeft(12, '0')}';
  }

  MapEntry<String, Object?>? _findPermissionField(Map<String, dynamic> row) {
    for (final entry in row.entries) {
      final key = entry.key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
      if (!key.contains('krs')) continue;
      if (!_permissionTokens.any(key.contains)) continue;
      return MapEntry<String, Object?>(entry.key, entry.value);
    }
    return null;
  }

  KrsAccess _interpret(Object? value) {
    if (value is bool) {
      return value
          ? const KrsAccess(
              status: KrsAccessStatus.granted,
              message: 'Izin pengisian KRS telah diberikan bagian Finance.',
            )
          : const KrsAccess(
              status: KrsAccessStatus.notGranted,
              message: KrsAccess.deniedMessage,
            );
    }

    if (value is num) {
      if (value == 1) {
        return const KrsAccess(
          status: KrsAccessStatus.granted,
          message: 'Izin pengisian KRS telah diberikan bagian Finance.',
        );
      }
      if (value == 0) {
        return const KrsAccess(
          status: KrsAccessStatus.notGranted,
          message: KrsAccess.deniedMessage,
        );
      }
      return KrsAccess.unverifiable(KrsAccess.missingFieldMessage);
    }

    final text = ApiJson.text(value)
        .toLowerCase()
        .replaceAll(RegExp(r'[\s_-]+'), '');
    if (text.isEmpty) {
      return KrsAccess.unverifiable(KrsAccess.missingFieldMessage);
    }
    if (_deniedValues.any(text.contains)) {
      return const KrsAccess(
        status: KrsAccessStatus.notGranted,
        message: KrsAccess.deniedMessage,
      );
    }
    if (_pendingValues.any(text.contains)) {
      return const KrsAccess(
        status: KrsAccessStatus.pending,
        message: KrsAccess.pendingMessage,
      );
    }
    if (_grantedValues.any(text.contains)) {
      return const KrsAccess(
        status: KrsAccessStatus.granted,
        message: 'Izin pengisian KRS telah diberikan bagian Finance.',
      );
    }
    return KrsAccess.unverifiable(KrsAccess.missingFieldMessage);
  }
}
