import 'dart:io';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/providers/api.provider.dart';
import 'package:immich_mobile/services/api.service.dart';
import 'package:logging/logging.dart';
import 'package:openapi/api.dart';

final libraryScanServiceProvider = Provider<LibraryScanService>(
  (ref) => LibraryScanService(ref.watch(apiServiceProvider)),
);

/// Triggers an external-library scan (and folder↔album sync) the same way the web
/// albums Sync button does, then waits for the library queue to drain.
class LibraryScanService {
  LibraryScanService(this._api);

  final ApiService _api;
  final Logger _log = Logger('LibraryScanService');

  static const _pollInterval = Duration(milliseconds: 500);
  static const _waitTimeout = Duration(seconds: 60);
  static const _minWait = Duration(seconds: 2);

  Future<void> scanAndWait() async {
    try {
      await _api.jobsApi.runQueueCommandLegacy(QueueName.library_, QueueCommandDto(command: QueueCommand.start));
    } on ApiException catch (error) {
      if (error.code == HttpStatus.forbidden || error.code == HttpStatus.unauthorized) {
        _log.fine('Skipping library scan; not permitted');
        return;
      }
      _log.warning('Failed to start library scan', error);
      return;
    } catch (error, stack) {
      _log.warning('Failed to start library scan', error, stack);
      return;
    }

    await _waitForLibraryQueueIdle();
  }

  Future<void> _waitForLibraryQueueIdle() async {
    final startedAt = DateTime.now();
    final deadline = startedAt.add(_waitTimeout);
    var seenBusy = false;

    while (DateTime.now().isBefore(deadline)) {
      try {
        final queue = await _api.queuesApi.getQueue(QueueName.library_);
        final stats = queue?.statistics;
        final busy = stats != null && (stats.active + stats.waiting + stats.delayed) > 0;
        if (busy) {
          seenBusy = true;
        } else if (seenBusy || DateTime.now().difference(startedAt) > _minWait) {
          return;
        }
      } on ApiException catch (error) {
        if (error.code == HttpStatus.forbidden || error.code == HttpStatus.unauthorized) {
          return;
        }
        if (DateTime.now().difference(startedAt) > const Duration(seconds: 3)) {
          return;
        }
      } catch (_) {
        if (DateTime.now().difference(startedAt) > const Duration(seconds: 3)) {
          return;
        }
      }

      await Future<void>.delayed(_pollInterval);
    }
  }
}
