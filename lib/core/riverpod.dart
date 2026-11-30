/// Matikan retry otomatis Riverpod 3: kegagalan ditampilkan lewat ErrorRetry
/// dan pengguna yang memutuskan untuk mencoba lagi.
Duration? noRetry(int retryCount, Object error) => null;
