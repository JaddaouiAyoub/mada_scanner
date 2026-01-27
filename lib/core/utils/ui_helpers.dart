import 'package:flutter/material.dart';
import 'package:doc_scanner/core/errors/exceptions.dart';

class UIHelpers {
  static void showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  static void showError(BuildContext context, AppException exception) {
    String message = exception.message;

    // Customize user-friendly messages based on exception type
    if (exception is CameraException) {
      message = 'Camera Error: $message';
    } else if (exception is PermissionException) {
      message =
          'Permission Denied: $message. Please enable permissions in settings.';
    } else if (exception is StorageException) {
      message = 'Storage Error: $message';
    } else if (exception is PdfGenerationException) {
      message = 'PDF Error: $message';
    }

    showSnackBar(context, message, isError: true);
  }

  static void showDialogError(
    BuildContext context,
    String title,
    String message,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
