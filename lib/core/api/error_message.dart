import 'api_exception.dart';

String errorMessage(ApiException error) => switch (error) {
  NoConnectionException() => 'No connection',
  UnauthorizedException() => 'Sign-in rejected',
  NotFoundException() => 'Not found on the server',
  ServerException(:final status) => 'Server error ($status)',
  BadResponseException(:final detail) => 'Could not read the response: $detail',
};
