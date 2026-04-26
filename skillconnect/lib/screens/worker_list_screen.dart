import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/worker_provider.dart';
import '../widgets/worker_card.dart';
import '../utils/constants.dart';

class WorkerListScreen extends StatefulWidget {
  const WorkerListScreen({super.key});

  @override
  State<WorkerListScreen> createState() => _WorkerListScreenState();
}

class _WorkerListScreenState extends State<WorkerListScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadWorkers();
  }

  void _loadWorkers() {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final token = context.read<AuthProvider>().token;
    if (token == null) return;

    context.read<WorkerProvider>().fetchWorkers(
          token,
          serviceId: args?['serviceId'] as int?,
          area: args?['area'] as String?,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final serviceName = args?['serviceName'] ?? l10n.workers;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(serviceName)),
      body: Consumer<WorkerProvider>(
        builder: (ctx, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 48, color: AppColors.error),
                  const SizedBox(height: 8),
                  Text(provider.errorMessage!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadWorkers,
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            );
          }
          if (provider.workers.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search_off,
                      size: 48, color: AppColors.textSecondary),
                  const SizedBox(height: 8),
                  Text(
                    l10n.noWorkersFound,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.adjustFilters,
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.textSecondary),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _loadWorkers(),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: provider.workers.length,
              itemBuilder: (ctx, i) {
                final worker = provider.workers[i];
                return WorkerCard(
                  worker: worker,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/worker-profile',
                      arguments: worker.id,
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
