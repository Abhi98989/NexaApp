class NetworkException implements Exception {
  final String message;
  final int? statusCode;

  const NetworkException(this.message, {this.statusCode});

  factory NetworkException.fromStatusCode(int statusCode, String rawBody) {
    switch (statusCode) {
      case 400:
        return NetworkException('Bad request: Invalid data submitted.', statusCode: 400);
      case 401:
        return NetworkException('Unauthorized: Invalid login credentials or session expired.', statusCode: 401);
      case 403:
        return NetworkException('Forbidden: You do not have permission to perform this action.', statusCode: 403);
      case 404:
        return NetworkException('Resource not found on server.', statusCode: 404);
      case 429:
        return NetworkException('Too many requests: Please wait a moment before trying again.', statusCode: 429);
      case 500:
      case 502:
      case 503:
        return NetworkException('Server error: Our servers are currently experiencing issues.', statusCode: statusCode);
      default:
        return NetworkException('HTTP Error $statusCode: $rawBody', statusCode: statusCode);
    }
  }

  static bool isConnectivityError(Object error) {
    if (error is NetworkException && error.statusCode != null) {
      return false;
    }
    final lower = error.toString().toLowerCase();
    return lower.contains('socketexception') ||
        lower.contains('no internet') ||
        lower.contains('timeout') ||
        lower.contains('failed host lookup') ||
        lower.contains('clientexception') ||
        lower.contains('connection closed') ||
        lower.contains('connection refused') ||
        lower.contains('network is unreachable') ||
        lower.contains('network error');
  }

  @override
  String toString() => message;
}
