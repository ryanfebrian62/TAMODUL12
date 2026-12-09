class Catatan {
  final String id, userId, judul, isi, createdAt;
  final bool isSynced, isDeleted;

  Catatan({
    required this.id,
    required this.userId,
    required this.judul,
    required this.isi,
    required this.createdAt,
    this.isSynced = false,
    this.isDeleted = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'judul': judul,
        'isi': isi,
        'created_at': createdAt,
        'is_synced': isSynced ? 1 : 0,
        'is_deleted': isDeleted ? 1 : 0,
      };

  factory Catatan.fromMap(Map<String, dynamic> m) => Catatan(
        id: m['id'],
        userId: m['user_id'],
        judul: m['judul'],
        isi: m['isi'],
        createdAt: m['created_at'],
        isSynced: m['is_synced'] == 1,
        isDeleted: m['is_deleted'] == 1,
      );

  Map<String, dynamic> toRemote() => {
        'id': id,
        'user_id': userId,
        'judul': judul,
        'isi': isi,
        'created_at': createdAt,
      };

  factory Catatan.fromRemote(Map<String, dynamic> m) => Catatan(
        id: m['id'],
        userId: m['user_id'],
        judul: m['judul'],
        isi: m['isi'],
        createdAt: DateTime.parse(m['created_at']).toUtc().toIso8601String(),
        isSynced: true,
      );
}