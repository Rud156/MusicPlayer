import 'package:flutter/material.dart';
import 'package:idk_some_flutter_app/constants/asset_values.dart';
import 'package:idk_some_flutter_app/services/alert_service.dart';
import 'package:toastification/toastification.dart';

sealed class DefaultAlert {
  static Widget build(BuildContext context, ToastificationItem holder, AlertType alertType, String alertTitle) {
    return Stack(
      children: [
        Image(image: const AssetImage(AssetValues.AlertSuccessImage)),
        Row(
          children: [
            const Icon(Icons.check_circle),
            Expanded(child: Text(alertTitle)),
            IconButton(
              onPressed: () {
                toastification.dismissById(holder.id);
              },
              icon: const Icon(Icons.close_rounded, color: Colors.white),
            ),
          ],
        ),
      ],
    );
  }
}
