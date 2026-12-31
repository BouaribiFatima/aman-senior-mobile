class AppException implements Exception {
  const AppException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const {},
  });

  final String message; // texte lisible, affichable à l'utilisateur
  final int? statusCode;
  final Map<String, String> fieldErrors;

  @override
  String toString() => 'AppException($statusCode): $message';
}
