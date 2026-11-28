class ApiResponse<T> {
  const ApiResponse.success(this.data, {this.statusCode}) : error = null;
  const ApiResponse.failure(this.error, {this.statusCode}) : data = null;

  final T? data;
  final String? error;
  final int? statusCode;

  bool get isSuccess => error == null;
  bool get isAuthError => statusCode == 401;
}
