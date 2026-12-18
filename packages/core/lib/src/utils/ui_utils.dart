import 'package:material_ui/material_ui.dart';

void showErrorSnackbar(BuildContext context, {required String message}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
}
