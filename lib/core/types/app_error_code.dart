enum AppErrorCode {
  unauthorized('unauthorized'),
  forbidden('forbidden'),
  notFound('not_found'),
  validation('validation'),
  network('network'),
  server('server'),
  unexpected('unexpected');

  const AppErrorCode(this.value);

  final String value;
}
