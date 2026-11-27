class ApiResponse<T> {
  const ApiResponse.success(this.data) : error = null;
  const ApiResponse.failure(this.error) : data = null;

  final T? data;
  final String? error;

  bool get isSuccess => error == null;
}
