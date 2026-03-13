// lib/core/errors/exceptions.dart

class AggregateDrawException implements Exception {
  final String leg1Id;
  final String leg2Id;

  AggregateDrawException({
    required this.leg1Id,
    required this.leg2Id,
  });

  @override
  String toString() {
    return 'AggregateDrawException: Aggregate score is level. Needs forced manual winner resolution. Leg1: $leg1Id, Leg2: $leg2Id';
  }
}

class DatabaseException implements Exception {
  final String message;
  DatabaseException(this.message);

  @override
  String toString() => 'DatabaseException: $message';
}
