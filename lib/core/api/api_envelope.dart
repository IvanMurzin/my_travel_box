class ApiEnvelope<T> {
  const ApiEnvelope({
    required this.data,
    required this.error,
    required this.meta,
  });

  final T? data;
  final ApiError? error;
  final ApiMeta? meta;

  bool get hasError => error != null;

  factory ApiEnvelope.fromJson(
    Map<String, dynamic> json,
    T? Function(Object? value) dataMapper,
  ) {
    final data = dataMapper(json['data']);
    final errorRaw = json['error'];
    final metaRaw = json['meta'];

    return ApiEnvelope(
      data: data,
      error: errorRaw is Map<String, dynamic>
          ? ApiError.fromJson(errorRaw)
          : null,
      meta: metaRaw is Map<String, dynamic> ? ApiMeta.fromJson(metaRaw) : null,
    );
  }

  Map<String, dynamic> toJson(Object? Function(T? value) dataMapper) {
    return {
      'data': dataMapper(data),
      'error': error?.toJson(),
      'meta': meta?.toJson(),
    };
  }
}

class ApiError {
  const ApiError({required this.code, required this.message});

  final String code;
  final String message;

  factory ApiError.fromJson(Map<String, dynamic> json) {
    return ApiError(
      code: json['code']?.toString() ?? 'unexpected',
      message: json['message']?.toString() ?? 'Unexpected error',
    );
  }

  Map<String, dynamic> toJson() {
    return {'code': code, 'message': message};
  }
}

class ApiMeta {
  const ApiMeta({
    required this.requestId,
    required this.nextCursor,
    required this.extra,
  });

  final String? requestId;
  final String? nextCursor;
  final Map<String, Object?> extra;

  factory ApiMeta.fromJson(Map<String, dynamic> json) {
    final extra = <String, Object?>{};
    for (final entry in json.entries) {
      if (entry.key == 'requestId' || entry.key == 'nextCursor') {
        continue;
      }
      extra[entry.key] = entry.value;
    }

    return ApiMeta(
      requestId: json['requestId']?.toString(),
      nextCursor: json['nextCursor']?.toString(),
      extra: extra,
    );
  }

  Map<String, dynamic> toJson() {
    return {'requestId': requestId, 'nextCursor': nextCursor, ...extra};
  }
}
