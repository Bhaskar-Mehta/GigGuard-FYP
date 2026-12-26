import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'theme.dart';

/// Loads data from the API and shows the right thing for each state:
/// a spinner while loading, an error with "Try again", or the data.
/// It also reloads by itself when something is added, edited or deleted.
class ApiLoader<T> extends StatefulWidget {
  final ApiClient api;
  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;
  const ApiLoader({
    super.key,
    required this.api,
    required this.load,
    required this.builder,
  });

  @override
  State<ApiLoader<T>> createState() => _ApiLoaderState<T>();
}

class _ApiLoaderState<T> extends State<ApiLoader<T>> {
  T? _data;
  String? _error;
  int _loadNumber = 0; // so a slow old answer can't replace a newer one

  @override
  void initState() {
    super.initState();
    widget.api.dataVersion.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    widget.api.dataVersion.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final number = ++_loadNumber;
    T? data;
    String? error;
    try {
      data = await widget.load();
    } on ApiException catch (e) {
      error = e.message;
    } catch (e, stack) {
      debugPrint('Could not read the API answer: $e\n$stack');
      error = 'Something went wrong. Please try again.';
    }
    if (!mounted || number != _loadNumber) return;
    setState(() {
      _data = data;
      _error = error;
    });
  }

  void _retry() {
    setState(() => _error = null); // show the spinner again
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 40,
                color: AppColors.muted,
              ),
              const SizedBox(height: 12),
              Text(error, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: _retry, child: const Text('Try again')),
            ],
          ),
        ),
      );
    }
    final data = _data;
    if (data == null) return const Center(child: CircularProgressIndicator());
    return widget.builder(context, data);
  }
}
