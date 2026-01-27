import 'package:dartz/dartz.dart';
import 'exceptions.dart';

/// Type alias for Either with AppException as left type
typedef Result<T> = Either<AppException, T>;
