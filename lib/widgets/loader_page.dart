import 'package:flutter/material.dart';
import 'package:maxplug/widgets/general_loader.dart';

class LoaderPage extends StatelessWidget {
  final Widget child;
  final bool busy;
  final String? loadingText;
  final Function()? onCancel;

  const LoaderPage({
    super.key,
    required this.child,
    required this.busy,
    this.loadingText,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (busy && onCancel != null) {
          onCancel!();
        }
        return !busy;
      },
      child: SizedBox(
        height: double.infinity,
        width: double.infinity,
        child: Stack(
          children: [
            SizedBox(
              height: double.infinity,
              width: double.infinity,
              child: child,
            ),
            busy
                ? LoadingOverlay(
                  loadingText: loadingText ?? "Loading, please wait a minute",
                )
                : const SizedBox(),
          ],
        ),
      ),
    );
  }
}
